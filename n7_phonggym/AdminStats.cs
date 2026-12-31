using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;

namespace n7_phonggym
{
    // Một dòng cho mỗi phiếu. Khóa ca là duy nhất, lịch tập không tham gia phép cộng tiền.
    public sealed class AdminStats
    {
        internal const string LessonStateSql =
            "CASE WHEN l.TinhTrang=N'Đã đặt' AND l.VaoDay IS NOT NULL THEN N'Đang dạy' ELSE l.TinhTrang END";
        // NgayThu là datetime2(0). So sánh cùng độ chính xác để thấy phiếu vừa được làm tròn lên giây kế tiếp.
        public const string ReceiptSql = @"
SELECT p.ID, p.ID_MHV, p.ID_CTG, c.ID_MGT, h.HoTen, p.TenGoi, p.NgayThu, p.SoTien, p.HinhThuc, t.TenDangNhap
FROM dbo.PHIEU_THU_GOI p JOIN dbo.HOI_VIEN h ON h.ID_MHV=p.ID_MHV
JOIN dbo.TAI_KHOAN t ON t.ID_TK=p.ID_TK
JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG=p.ID_CTG
WHERE p.HinhThuc IN ('CASH','QR') AND p.SoTien>=0 AND p.NgayThu<=CONVERT(datetime2(0),SYSDATETIME())
ORDER BY p.NgayThu DESC, p.ID DESC;";
        // Đánh số trước khi lọc kỳ báo cáo để gia hạn không trở thành lần đầu.
        public const string ActivationSql = @"
SELECT s.ID_MHV,s.ID_CTG,c.ID_MGT,g.TenGoiTap,s.NgayKichHoat,s.NgayHetHan,
       ROW_NUMBER() OVER(PARTITION BY s.ID_MHV,s.ID_CTG ORDER BY s.NgayKichHoat,s.ID) AS LanThu
FROM dbo.LICH_SU_DANG_KY s
JOIN dbo.CHI_TIET_DANG_KI c ON s.ID_CTG=c.ID_CTG
JOIN dbo.GOI_TAP g ON c.ID_MGT=g.ID_MGT;";
        public const string RegistrationSql = @"
SELECT d.ID_MHV,d.ID_CTG,c.ID_MGT,h.HoTen,d.NgayKichHoat,d.NgayHetHan,g.TenGoiTap,c.TenChiTietGoi,
    CASE WHEN d.TrangThai=N'Đã hủy' THEN 3
         WHEN d.TrangThai=N'Hết hạn' OR d.NgayHetHan<@today THEN 2
         WHEN d.NgayKichHoat>@today THEN 4
         WHEN d.NgayHetHan<=DATEADD(day,@days,@today) THEN 1 ELSE 0 END AS State,
    CASE WHEN d.TrangThai=N'Đang hiệu lực' AND d.NgayHetHan<@today THEN 1 ELSE 0 END AS Lech
FROM dbo.LK_DANG_KY d JOIN dbo.HOI_VIEN h ON h.ID_MHV=d.ID_MHV
JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG=d.ID_CTG JOIN dbo.GOI_TAP g ON g.ID_MGT=c.ID_MGT
ORDER BY d.NgayKichHoat DESC, d.ID_MHV DESC, d.ID_CTG;";
        public readonly DateTime From, To;
        public readonly string Range;
        public readonly int Staff, Trainers, Members, Active, Expired, ActivePlans;
        public readonly DataTable Schedule, Packages, People;
        public readonly DataRow[] Entries, Renewals, Sales, Soon, NewMembers;
        public readonly decimal TodayIncome;
        public readonly int Stale;
        public static string Iso(DateTime d) { return d.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture); }
        public static DateTime ParseDate(string s)
        {
            DateTime date;
            if (!DateTime.TryParseExact(s, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date))
                throw new ArgumentException("Ngày không hợp lệ.");
            return date;
        }
        public static string Money(decimal value) { return value.ToString("#,##0.##", CultureInfo.GetCultureInfo("vi-VN")) + " ₫"; }

