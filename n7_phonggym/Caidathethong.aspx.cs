using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

namespace n7_phonggym
{
    public partial class CaiDatHeThong : GymAdminPage
    {
        protected override bool RequiresAdmin { get { return true; } }

        protected string Value(string key)
        {
            if (IsPostBack) return (Request.Form[key] ?? "").Trim();
            if (!Gym.Table.Columns.Contains(key)) return "";
            return Gym[key] is TimeSpan ? Field(key).Substring(0, 5) : Field(key);
        }

        private string ReadText(string key, int length, string pattern = null)
        {
            string value = Value(key);
            if (value.Length > length || (pattern != null && value != "" && !Regex.IsMatch(value, pattern)))
                throw new ArgumentException("Kiểm tra lại độ dài, số điện thoại, email và số tài khoản.");
            return value;
        }

        private TimeSpan ReadTime(string key)
        {
            TimeSpan time;
            if (!TimeSpan.TryParseExact(Value(key), @"hh\:mm", CultureInfo.InvariantCulture, out time))
                throw new ArgumentException("Giờ mở và đóng cửa phải theo định dạng 24 giờ.");
            return time;
        }

        private string ReadHolidays()
        {
            string[] dates = Request.Form.GetValues("holidayDate") ?? new string[0];
            string[] reasons = Request.Form.GetValues("holidayReason") ?? new string[0];
            if (dates.Length != reasons.Length || dates.Length > 100)
                throw new ArgumentException("Danh sách ngày nghỉ không hợp lệ hoặc vượt quá 100 ngày.");
            var entries = new List<Holiday>();
            for (int i = 0; i < dates.Length; i++)
                entries.Add(new Holiday { Date = dates[i], Reason = reasons[i].Trim() });
            Holidays = entries;
            var seen = new HashSet<string>();
            foreach (Holiday entry in entries)
            {
                DateTime date;
                if (!DateTime.TryParseExact(entry.Date, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date)
                    || !seen.Add(entry.Date) || entry.Reason.Length < 1 || entry.Reason.Length > 100)
                    throw new ArgumentException("Điền lý do và ngày nghỉ hợp lệ, không trùng nhau.");
            }
            return new JavaScriptSerializer().Serialize(entries.OrderBy(h => h.Date).ToList());
        }

        protected void SaveSettings(object sender, EventArgs e)
        {
            if (Gym == null) return;
            if (!Gym.Table.Columns.Contains("MoTa")) { ErrorMessage="Cần chạy Database/02_Update_Admin.sql trước khi lưu."; return; }
            try
            {
                const string sql = @"UPDATE dbo.CAI_DAT_GYM SET TenGym=@name, DienThoai=@phone, DiaChi=@address, MoTa=@description,
                    Email=@email, GioMo=@start, GioDong=@end, SoNgayNhac=@days, NgayNghi=@holidays,
                    Logo=@logo, AnhQR=@qr, NganHang=@bank, SoTaiKhoan=@number, ChuTaiKhoan=@owner
                    WHERE ID=1 AND PhienBan=@version";
                using (var db = Connection())
                using (var cmd = new SqlCommand(sql, db))
                {
                    var p = cmd.Parameters;
                    p.Add("@holidays", SqlDbType.NVarChar, -1).Value = ReadHolidays();
                    int days;
                    if (Value("TenGym") == "") throw new ArgumentException("Vui lòng nhập tên phòng gym.");
                    if (!int.TryParse(Value("SoNgayNhac"), out days) || days < 1 || days > 60)
                        throw new ArgumentException("Số ngày nhắc phải từ 1 đến 60.");
                    p.Add("@days", SqlDbType.Int).Value = days;
                    p.AddWithValue("@name", ReadText("TenGym", 100));
                    p.AddWithValue("@description", ReadText("MoTa",500));
                    p.AddWithValue("@phone", AdminInput.Phone(Value("DienThoai")));
                    p.AddWithValue("@address", ReadText("DiaChi", 255));
                    p.AddWithValue("@email", AdminInput.Email(Value("Email")));
                    p.AddWithValue("@start", ReadTime("GioMo"));
                    p.AddWithValue("@end", ReadTime("GioDong"));
                    p.AddWithValue("@bank", ReadText("NganHang", 100));
                    p.AddWithValue("@number", ReadText("SoTaiKhoan", 30, "^[0-9A-Za-z]+$"));
                    p.AddWithValue("@owner", ReadText("ChuTaiKhoan", 100));
                    p.Add("@logo", SqlDbType.VarBinary, -1).Value = AdminInput.ImageFile(Request, "Logo", Gym["Logo"]);
                    p.Add("@qr", SqlDbType.VarBinary, -1).Value = AdminInput.ImageFile(Request, "AnhQR", Gym["AnhQR"]);
                    p.Add("@version", SqlDbType.Timestamp).Value = Version;
                    db.Open();
                    if (cmd.ExecuteNonQuery() != 1)
                        throw new ArgumentException("Cấu hình đã được thay đổi ở cửa sổ khác. Hãy tải lại trang.");
                }
                AdminLog.Add(Session,"Cài đặt hệ thống","Đã cập nhật cấu hình phòng gym.");
                foreach (string key in new[]{"Logo","AnhQR"})
                    if(Request.Form["remove"+key]=="1" || (Request.Files[key]!=null && Request.Files[key].ContentLength>0))
                        AdminLog.Add(Session,key=="Logo"?"Thay đổi logo":"Thay đổi QR",
                            Request.Form["remove"+key]=="1"?"Gỡ ảnh.":"Cập nhật ảnh.");
                Saved("Đã lưu cài đặt phòng gym.");
            }
            catch (ArgumentException ex)
            {
                AdminLog.Add(Session,"Cài đặt hệ thống","Từ chối thay đổi.",false);
                ErrorMessage = ex.Message + " Nếu có ảnh mới, hãy chọn lại ảnh.";
            }
            catch (SqlException ex) { AdminLog.Add(Session,"Cài đặt hệ thống","Lưu không thành công.",false); ReportDatabaseError(ex); }
        }
    }
}
