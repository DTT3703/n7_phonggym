using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Net.Mail;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;

namespace n7_phonggym
{
    public static class AdminInput
    {
        public static string Text(string value,int limit,bool required=true)
        {
            value=(value??"").Trim();
            if (value.Length>limit || (required && value.Length==0))
                throw new ArgumentException("Điền đủ trường bắt buộc và kiểm tra độ dài nội dung.");
            return value;
        }
        public static string Phone(string value)
        {
            int digits=value.Count(c=>c>='0' && c<='9');
            if (value!="" && (digits<8 || digits>15 || value.Length>25 || !Regex.IsMatch(value,@"^\+?[0-9][0-9 .()-]*[0-9]$")))
                throw new ArgumentException("Điện thoại phải có từ 8 đến 15 chữ số.");
            return value;
        }
        public static string Email(string value)
        {
            if (value!="" && (value.Length>150 || !Regex.IsMatch(value,@"^[^\s@.]+(?:\.[^\s@.]+)*@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$")))
                throw new ArgumentException("Email không đúng định dạng.");
            if (value!="")
            {
                try
                {
                    if (new MailAddress(value).Address!=value) throw new FormatException();
                }
                catch (FormatException) { throw new ArgumentException("Email không đúng định dạng."); }
            }
            return value;
        }
        public static object ImageFile(HttpRequest request,string key,object original)
        {
            var file=request.Files[key];
            if (request.Form["remove"+key]=="1") return DBNull.Value;
            if (file==null || (file.FileName=="" && file.ContentLength==0)) return original;
            const string error="Chọn ảnh PNG, JPG hoặc JPEG hợp lệ, tối đa 2 MB và 3000 × 3000 px.";
            if (file.ContentLength>2097152 || !Regex.IsMatch(file.FileName,@"\.(png|jpe?g)$",RegexOptions.IgnoreCase))
                throw new ArgumentException(error);
            try
            {
                using(var source=Image.FromStream(file.InputStream,false,false))
                {
                    if ((source.RawFormat.Guid!=ImageFormat.Png.Guid && source.RawFormat.Guid!=ImageFormat.Jpeg.Guid)
                        || source.Width>3000 || source.Height>3000) throw new ArgumentException(error);
                    using(var bitmap=new Bitmap(source))
                    using(var output=new MemoryStream())
                    {
                        bitmap.Save(output,ImageFormat.Png);
                        if(output.Length>4194304) throw new ArgumentException(error);
                        return output.ToArray();
                    }
                }
            }
            catch(Exception ex) when(ex is ArgumentException || ex is OutOfMemoryException || ex is System.Runtime.InteropServices.ExternalException)
            { throw new ArgumentException(error); }
        }
        public static string Picture(object image,string fallback="Content/gym-logo.png")
        {
            return image is byte[] ? "data:image/png;base64,"+Convert.ToBase64String((byte[])image) : fallback;
        }
    }

    public sealed class GymBrand
    {
        public string Name="N7", Logo="Content/gym-logo.png";
        public string ConnectionIssue { get; private set; }
        public bool InitialAdmin { get; private set; }
        internal const string SchemaHint = "CSDL thiếu bảng hoặc cột cần thiết. Kiểm tra kết nối trong Database.local.config, dừng website rồi chạy Chay-N7.cmd để sao lưu và cập nhật.";

        internal static string SqlHint(int number)
        {
            switch (number)
            {
                case 207:
                case 208:
                    return SchemaHint;
                case 4060:
                    return "Không mở được CSDL. Kiểm tra tên máy chủ và Initial Catalog trong cấu hình SQL của phòng gym. Nếu cài mới, chạy toàn bộ n7_phonggym.sql trong SSMS trên đúng máy chủ.";
                case 18456:
                case 229:
                    return "Không mở được CSDL. Kiểm tra Initial Catalog trong cấu hình SQL của phòng gym và quyền của tài khoản Windows.";
                default:
                    return "Không kết nối được SQL Server. Kiểm tra dịch vụ SQL và Data Source trong cấu hình SQL của phòng gym.";
            }
        }

