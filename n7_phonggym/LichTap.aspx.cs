using System;
using System.Data;
using System.Linq;
using System.Globalization;

namespace n7_phonggym
{
    public partial class LichTap : WorkPage
    {
        protected DataTable Plans, Coaches, People, Sessions, Roster, Journal;
        protected DataRow Lesson;
        protected string Mode, Keyword, Day, Status;
        protected int SelectedPT, Group, Member;
        protected bool Weekly;
        protected DateTime WeekStart;
        protected string WeekUrl(DateTime day)
        {
            return "LichTap.aspx?view=week&day="+AdminStats.Iso(day)+"&pt="+SelectedPT+
                "&state="+Server.UrlEncode(Status)+"&q="+Server.UrlEncode(Keyword);
        }
        protected int[] Chosen;
        protected string[] Times;
        protected bool CanTeach { get { return Manager || Trainer; } }

        protected static string BookingBlock(DataRow person)
        {
            if(person.IsNull("LuotPTCon")) return "Cần đối soát lượt PT ở mục Ca tập";
            if((int)person["LuotPTCon"]==0)
                return (int)person["SoLuotPT"]==0 ? "Gói không bao gồm PT" : "Đã hết lượt PT";
            if((int)person["SoLuotConLai"]<=0) return "Đã hết tổng lượt tập";
            return LichTapService.Available(person)==0 ? "Các lượt còn lại đã được đặt" : "";
        }

        protected static string Balance(DataRow person)
        {
            if(person.IsNull("LuotPTCon")) return "";
            return string.Format(" · Còn {0} lượt PT · Đã đặt {1} · Khả dụng {2}",
                person["LuotPTCon"],person["DaDat"],LichTapService.Available(person));
        }

        private int[] Ids(string field)
        {
            return (Request.Form.GetValues(field) ?? new string[0]).Select(Number).Distinct().ToArray();
        }

