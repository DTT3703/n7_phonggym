using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web.Script.Serialization;
using static n7_phonggym.N7Work;

namespace n7_phonggym
{
    internal sealed class LichTapService
    {
        // d là đăng ký đang xét. Không giữ chỗ hai lần khi sửa chính buổi @p2.
        internal const string ReservedSql=@"(SELECT COUNT(*) FROM DIEM_DANH_PT a JOIN LK_LICH_TAP l ON l.ID_Buoi=a.ID_Buoi
                 WHERE a.ID_MHV=d.ID_MHV AND l.ID_CTG=d.ID_CTG AND l.TinhTrang=N'Đã đặt'
                 AND l.ID_Buoi<>@p2 AND l.NgayTap BETWEEN d.NgayKichHoat AND d.NgayHetHan)";

        internal static int Available(DataRow person)
        {
            if(person.IsNull("LuotPTCon")) return 0;
            return Math.Max(0,Math.Min((int)person["LuotPTCon"],(int)person["SoLuotConLai"])-(int)person["DaDat"]);
        }

        private readonly N7Work work;
        private readonly int ownPT;
        private readonly DateTime now;

        internal LichTapService(N7Work work, int ownPT)
        {
            this.work=work;
            this.ownPT=ownPT;
            now=(DateTime)work.One("SELECT GETDATE() AS Now")["Now"];
        }

        private DataRow Current(int id,string version)
        {
            DataRow row=work.One("SELECT * FROM LK_LICH_TAP WHERE ID_Buoi=@p0 AND TinhTrang=N'Đã đặt'",id);
            Check(Convert.ToBase64String((byte[])row["PhienBan"])==version,"Lịch đã thay đổi. Vui lòng tải lại.");
            Check(ownPT==0 || ownPT==(int)row["ID_MNV"],"Chỉ được thao tác trên lịch của mình.");
            work.Detail="Buổi #"+id;
            return row;
        }

        private static TimeSpan Time(string text)
        {
            DateTime t;
            Check(DateTime.TryParseExact(text.Trim(),new[]{"H:mm","HH:mm"},CultureInfo.InvariantCulture,
                DateTimeStyles.None,out t),"Khung giờ không hợp lệ. Hãy kiểm tra cả lịch cũ cùng ngày.");
            return t.TimeOfDay;
        }

        private static TimeSpan[] Slot(DataRow row)
        {
            var parts=row["KhungGio"].ToString().Replace('–','-').Split('-');
            Check(parts.Length==2,"Cần chỉnh lại khung giờ của buổi #"+row["ID_Buoi"]+".");
            var times=parts.Select(Time).ToArray();
            Check(times[0]<times[1],"Cần kiểm tra giờ kết thúc buổi #"+row["ID_Buoi"]+".");
            return times;
        }

        private void CheckOpening(DateTime date,TimeSpan start,TimeSpan end)
        {
            var gym=work.One("SELECT GioMo,GioDong,NgayNghi FROM CAI_DAT_GYM WHERE ID=1");
            var days=new JavaScriptSerializer().Deserialize<List<Holiday>>((string)gym["NgayNghi"]);
            Check(!days.Any(x=>x.Date==AdminStats.Iso(date)),"Phòng gym nghỉ ngày này.");
            var open=(TimeSpan)gym["GioMo"];
            var close=(TimeSpan)gym["GioDong"];
            Check(open==close || (open<close ? start>=open && end<=close : start>=open || end<=close),
                "Khung giờ nằm ngoài giờ mở cửa của phòng gym.");
        }

