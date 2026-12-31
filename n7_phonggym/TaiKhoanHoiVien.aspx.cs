using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace n7_phonggym
{
    public partial class TaiKhoanHoiVien : StaffPage
    {
        protected override bool RequiresAdmin { get { return true; } }
        protected readonly GymBrand Brand = GymBrand.Read();
        protected int MemberId { get; private set; }
        protected string MemberName { get; private set; }
        protected string ExistingUsername { get; private set; }
        protected string ErrorMessage { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            int memberId;
            if (!int.TryParse(Request.QueryString["id"], out memberId) || memberId <= 0)
            {
                ErrorMessage = "Không tìm thấy hội viên.";
                return;
            }

            MemberId = memberId;
            LoadAccount();
        }

        private void LoadAccount()
        {
            CreateForm.Visible = false;
            const string sql = @"SELECT h.HoTen, a.TenDangNhap FROM dbo.HOI_VIEN h
                                 LEFT JOIN dbo.TAI_KHOAN a ON a.ID_MHV = h.ID_MHV
                                 WHERE h.ID_MHV = @id";
            try
            {
                using (var connection = GymDatabase.CreateConnection())
                using (var command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@id", SqlDbType.Int).Value = MemberId;
                    connection.Open();
                    using (SqlDataReader row = command.ExecuteReader())
                    {
                        if (!row.Read())
                        {
                            ErrorMessage = "Không tìm thấy hội viên.";
                            return;
                        }

                        MemberName = row.GetString(0);
                        ExistingUsername = row.IsDBNull(1) ? null : row.GetString(1);
                        CreateForm.Visible = ExistingUsername == null;
                    }
                }
            }
            catch (SqlException)
            {
                ErrorMessage = "Chưa thể tải tài khoản hội viên. Vui lòng thử lại sau.";
            }
        }

        protected void CreateAccount_Click(object sender, EventArgs e)
        {
            if (!CreateForm.Visible)
                return;

            string username = Username.Text.Trim();
            string password = Password.Text;
            if (username.Length < 3 || username.Length > 50 || username.Any(char.IsWhiteSpace))
            {
                ErrorMessage = "Tên đăng nhập phải có từ 3 đến 50 ký tự và không chứa khoảng trắng.";
                return;
            }
            if (password.Length < 12 || password.Length > 128 || string.IsNullOrWhiteSpace(password))
            {
                ErrorMessage = "Mật khẩu phải có từ 12 đến 128 ký tự.";
                return;
            }

            const string sql = @"INSERT dbo.TAI_KHOAN (TenDangNhap, MatKhau, VaiTro, ID_MHV, TrangThai, NgayTao)
                                 VALUES (@username, @password, @role, @id, 1, GETDATE());";
            try
            {
                using (var connection = GymDatabase.CreateConnection())
                using (var command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@username", SqlDbType.NVarChar, 50).Value = username;
                    command.Parameters.Add("@password", SqlDbType.NVarChar, 128).Value = AdminPassword.Hash(password);
                    command.Parameters.Add("@role", SqlDbType.NVarChar, 20).Value = AccountSession.MemberRole;
                    command.Parameters.Add("@id", SqlDbType.Int).Value = MemberId;
                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }
            catch (SqlException ex) when (ex.Number == 2601 || ex.Number == 2627)
            {
                LoadAccount();
                if (ExistingUsername == null && ErrorMessage == null)
                    ErrorMessage = "Tên đăng nhập đã được sử dụng.";
                return;
            }
            catch (SqlException)
            {
                ErrorMessage = "Chưa thể cấp tài khoản. Vui lòng thử lại sau.";
                return;
            }

            AdminLog.Add(Session, "Cấp tài khoản hội viên", "Hội viên #" + MemberId);
            Response.Redirect(ResolveUrl("~/TaiKhoanHoiVien.aspx?id=" + MemberId), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