        protected override void LoadAdmin()
        {
            Mode=Filter("mode");
            Keyword=Filter("q");
            Day=Filter("day",10);
            Status=Filter("state",20);
            SelectedPT=Trainer ? StaffId : Number(Filter("pt"));
            Member=Number(Filter("member"));
            int own=Trainer ? StaffId : 0;
            if(Mode=="journal")
            {
                LoadJournal(own);
                return;
            }
            Plans=Rows(@"SELECT c.*,g.TenGoiTap FROM CHI_TIET_DANG_KI c JOIN GOI_TAP g ON g.ID_MGT=c.ID_MGT
                ORDER BY c.ID_CTG");
            bool history=Key==0 && Mode!="new" && !Trainer;
            Coaches=Rows(@"SELECT n.ID_MNV,n.HoTen,n.ChuyenMon,p.ID_MNV AS VIP,
                CASE WHEN n.DangLam=1 AND h.ID_MNV IS NOT NULL THEN 1 ELSE 0 END AS ActivePT
                FROM NHAN_VIEN n LEFT JOIN HUAN_LUYEN_VIEN h ON h.ID_MNV=n.ID_MNV
                LEFT JOIN PT_CHUYEN_GIA p ON p.ID_MNV=h.ID_MNV
                WHERE (@own=0 OR n.ID_MNV=@own) AND ((n.DangLam=1 AND h.ID_MNV IS NOT NULL)
                    OR (@history=1 AND EXISTS(SELECT 1 FROM LK_LICH_TAP l WHERE l.ID_MNV=n.ID_MNV)))
                ORDER BY ActivePT DESC,n.HoTen",P("@own",own),P("@history",history));

            if(Key!=0)
            {
                Lesson=Rows(@"SELECT l.*,n.HoTen,c.TenChiTietGoi FROM LK_LICH_TAP l
                    JOIN NHAN_VIEN n ON n.ID_MNV=l.ID_MNV JOIN CHI_TIET_DANG_KI c ON c.ID_CTG=l.ID_CTG
                    WHERE l.ID_Buoi=@id AND (@own=0 OR l.ID_MNV=@own)",P("@id",Key),P("@own",own)).AsEnumerable().SingleOrDefault();
                if(Lesson==null) throw new ArgumentException("Không tìm thấy lịch phù hợp.");
                Roster=Rows(@"SELECT a.*,h.HoTen FROM DIEM_DANH_PT a JOIN HOI_VIEN h ON h.ID_MHV=a.ID_MHV WHERE ID_Buoi=@id",P("@id",Key));
                if(Mode!="edit") Mode="detail";
            }
            else if(Mode!="new") Mode="list";

            string original=OriginalVersion(Lesson);
            if(Mode=="new" || Mode=="edit")
            {
                if(Lesson!=null && ((string)Lesson["TinhTrang"]!="Đã đặt" || !Lesson.IsNull("VaoDay")))
                    throw new ArgumentException("Buổi này không thể sửa nữa.");
                Group=Number(Value("group",Lesson?["ID_CTG"]));
                SelectedPT=Trainer ? own : Number(Value("coach",Lesson?["ID_MNV"]));
                Times=Convert.ToString(Lesson?["KhungGio"]).Split('-').Select(x=>x.Trim()).ToArray();
                if(Times.Length!=2) Times=new[]{"",""};
                People=Rows(@"SELECT d.*,h.HoTen,g.SoLuotPT," + LichTapService.ReservedSql + @" AS DaDat FROM LK_DANG_KY d JOIN HOI_VIEN h ON d.ID_MHV=h.ID_MHV
                    JOIN CHI_TIET_DANG_KI c ON c.ID_CTG=d.ID_CTG JOIN GOI_TAP g ON g.ID_MGT=c.ID_MGT
                    WHERE d.TrangThai=N'Đang hiệu lực' AND d.NgayHetHan>=@today ORDER BY h.HoTen",P("@today",Today),P("@p2",Key));
                Chosen=IsPostBack || Lesson==null ? Ids("members") : Roster.AsEnumerable().Select(r=>(int)r["ID_MHV"]).ToArray();
                if(ActionName=="save")
                    Change(Key==0?"Đặt lịch":"Cập nhật lịch",work=>
                    {
                        DateTime day;
                        N7Work.Check(DateTime.TryParseExact(FormText("date",10),"yyyy-MM-dd",CultureInfo.InvariantCulture,
                            DateTimeStyles.None,out day),"Ngày tập không hợp lệ.");
                        new LichTapService(work,own).Save(Key,original,RequiredId("group"),
                            RequiredId("coach"),day,FormText("from",5),FormText("to",5),Note(),Chosen);
                    });
                return;
            }
            if(Mode=="detail")
            {
                if(ActionName!=null)
                {
                    if(!CanTeach && ActionName!="cancel") throw new ArgumentException("Bạn không có quyền điểm danh.");
                    Change(ActionName=="cancel"?"Hủy buổi tập":ActionName=="start"?"Vào dạy":"Chốt điểm danh",
                        work=>new LichTapService(work,own).Attend(Key,original,ActionName,Ids("present"),
                            FormText("note",500,false)), "LichTap.aspx?id="+Key);
                }
                return;
            }
            Weekly=Filter("view")=="week";
            DateTime date=Day=="" ? Today : AdminStats.ParseDate(Day);
            if(date.Year<1753 || date.Year>9998) throw new ArgumentException("Ngày lọc không hợp lệ.");
            WeekStart=date.AddDays(-((int)date.DayOfWeek+6)%7);
            if(Weekly && Day=="") Day=AdminStats.Iso(date);
            Sessions=Rows(@"SELECT l.*," + AdminStats.LessonStateSql + @" AS TrangThaiHienThi,c.TenChiTietGoi,c.SoLuongHVToiDa,g.TenGoiTap,n.HoTen,n.ChuyenMon,p.ID_MNV VIP
                FROM LK_LICH_TAP l JOIN NHAN_VIEN n ON n.ID_MNV=l.ID_MNV
                JOIN CHI_TIET_DANG_KI c ON c.ID_CTG=l.ID_CTG JOIN GOI_TAP g ON g.ID_MGT=c.ID_MGT
                LEFT JOIN PT_CHUYEN_GIA p ON p.ID_MNV=n.ID_MNV
                WHERE (@pt=0 OR l.ID_MNV=@pt) AND (@all=1 OR l.NgayTap BETWEEN @first AND @last)
                AND (@state=N'' OR " + AdminStats.LessonStateSql + @"=@state)
                AND (@q=N'' OR CHARINDEX(REPLACE(REPLACE(@q,N'Đ',N'D'),N'đ',N'd'),
                    REPLACE(REPLACE(CONCAT(c.TenChiTietGoi,' ',g.TenGoiTap,' ',n.HoTen,' ',l.KhungGio,' ',l.DanhGiaBuoi),N'Đ',N'D'),N'đ',N'd')
                    COLLATE Latin1_General_100_CI_AI)>0
                    OR EXISTS (SELECT 1 FROM DIEM_DANH_PT a JOIN HOI_VIEN h ON h.ID_MHV=a.ID_MHV
                        WHERE a.ID_Buoi=l.ID_Buoi AND (h.ID_MHV=@hv OR
                        CHARINDEX(REPLACE(REPLACE(@q,N'Đ',N'D'),N'đ',N'd'),
                            REPLACE(REPLACE(h.HoTen,N'Đ',N'D'),N'đ',N'd') COLLATE Latin1_General_100_CI_AI)>0)))
                ORDER BY CASE WHEN l.NgayTap>=@today AND l.TinhTrang=N'Đã đặt' THEN 0 ELSE 1 END,
                    CASE WHEN l.NgayTap>=@today THEN l.NgayTap END,l.NgayTap DESC,l.KhungGio",
                P("@pt",SelectedPT),P("@all",Day==""),P("@first",Weekly?WeekStart:date),
                P("@last",Weekly?WeekStart.AddDays(6):date),P("@state",Status),P("@q",Keyword),P("@today",Today),
                P("@hv",Number(Keyword.StartsWith("HV",StringComparison.OrdinalIgnoreCase) ? Keyword.Substring(2) : Keyword)));
        }

        private string Note()
        {
            var text=(Request.Form["note"]??"").Trim().Replace("\r\n","\n");
            N7Work.Check(text.Length<=500,"Ghi chú tối đa 500 ký tự.");
            return text;
        }

        private void LoadJournal(int own)
        {
            if(!CanTeach) throw new ArgumentException("Chỉ PT phụ trách và quản lý được xem sổ tập.");
            const string sql=@"SELECT l.ID_MNV,h.HoTen,n.HoTen TenPT FROM LK_LICH_TAP l
                JOIN DIEM_DANH_PT a ON a.ID_Buoi=l.ID_Buoi JOIN HOI_VIEN h ON a.ID_MHV=h.ID_MHV
                JOIN NHAN_VIEN n ON n.ID_MNV=l.ID_MNV WHERE l.ID_Buoi=@p0 AND a.ID_MHV=@p1
                AND l.TinhTrang<>N'Đã hủy' AND (@p2=0 OR l.ID_MNV=@p2)";
            Lesson=Rows(sql,P("@p0",Key),P("@p1",Member),P("@p2",own)).AsEnumerable().SingleOrDefault();
            if(Lesson==null) throw new ArgumentException("Hội viên không thuộc lịch này.");
            Journal=Rows(@"SELECT TOP(30) s.*,n.HoTen FROM SO_TAP_PT s JOIN NHAN_VIEN n ON n.ID_MNV=s.ID_MNV
                WHERE s.ID_MHV=@id AND (@own=0 OR s.ID_MNV=@own) ORDER BY s.ID DESC",P("@id",Member),P("@own",own));
            if(ActionName=="journal")
                Change("Ghi sổ tập",work=>
                {
                    var assignment=work.One(sql,Key,Member,own);
                    var weight=Metric("weight",999.99m);
                    var fat=Metric("fat",100);
                    var muscle=Metric("muscle",999.99m);
                    string plan=FormText("plan",1500,false), meal=FormText("meal",1500,false);
                    N7Work.Check(weight!=null || muscle!=null || fat!=null || plan!="" || meal!="","Hãy nhập ít nhất một nội dung.");
                    N7Work.Check(!weight.HasValue || !muscle.HasValue || muscle<=weight,"Khối cơ không thể lớn hơn cân nặng.");
                    work.Execute(@"INSERT SO_TAP_PT(ID_MHV,ID_MNV,CanNang,TyLeMo,KhoiCo,GiaoAn,DinhDuong)
                        VALUES(@p0,@p1,@p2,@p3,@p4,@p5,@p6)",Member,assignment[0],weight,fat,muscle,plan,meal);
                    work.Detail="Hội viên #"+Member+" · PT #"+assignment[0];
                },"LichTap.aspx?mode=journal&id="+Key+"&member="+Member);
        }

        private decimal? Metric(string key,decimal max)
        {
            if(string.IsNullOrWhiteSpace(Request.Form[key])) return null;
            decimal value=DecimalValue(key,max);
            N7Work.Check(value>0 || key=="fat","Cân nặng và khối cơ phải lớn hơn 0.");
            return value;
        }
    }
}