        internal void Save(int id,string version,int group,int coach,DateTime day,string from,string to,string note,int[] members)
        {
            if(id!=0) Check(Current(id,version).IsNull("VaoDay"),"Buổi đã vào dạy, không thể đổi lịch.");
            Check(ownPT==0 || coach==ownPT,"PT chỉ được đặt lịch của mình.");
            var start=Time(from);
            var end=Time(to);
            Check(end>start && day+start>now,"Chọn buổi trong tương lai và giờ kết thúc sau giờ bắt đầu.");
            CheckOpening(day,start,end);
            var capacity=work.One("SELECT SoLuongHVToiDa FROM CHI_TIET_DANG_KI WHERE ID_CTG=@p0",group);
            Check(members.Length>0 && members.Length<=(int)capacity[0],"Chọn ít nhất một hội viên và không vượt sức chứa của ca.");
            work.One(@"SELECT h.ID_MNV FROM HUAN_LUYEN_VIEN h JOIN NHAN_VIEN n ON n.ID_MNV=h.ID_MNV
                       WHERE h.ID_MNV=@p0 AND n.DangLam=1",coach);

            // Lịch cũ chưa có danh sách riêng vẫn hiển thị cho cả ca đã đăng ký.
            var clashes=work.Query(@"SELECT l.ID_Buoi,l.ID_MNV,l.ID_CTG,l.KhungGio,COALESCE(d.ID_MHV,old.ID_MHV) AS ID_MHV
                FROM LK_LICH_TAP l LEFT JOIN DIEM_DANH_PT d ON l.ID_Buoi=d.ID_Buoi
                LEFT JOIN LK_DANG_KY old ON d.ID_MHV IS NULL AND old.ID_CTG=l.ID_CTG
                    AND old.TrangThai=N'Đang hiệu lực' AND l.NgayTap BETWEEN old.NgayKichHoat AND old.NgayHetHan
                WHERE l.NgayTap=@p0 AND l.ID_Buoi<>@p1 AND l.TinhTrang<>N'Đã hủy'",day,id);
            foreach(DataRow r in clashes.Rows)
            {
                if((int)r["ID_MNV"]!=coach && (int)r["ID_CTG"]!=group &&
                    (r.IsNull("ID_MHV") || !members.Contains((int)r["ID_MHV"]))) continue;
                var times=Slot(r);
                if(start>=times[1] || end<=times[0]) continue;
                string who=(int)r["ID_MNV"]==coach?"PT":(int)r["ID_CTG"]==group?"Ca tập":"Hội viên";
                throw new ArgumentException(who+" đã có lịch trùng giờ với buổi #"+r["ID_Buoi"]+" ("+r["KhungGio"]+").");
            }

            var eligible=work.Query(@"SELECT d.ID_MHV,d.LuotPTCon,d.SoLuotConLai,
                " + ReservedSql + @" AS DaDat
                FROM LK_DANG_KY d WHERE d.ID_CTG=@p0 AND d.TrangThai=N'Đang hiệu lực'
                AND @p1 BETWEEN d.NgayKichHoat AND d.NgayHetHan",group,day,id);
            foreach(int member in members)
            {
                var r=eligible.AsEnumerable().FirstOrDefault(x=>(int)x["ID_MHV"]==member);
                Check(r!=null,"Hội viên #"+member+" chưa đăng ký ca hoặc gói hết hạn vào ngày tập.");
                Check(!r.IsNull("LuotPTCon"),"Cần đối soát lượt PT của hội viên #"+member+" ở mục Ca tập.");
                Check(Available(r)>0,
                    "Hội viên #"+member+" đã dùng hoặc đặt hết lượt PT.");
            }
            string slot=start.ToString(@"hh\:mm")+" - "+end.ToString(@"hh\:mm");
            if(id==0)
                id=(int)work.One(@"INSERT LK_LICH_TAP(ID_CTG,ID_MNV,NgayTap,KhungGio,SoLuongHV,DanhGiaBuoi)
                    OUTPUT inserted.ID_Buoi VALUES(@p0,@p1,@p2,@p3,@p4,@p5)",group,coach,day,slot,members.Length,note)[0];
            else
            {
                work.Execute(@"UPDATE LK_LICH_TAP SET ID_CTG=@p0,ID_MNV=@p1,NgayTap=@p2,KhungGio=@p3,
                    SoLuongHV=@p4,DanhGiaBuoi=@p5 WHERE ID_Buoi=@p6",group,coach,day,slot,members.Length,note,id);
                work.Execute("DELETE FROM DIEM_DANH_PT WHERE ID_Buoi=@p0",id);
            }
            foreach(int member in members)
                work.Execute("INSERT DIEM_DANH_PT(ID_Buoi,ID_MHV) VALUES(@p0,@p1)",id,member);
            work.Detail="Buổi #"+id+" · PT #"+coach+" · "+AdminStats.Iso(day)+" "+slot;
        }

        internal void Attend(int id,string version,string action,int[] present,string note)
        {
            var r=Current(id,version);
            if(action=="cancel")
            {
                Check(r.IsNull("VaoDay"),"Đã vào dạy, hãy ghi nhận điểm danh.");
                work.Execute("UPDATE LK_LICH_TAP SET TinhTrang=N'Đã hủy' WHERE ID_Buoi=@p0",id);
                return;
            }
            var day=(DateTime)r["NgayTap"];
            var roster=work.Query("SELECT ID_MHV FROM DIEM_DANH_PT WHERE ID_Buoi=@p0",id)
                .AsEnumerable().Select(x=>(int)x[0]).ToArray();
            if(action=="start")
            {
                Check(roster.Length>0,"Hãy sửa lịch để chọn danh sách học viên trước.");
                var slot=Slot(r);
                Check(r.IsNull("VaoDay") && day+slot[0]<=now && now<day+slot[1],"Chỉ được vào dạy trong khung giờ của buổi tập.");
                CheckOpening(day,slot[0],slot[1]);
                work.One(@"SELECT h.ID_MNV FROM HUAN_LUYEN_VIEN h JOIN NHAN_VIEN n ON n.ID_MNV=h.ID_MNV
                           WHERE n.DangLam=1 AND n.ID_MNV=@p0",r["ID_MNV"]);
                work.Execute("UPDATE LK_LICH_TAP SET VaoDay=SYSDATETIME() WHERE ID_Buoi=@p0",id);
                return;
            }
            Check(action=="finish" && !r.IsNull("VaoDay") && present.All(roster.Contains),"Hãy kiểm tra danh sách và thời gian vào dạy.");
            foreach(int member in roster)
            {
                bool attended=present.Contains(member);
                if(attended)
                    Check(work.Execute(@"UPDATE LK_DANG_KY SET LuotPTCon=LuotPTCon-1,SoLuotConLai=SoLuotConLai-1
                        WHERE ID_MHV=@p0 AND ID_CTG=@p1 AND TrangThai=N'Đang hiệu lực' AND LuotPTCon>0
                        AND SoLuotConLai>0 AND @p2 BETWEEN NgayKichHoat AND NgayHetHan",member,r["ID_CTG"],day)==1,
                        "Không thể trừ lượt của hội viên #"+member+". Hãy kiểm tra đăng ký.");
                work.Execute("UPDATE DIEM_DANH_PT SET CoMat=@p0 WHERE ID_Buoi=@p1 AND ID_MHV=@p2",attended,id,member);
            }
            Check(work.Execute(@"UPDATE l SET TinhTrang=IIF(@p1=0,N'Vắng',N'Hoàn thành'),DanhGiaBuoi=@p2,
                TienDay=IIF(@p1=0,0,h.GiaBieuDay),HoaHong=IIF(@p1=0,0,ROUND(h.GiaBieuDay*h.HeSoHoaHong,2))
                FROM LK_LICH_TAP l JOIN HUAN_LUYEN_VIEN h ON h.ID_MNV=l.ID_MNV WHERE l.ID_Buoi=@p0",
                id,present.Length,note)==1,"Không thể ghi nhận ca dạy.");
        }
    }
}
