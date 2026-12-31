using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

namespace n7_phonggym
{
    public partial class WebForm1 : GymAdminPage
    {
        protected DataTable Members, Plans, Registrations, Receipts, Activations;
        protected decimal Cash, Transfers;
        protected int ActiveMembers, Expiring, Sessions;
        protected readonly string[] Labels = { "Đang hiệu lực", "Sắp hết hạn", "Hết hạn", "Đã hủy", "Sắp bắt đầu" };
        protected int[] Counts;
        protected readonly CultureInfo Vi = CultureInfo.GetCultureInfo("vi-VN");
        protected string Money(decimal amount) { return amount.ToString("#,##0.##", Vi) + " ₫"; }
        protected string Initials(string name)
        {
            var parts = name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            return string.Concat(parts.Skip(Math.Max(0, parts.Length - 2)).Select(s => s.Substring(0, 1))).ToUpper(Vi);
        }

        protected override void LoadContent()
        {
            if (!IsPostBack) ViewState["requestId"] = Guid.NewGuid();
            const string sql = @"
SELECT ID_MHV, HoTen FROM dbo.HOI_VIEN ORDER BY HoTen, ID_MHV;
SELECT c.ID_CTG, c.TenChiTietGoi, g.TenGoiTap, g.SoThang, g.MucGia,
       c.SoLuongHVToiDa - (SELECT COUNT(*) FROM dbo.LK_DANG_KY d WHERE d.ID_CTG=c.ID_CTG
       AND d.TrangThai=N'Đang hiệu lực' AND d.NgayHetHan>=@today
       AND d.NgayKichHoat<=DATEADD(month,g.SoThang,@today)) AS ConCho
FROM dbo.CHI_TIET_DANG_KI c JOIN dbo.GOI_TAP g ON g.ID_MGT=c.ID_MGT WHERE c.MoDangKy=1 ORDER BY c.ID_CTG;
" + AdminStats.RegistrationSql + AdminStats.ReceiptSql + AdminStats.ActivationSql + @"
SELECT COUNT(*) FROM dbo.LK_LICH_TAP WHERE NgayTap=@today AND TinhTrang<>N'Đã hủy';";
            var data = new DataSet();
            using (var db = Connection())
            using (var adapter = new SqlDataAdapter(sql, db))
            {
                adapter.SelectCommand.Parameters.Add("@today", SqlDbType.Date).Value = Today;
                adapter.SelectCommand.Parameters.Add("@days", SqlDbType.Int).Value = Gym["SoNgayNhac"];
                adapter.Fill(data);
            }
            Members = data.Tables[0];
            Plans = data.Tables[1];
            Registrations = data.Tables[2];
            Receipts = data.Tables[3];
            Activations = data.Tables[4];
            Sessions = (int)data.Tables[5].Rows[0][0];
            if (AdminMode)
                using (var db = Connection()) Stats = new AdminStats(db, Request, Today, Registrations, Receipts, Activations, ReminderDays);
            Counts = new int[Labels.Length];
            foreach (DataRow row in Registrations.Rows) Counts[(int)row["State"]]++;
            Expiring = Counts[1];
            ActiveMembers = Registrations.AsEnumerable().Where(r => (int)r["State"] <= 1)
                .Select(r => (int)r["ID_MHV"]).Distinct().Count();
            var start = Today.AddDays(1 - Today.Day);
            foreach (DataRow row in Receipts.Rows)
            {
                var date = (DateTime)row["NgayThu"];
                if (date < start || date >= start.AddMonths(1)) continue;
                if ((string)row["HinhThuc"] == "QR") Transfers += (decimal)row["SoTien"];
                else Cash += (decimal)row["SoTien"];
            }
        }