        public static GymBrand Read()
        {
            var brand=new GymBrand();
            string connectionString=GymDatabase.ConnectionString;
            if (string.IsNullOrWhiteSpace(connectionString))
            {
                brand.ConnectionIssue="Kiểm tra mục GymDatabase trong Database.local.config.";
                return brand;
            }
            try
            {
                using(var db=new SqlConnection(connectionString))
                using(var cmd=new SqlCommand(@"SELECT TenGym, Logo,
                    CASE WHEN COL_LENGTH('dbo.CAI_DAT_GYM','MoTa') IS NOT NULL
                        AND COL_LENGTH('dbo.LK_LICH_TAP','ID_Buoi') IS NOT NULL
                        AND COL_LENGTH('dbo.HOI_VIEN','PhienBan') IS NOT NULL
                        AND COL_LENGTH('dbo.HOI_VIEN','NgayTao') IS NOT NULL
                        AND COL_LENGTH('dbo.GOI_TAP','PhienBan') IS NOT NULL
                        AND OBJECT_ID('dbo.LICH_SU_DANG_KY','U') IS NOT NULL
                        AND COL_LENGTH('dbo.TAI_KHOAN','PhanHe') IS NOT NULL
                        AND COL_LENGTH('dbo.TAI_KHOAN','PhienBan') IS NOT NULL
                        AND COL_LENGTH('dbo.NHAN_VIEN','DangLam') IS NOT NULL
                        AND COL_LENGTH('dbo.CHI_TIET_DANG_KI','MoDangKy') IS NOT NULL
                        AND COL_LENGTH('dbo.LK_LICH_TAP','TinhTrang') IS NOT NULL
                        AND COL_LENGTH('dbo.LK_DANG_KY','LuotPTCon') IS NOT NULL
                        AND OBJECT_ID('dbo.DIEM_DANH_PT','U') IS NOT NULL
                        AND OBJECT_ID('dbo.HO_SO_ADMIN','U') IS NOT NULL
                        AND OBJECT_ID('dbo.NHAT_KY_ADMIN','U') IS NOT NULL
                        AND OBJECT_ID('dbo.THIET_BI','U') IS NOT NULL
                        AND OBJECT_ID('dbo.BAO_TRI_THIET_BI','U') IS NOT NULL
                        AND OBJECT_ID('dbo.THONG_BAO_DA_DOC','U') IS NOT NULL
                        THEN 1 ELSE 0 END AS AdminReady,
                    CASE WHEN EXISTS(SELECT 1 FROM dbo.TAI_KHOAN
                        WHERE VaiTro=N'Admin' AND TrangThai=1
                          AND MatKhau LIKE N'N7$INIT$%') THEN 1 ELSE 0 END AS InitialAdmin
                    FROM dbo.CAI_DAT_GYM WHERE ID=1",db))
                {
                    db.Open();
                    using(var row=cmd.ExecuteReader())
                    {
                        if (!row.Read())
                            brand.ConnectionIssue="Thiếu cấu hình phòng gym ID=1. Kiểm tra đúng CSDL và dữ liệu trong bảng CAI_DAT_GYM.";
                        else
                        {
                            brand.Name=(string)row[0];
                            brand.Logo=AdminInput.Picture(row[1]);
                            brand.InitialAdmin=(int)row["InitialAdmin"]==1;
                            if ((int)row["AdminReady"]==0)
                                brand.ConnectionIssue=SchemaHint;
                        }
                    }
                }
            }
            catch (SqlException ex) { brand.ConnectionIssue=SqlHint(ex.Number); }
            catch (ArgumentException) { brand.ConnectionIssue="Kiểm tra cú pháp chuỗi kết nối trong cấu hình SQL của phòng gym."; }
            return brand;
        }
    }
}