        public AdminStats(SqlConnection db, HttpRequest request, DateTime today, DataTable registrations, DataTable receipts, DataTable activations, int reminderDays)
        {
            Range = request.QueryString["range"] ?? "month";
            To = today;
            switch (Range)
            {
                case "today": From = today; break;
                case "week": From = today.AddDays(-6); break;
                case "year": From = new DateTime(today.Year,1,1); break;
                case "custom":
                    From = ParseDate(request.QueryString["from"]); To = ParseDate(request.QueryString["to"]);
                    if (From > To) throw new ArgumentException("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.");
                    break;
                default: Range = "month"; From = today.AddDays(1-today.Day); break;
            }
            var data = new DataSet();
            using (var adapter = new SqlDataAdapter(@"
SELECT (SELECT COUNT(*) FROM dbo.NHAN_VIEN WHERE DangLam=1), (SELECT COUNT(*) FROM dbo.HUAN_LUYEN_VIEN h JOIN dbo.NHAN_VIEN n ON n.ID_MNV=h.ID_MNV WHERE n.DangLam=1);
SELECT l.NgayTap,l.KhungGio,l.ID_MNV,n.HoTen,c.TenChiTietGoi,l.SoLuongHV," + LessonStateSql + @" AS TinhTrang,(SELECT COUNT(*) FROM dbo.DIEM_DANH_PT a WHERE a.ID_Buoi=l.ID_Buoi AND a.CoMat=1) CoMat
FROM dbo.LK_LICH_TAP l JOIN dbo.NHAN_VIEN n ON n.ID_MNV=l.ID_MNV
JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG=l.ID_CTG
WHERE l.NgayTap=@today OR l.NgayTap BETWEEN @from AND @to ORDER BY l.NgayTap,l.KhungGio,l.ID_MNV,l.ID_CTG;
SELECT DISTINCT g.ID_MGT,g.TenGoiTap FROM dbo.GOI_TAP g JOIN dbo.CHI_TIET_DANG_KI c ON g.ID_MGT=c.ID_MGT;
SELECT h.ID_MHV,h.HoTen,h.NgayTao,
 (SELECT MIN(s.NgayKichHoat) FROM dbo.LICH_SU_DANG_KY s WHERE s.ID_MHV=h.ID_MHV) AS LanDau,
 MAX(CASE WHEN d.TrangThai=N'Đang hiệu lực' AND @today BETWEEN d.NgayKichHoat AND d.NgayHetHan THEN d.NgayHetHan END) AS ConDen,
 MAX(CASE WHEN d.TrangThai=N'Hết hạn' OR d.NgayHetHan<@today THEN d.NgayHetHan END) AS HetHan
FROM dbo.HOI_VIEN h LEFT JOIN dbo.LK_DANG_KY d ON d.ID_MHV=h.ID_MHV AND d.TrangThai<>N'Đã hủy'
GROUP BY h.ID_MHV,h.HoTen,h.NgayTao ORDER BY LanDau DESC,h.ID_MHV;", db))
            {
                adapter.SelectCommand.Parameters.Add("@today",SqlDbType.Date).Value=today;
                adapter.SelectCommand.Parameters.Add("@from",SqlDbType.Date).Value=From;
                adapter.SelectCommand.Parameters.Add("@to",SqlDbType.Date).Value=To;
                adapter.Fill(data);
            }
            Staff=(int)data.Tables[0].Rows[0][0]; Trainers=(int)data.Tables[0].Rows[0][1];
            Schedule=data.Tables[1]; Packages=data.Tables[2]; People=data.Tables[3];
            Members=People.Rows.Count;
            Active=People.AsEnumerable().Count(r=>!r.IsNull("ConDen"));
            Expired=People.AsEnumerable().Count(r=>r.IsNull("ConDen") && !r.IsNull("HetHan"));
            Soon=People.AsEnumerable().Where(r=>!r.IsNull("ConDen") && (DateTime)r["ConDen"]<=today.AddDays(reminderDays))
                .OrderBy(r=>r["ConDen"]).ToArray();
            NewMembers=People.AsEnumerable().Where(r=>!r.IsNull("LanDau") && InPeriod(r["LanDau"]) && (DateTime)r["LanDau"]<=today).ToArray();
            ActivePlans=registrations.AsEnumerable().Where(r=>(int)r["State"]<=1).Select(r=>r["ID_MGT"]).Distinct().Count();
            Stale=registrations.AsEnumerable().Count(r=>(int)r["Lech"]==1);
            Entries=activations.AsEnumerable().Where(r=>InPeriod(r["NgayKichHoat"]) && (DateTime)r["NgayKichHoat"]<=today).ToArray();
            Renewals=Entries.Where(r=>(long)r["LanThu"]>1).ToArray();
            Sales=receipts.AsEnumerable().Where(r=>InPeriod(r["NgayThu"])).ToArray();
            TodayIncome=receipts.AsEnumerable().Where(r=>((DateTime)r["NgayThu"]).Date==today).Sum(r=>(decimal)r["SoTien"]);
        }
        public bool InPeriod(object value) { DateTime d=((DateTime)value).Date; return d>=From && d<=To; }
    }
}