        protected void RegisterPlan(object sender, EventArgs e)
        {
            if (Gym == null) return;
            int member, plan;
            decimal amount;
            string method = Request.Form["method"];
            if (!int.TryParse(Request.Form["member"], out member) || !int.TryParse(Request.Form["plan"], out plan)
                || !decimal.TryParse(Request.Form["amount"], NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out amount)
                || (method != "CASH" && method != "QR") || Request.Form["received"] != "yes")
            {
                ErrorMessage = "Chọn hội viên, gói tập và xác nhận đã nhận đủ tiền.";
                return;
            }

            // The registration key is (member, class). Reuse expired rows and keep each receipt separately.
            const string sql = @"
DECLARE @start date=CAST(GETDATE() AS date), @end date, @price decimal(12,2), @name nvarchar(100),
        @visits int, @pt int, @capacity int;
IF EXISTS (SELECT 1 FROM dbo.PHIEU_THU_GOI WITH (UPDLOCK,HOLDLOCK) WHERE MaYeuCau=@request)
    THROW 51000, N'Phiếu thu này đã được ghi nhận.', 1;
IF @method='QR' AND NOT EXISTS (SELECT 1 FROM dbo.CAI_DAT_GYM WITH (HOLDLOCK)
    WHERE ID=1 AND AnhQR IS NOT NULL AND PhienBan=@version)
    THROW 51000, N'Mã QR chưa được thiết lập hoặc đã thay đổi. Hãy kiểm tra lại.', 1;
SELECT @end=DATEADD(month,g.SoThang,@start), @price=g.MucGia, @name=g.TenGoiTap,
       @pt=g.SoLuotPT, @visits=g.SoLuotPT+g.SoLuotTuDo, @capacity=c.SoLuongHVToiDa
FROM dbo.CHI_TIET_DANG_KI c WITH (UPDLOCK,HOLDLOCK)
JOIN dbo.GOI_TAP g WITH (HOLDLOCK) ON g.ID_MGT=c.ID_MGT WHERE c.ID_CTG=@plan AND c.MoDangKy=1;
IF @price IS NULL OR @amount<>@price OR NOT EXISTS (SELECT 1 FROM dbo.HOI_VIEN WITH (HOLDLOCK) WHERE ID_MHV=@member)
    THROW 51000, N'Hội viên hoặc gói tập đã thay đổi. Hãy kiểm tra lại.', 1;
IF EXISTS (SELECT 1 FROM dbo.LK_DANG_KY WITH (UPDLOCK,HOLDLOCK) WHERE ID_MHV=@member
    AND ID_CTG=@plan AND TrangThai=N'Đang hiệu lực' AND NgayHetHan>=@start)
    THROW 51000, N'Hội viên đã có đăng ký còn hạn hoặc sắp bắt đầu cho gói này.', 1;
IF (SELECT COUNT(*) FROM dbo.LK_DANG_KY WITH (UPDLOCK,HOLDLOCK) WHERE ID_CTG=@plan
    AND TrangThai=N'Đang hiệu lực' AND NgayHetHan>=@start AND NgayKichHoat<=@end)>=@capacity
    THROW 51000, N'Ca tập đã đủ số lượng hội viên.', 1;
IF EXISTS (SELECT 1 FROM dbo.DIEM_DANH_PT a JOIN dbo.LK_LICH_TAP l ON l.ID_Buoi=a.ID_Buoi
    WHERE a.ID_MHV=@member AND l.ID_CTG=@plan AND l.TinhTrang=N'Đã đặt')
    THROW 51000, N'Hãy xử lý buổi PT còn mở trước khi gia hạn gói.', 1;
UPDATE dbo.LK_DANG_KY SET NgayKichHoat=@start, NgayHetHan=@end, SoLuotConLai=@visits,LuotPTCon=@pt,
    TrangThai=N'Đang hiệu lực' WHERE ID_MHV=@member AND ID_CTG=@plan;
IF @@ROWCOUNT=0
    INSERT dbo.LK_DANG_KY (ID_MHV,ID_CTG,NgayKichHoat,NgayHetHan,SoLuotConLai,LuotPTCon,TrangThai)
    VALUES (@member,@plan,@start,@end,@visits,@pt,N'Đang hiệu lực');
INSERT dbo.PHIEU_THU_GOI (MaYeuCau,ID_MHV,ID_CTG,ID_TK,TenGoi,NgayKichHoat,NgayHetHan,SoTien,HinhThuc)
VALUES (@request,@member,@plan,@staff,@name,@start,@end,@price,@method);
DECLARE @receipt bigint=CONVERT(bigint,SCOPE_IDENTITY());
INSERT dbo.LICH_SU_DANG_KY(ID_MHV,ID_CTG,NgayKichHoat,NgayHetHan,ID_Phieu)
VALUES (@member,@plan,@start,@end,@receipt);
INSERT dbo.NHAT_KY_ADMIN(ID_TK,TenDangNhap,VaiTro,HanhDong,NoiDung,ThanhCong)
SELECT ID_TK,TenDangNhap,VaiTro,N'Thu tiền gói tập',
       CONCAT(N'Phiếu PT',@receipt,N' · HV',@member,N' · ca #',@plan,N' · ',@price,N' đ · ',@method),1
FROM dbo.TAI_KHOAN WHERE ID_TK=@staff;";
            try
            {
                using (var db = Connection())
                {
                    db.Open();
                    using (var transaction = db.BeginTransaction())
                    using (var cmd = new SqlCommand(sql, db, transaction))
                    {
                        cmd.Parameters.AddWithValue("@request", (Guid)ViewState["requestId"]);
                        cmd.Parameters.AddWithValue("@staff", (int)Session["ID_TK"]);
                        cmd.Parameters.AddWithValue("@member", member);
                        cmd.Parameters.AddWithValue("@plan", plan);
                        cmd.Parameters.AddWithValue("@amount", amount);
                        cmd.Parameters.Add("@method", SqlDbType.VarChar, 4).Value = method;
                        cmd.Parameters.Add("@version", SqlDbType.Timestamp).Value = Version;
                        cmd.ExecuteNonQuery();
                        transaction.Commit();
                    }
                }
                Saved("Đã kích hoạt gói và ghi nhận " + Money(amount) + (method == "QR" ? " qua QR." : " tiền mặt."));
            }
            catch (SqlException ex)
            {
                if (ex.Number == 51000)
                {
                    ErrorMessage = ex.Message;
                    ViewState["version"] = Gym["PhienBan"];
                    ViewState["requestId"] = Guid.NewGuid();
                }
                else ReportDatabaseError(ex);
            }
        }
    }
}
