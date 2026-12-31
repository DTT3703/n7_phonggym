using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;

namespace n7_phonggym
{
    public partial class BaoCao : AdminPage
    {
        protected override bool RequiresAdmin { get { return false; } }
        protected readonly string[] Names={"Chi tiết giao dịch","Doanh thu ngày","Doanh thu tháng","Doanh thu năm",
            "Phương thức thanh toán","Gói tập và doanh thu","Hội viên","Lịch theo PT","Chi tiết lịch tập","Chuyên cần hội viên","So sánh hai kỳ"};
        protected int Kind;
        protected string[] Head;
        protected string QueryText, Total;
        protected readonly List<string[]> ReportRows=new List<string[]>();
        protected class CoachResult
        {
            public string Name;
            public int Completed, Closed;
        }
        protected readonly List<CoachResult> Performance=new List<CoachResult>();
        protected int MaxCompleted;
        protected int Present, Absent, Canceled;
        protected static string Rate(int part,int all)
        {
            return all==0 ? "—" : (100m*part/all).ToString("0.#",System.Globalization.CultureInfo.GetCultureInfo("vi-VN"))+"%";
        }

        private void LoadAttendance()
        {
            Head=new[]{"Hội viên","Tổng lượt","Có mặt","Tỷ lệ có mặt","Vắng","Tỷ lệ vắng","Hủy","Tỷ lệ hủy"};
            var records=Rows(@"SELECT h.HoTen,h.ID_MHV,
                    SUM(CASE WHEN l.TinhTrang<>N'Đã hủy' AND a.CoMat=1 THEN 1 ELSE 0 END) CoMat,
                    SUM(CASE WHEN l.TinhTrang<>N'Đã hủy' AND a.CoMat=0 THEN 1 ELSE 0 END) Vang,
                    SUM(CASE WHEN l.TinhTrang=N'Đã hủy' THEN 1 ELSE 0 END) Huy
                FROM dbo.DIEM_DANH_PT a JOIN dbo.LK_LICH_TAP l ON l.ID_Buoi=a.ID_Buoi
                JOIN dbo.HOI_VIEN h ON h.ID_MHV=a.ID_MHV
                WHERE l.NgayTap BETWEEN @start AND @end
                    AND (l.TinhTrang=N'Đã hủy' OR (l.TinhTrang IN (N'Hoàn thành',N'Vắng') AND a.CoMat IS NOT NULL))
                GROUP BY h.HoTen,h.ID_MHV ORDER BY h.HoTen,h.ID_MHV",P("@start",Stats.From),P("@end",Stats.To));
            foreach(DataRow r in records.Rows)
            {
                int present=(int)r["CoMat"], absent=(int)r["Vang"], canceled=(int)r["Huy"];
                int total=present+absent+canceled;
                if(Add(0,total,r["HoTen"]+" · HV"+r["ID_MHV"],total.ToString(),
                       present.ToString(),Rate(present,total),absent.ToString(),Rate(absent,total),
                       canceled.ToString(),Rate(canceled,total)))
                {
                    Present+=present;
                    Absent+=absent;
                    Canceled+=canceled;
                }
            }
        }
        private void ComparePeriods(DataTable receipts)
        {
            int days=(Stats.To-Stats.From).Days+1;
            if(Stats.From<new DateTime(1753,1,1).AddDays(days))
                throw new ArgumentException("Chọn khoảng thời gian có kỳ trước từ năm 1753 trở đi.");
            DateTime start=Stats.From.AddDays(-days);
            Head=new[]{"Chỉ số",Date(start)+" – "+Date(Stats.From.AddDays(-1)),
                Date(Stats.From)+" – "+Date(Stats.To),"Chênh lệch","Thay đổi"};
            decimal previous=receipts.AsEnumerable().Where(r=>(DateTime)r["NgayThu"]>=start &&
                (DateTime)r["NgayThu"]<Stats.From).Sum(r=>(decimal)r["SoTien"]);
            Compare("Doanh thu",previous,Stats.Sales.Sum(r=>(decimal)r["SoTien"]),AdminStats.Money);
            var rows=Rows(@"SELECT CASE WHEN l.NgayTap<@split THEN 0 ELSE 1 END Ky,COUNT_BIG(*) Luot
                FROM dbo.LK_LICH_TAP l JOIN dbo.DIEM_DANH_PT a ON l.ID_Buoi=a.ID_Buoi
                WHERE l.NgayTap BETWEEN @start AND @end AND l.TinhTrang=N'Hoàn thành' AND a.CoMat=1
                GROUP BY CASE WHEN l.NgayTap<@split THEN 0 ELSE 1 END",
                P("@start",start),P("@split",Stats.From),P("@end",Stats.To));
            Func<int,long> visits=period=>rows.AsEnumerable().Where(r=>(int)r["Ky"]==period).Sum(r=>(long)r["Luot"]);
            Compare("Lượt tập PT",visits(0),visits(1),v=>v.ToString("0"));
        }

        private void Compare(string label,decimal before,decimal current,Func<decimal,string> format)
        {
            decimal delta=current-before;
            string sign=delta>0 ? "+" : "";
            string change=before==0 ? "—" : sign+(100m*delta/before).ToString("0.#",System.Globalization.CultureInfo.GetCultureInfo("vi-VN"))+"%";
            Add(0,1,label,format(before),format(current),sign+format(delta),change);
        }
        private decimal income;
        private int count;

        private bool Add(decimal amount,int n,params string[] cells)
        {
            if(!cells.Any(s=>s.IndexOf(QueryText,StringComparison.CurrentCultureIgnoreCase)>=0)) return false;
            ReportRows.Add(cells);
            income+=amount;
            count+=n;
            return true;
        }
        private static string Date(object value)
        {
            return value==DBNull.Value?"—":((DateTime)value).ToString("dd/MM/yyyy");
        }
        private static string Method(DataRow row) { return (string)row["HinhThuc"]=="QR"?"Chuyển khoản QR":"Tiền mặt"; }

        protected override void LoadAdmin()
        {
            if(!int.TryParse(Filter("kind"),out Kind) || Kind<0 || Kind>=Names.Length) Kind=0;
            QueryText=Filter("q");
            var entries=Rows(AdminStats.RegistrationSql,P("@today",Today),P("@days",Gym["SoNgayNhac"]));
            var receipts=Rows(AdminStats.ReceiptSql);
            using(var db=Connection()) Stats=new AdminStats(db,Request,Today,entries,receipts,Rows(AdminStats.ActivationSql),ReminderDays);
            if(Kind==0)
            {
                Head=new[]{"Phiếu","Ngày thu","Hội viên","Gói tập","Thanh toán","Người thu","Số tiền"};
                foreach(var r in Stats.Sales)
                    Add((decimal)r["SoTien"],1,"PT"+r["ID"],((DateTime)r["NgayThu"]).ToString("dd/MM/yyyy HH:mm"),
                        r["HoTen"]+" · HV"+r["ID_MHV"],(string)r["TenGoi"],Method(r),(string)r["TenDangNhap"],
                        AdminStats.Money((decimal)r["SoTien"]));
            }
            else if(Kind<=4)
            {
                Head=new[]{Kind==4?"Hình thức":"Kỳ thu","Số phiếu","Doanh thu"};
                var formats=new[]{"","dd/MM/yyyy","MM/yyyy","yyyy"};
                foreach(var g in Stats.Sales.GroupBy(r=>Kind==4?Method(r):((DateTime)r["NgayThu"]).ToString(formats[Kind])))
                {
                    decimal sum=g.Sum(r=>(decimal)r["SoTien"]);
                    Add(sum,g.Count(),g.Key,g.Count().ToString(),AdminStats.Money(sum));
                }
            }
            else if(Kind==5)
            {
                Head=new[]{"Gói có ca tập","Lượt kích hoạt","Số phiếu","Doanh thu"};
                var sales=Stats.Sales.ToLookup(r=>r["ID_MGT"]);
                var activations=Stats.Entries.ToLookup(r=>r["ID_MGT"]);
                foreach(var plan in Stats.Packages.AsEnumerable().OrderByDescending(r=>activations[r["ID_MGT"]].Count()).ThenBy(r=>r["ID_MGT"]))
                {
                    var paid=sales[plan["ID_MGT"]];
                    decimal sum=paid.Sum(r=>(decimal)r["SoTien"]);
                    int n=activations[plan["ID_MGT"]].Count();
                    Add(sum,n,plan["TenGoiTap"]+" · G"+plan["ID_MGT"],n.ToString(),paid.Count().ToString(),
                        paid.Any()?AdminStats.Money(sum):"Chưa có phiếu");
                }
            }
            else if(Kind==6)
            {
                Head=new[]{"Hội viên","Tạo hồ sơ","Kích hoạt đầu","Mới trong kỳ","Lượt gia hạn","Trạng thái hôm nay","Hạn gần nhất"};
                var renewals=Stats.Renewals.ToLookup(r=>r["ID_MHV"]);
                var first=new HashSet<DataRow>(Stats.NewMembers);
                var soon=new HashSet<DataRow>(Stats.Soon);
                foreach(DataRow r in Stats.People.Rows)
                    Add(0,1,r["HoTen"]+" · HV"+r["ID_MHV"],Date(r["NgayTao"]),Date(r["LanDau"]),
                        first.Contains(r)?"Có":"—",renewals[r["ID_MHV"]].Count().ToString(),
                        !r.IsNull("ConDen")?(soon.Contains(r)?"Sắp hết hạn":"Còn hạn"):r.IsNull("HetHan")?"Chưa kích hoạt":"Hết hạn",
                        Date(r.IsNull("ConDen")?r["HetHan"]:r["ConDen"]));
            }
            else if(Kind==9) LoadAttendance();
            else if(Kind==10) ComparePeriods(receipts);
            else
            {
                var schedule=Stats.Schedule.AsEnumerable().Where(r=>Stats.InPeriod(r["NgayTap"]));
                if(Kind==7)
                {
                    Head=new[]{"Người phụ trách","Tổng lịch","Đã đặt","Đang dạy","Hoàn thành","Vắng","Đã hủy","Lịch cũ","Lượt có mặt"};
                    var byTrainer=schedule.ToLookup(r=>r["ID_MNV"]);
                    foreach(DataRow r in Rows(@"SELECT n.ID_MNV,n.HoTen FROM dbo.NHAN_VIEN n
                        WHERE n.DangLam=1 AND EXISTS(SELECT 1 FROM dbo.HUAN_LUYEN_VIEN h WHERE h.ID_MNV=n.ID_MNV)
                        OR EXISTS(SELECT 1 FROM dbo.LK_LICH_TAP l WHERE l.ID_MNV=n.ID_MNV AND l.NgayTap BETWEEN @start AND @end)
                        ORDER BY n.HoTen,n.ID_MNV",P("@start",Stats.From),P("@end",Stats.To)).Rows)
                    {
                        var lessons=byTrainer[r["ID_MNV"]];
                        int n=lessons.Count();
                        Func<string,int> number=state=>lessons.Count(x=>(string)x["TinhTrang"]==state);
                        string name=r["HoTen"]+" · NV"+r["ID_MNV"];
                        int completed=number("Hoàn thành"),absent=number("Vắng"),canceled=number("Đã hủy");
                        if(Add(0,n,name,n.ToString(),
                            number("Đã đặt").ToString(),number("Đang dạy").ToString(),
                            completed.ToString(),absent.ToString(),
                            canceled.ToString(),number("Lịch cũ").ToString(),
                            lessons.Sum(x=>(int)x["CoMat"]).ToString()))
                        {
                            Performance.Add(new CoachResult{Name=name,Completed=completed,Closed=completed+absent+canceled});
                            MaxCompleted=Math.Max(MaxCompleted,completed);
                        }
                    }
                }
                else
                {
                    Head=new[]{"Ngày tập","Khung giờ","Ca tập","Người phụ trách","Sĩ số","Có mặt","Trạng thái"};
                    foreach(var r in schedule) Add(0,1,Date(r["NgayTap"]),(string)r["KhungGio"],(string)r["TenChiTietGoi"],
                        r["HoTen"]+" · NV"+r["ID_MNV"],r["SoLuongHV"].ToString(),r["CoMat"].ToString(),(string)r["TinhTrang"]);
                }
            }
            Total=count+(Kind<5?" phiếu":Kind==5?" lượt kích hoạt":Kind==6?" hội viên":Kind==9?" lượt hội viên":Kind==10?" chỉ số":" lịch tập");
            if(Kind<=5) Total+=" · "+AdminStats.Money(income);
            if(IsPostBack && Request.Form["action"]=="csv") Export();
        }
        private static string Escape(string cell)
        {
            string clean=cell.TrimStart();
            if(clean.Length>0 && "=+-@".Contains(clean[0])) cell="'"+cell;
            return "\""+cell.Replace("\"","\"\"")+"\"";
        }
        private void Export()
        {
            var output=new StringBuilder();
            output.AppendLine(string.Join(",",Head.Select(Escape)));
            foreach(var row in ReportRows) output.AppendLine(string.Join(",",row.Select(Escape)));
            Response.Clear();
            Response.ContentType="text/csv";
            Response.AddHeader("Content-Disposition","attachment; filename=N7-"+Kind+"-"+AdminStats.Iso(Stats.From)+"-"+AdminStats.Iso(Stats.To)+".csv");
            Response.BinaryWrite(Encoding.UTF8.GetPreamble());
            Response.BinaryWrite(Encoding.UTF8.GetBytes(output.ToString()));
            AdminLog.Add(Session,"Xuất báo cáo",Names[Kind]+" · "+ReportRows.Count+" dòng CSV.");
            Response.End();
        }
    }
}
