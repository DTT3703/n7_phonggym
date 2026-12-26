using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace n7_phonggym
{
    public partial class DangNhap : Page
    {
        protected readonly GymBrand Brand=GymBrand.Read();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["LoginForm"]==null) Session["LoginForm"]=Guid.NewGuid().ToString("N");
            if (!IsPostBack)
            {
                if (AccountSession.IsStaff(Session) || AccountSession.IsMember(Session))
                {
                    RedirectToHome();
                    return;
                }

                if (Request.IsLocal && Brand.ConnectionIssue!=null)
                    ShowError(Brand.ConnectionIssue);

                // Tự điền lại tên đăng nhập nếu có cookie "ghi nhớ đăng nhập"
                HttpCookie cookie = Request.Cookies["RememberLogin"];
                if (cookie != null && cookie.Values["TenDangNhap"] != null)
                {
                    txtUsername.Text = cookie.Values["TenDangNhap"];
                    chkRemember.Checked = true;
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string tenDangNhap = txtUsername.Text.Trim();
            string matKhau = txtPassword.Text;

            if (string.IsNullOrEmpty(tenDangNhap) || string.IsNullOrEmpty(matKhau))
            {
                ShowError("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
                return;
            }

            if (tenDangNhap.Length > 50 || matKhau.Length > 128)
            {
                ShowError("Tên đăng nhập hoặc mật khẩu không đúng.");
                return;
            }

            const string query = @"SELECT ID_TK, TenDangNhap, VaiTro, ID_MNV, TrangThai,
                                          CASE WHEN VaiTro = N'Admin' THEN MatKhau END AS AdminSecret,
                                          CASE WHEN VaiTro = @HoiVien THEN MatKhau END AS MatKhauHoiVien
                                   FROM dbo.TAI_KHOAN
                                   WHERE TenDangNhap = @TenDangNhap AND (VaiTro = @HoiVien OR VaiTro = N'Admin' OR MatKhau = @MatKhau)";

            try
            {
                ConnectionStringSettings setting = ConfigurationManager.ConnectionStrings["GymConnectionString"];
                if (setting == null)
                {
                    ShowError("Hiện chưa thể đăng nhập. Vui lòng liên hệ phòng gym.");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(setting.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@TenDangNhap", SqlDbType.NVarChar, 50).Value = tenDangNhap;
                    cmd.Parameters.Add("@MatKhau", SqlDbType.NVarChar, 128).Value = matKhau.Trim();
                    cmd.Parameters.Add("@HoiVien", SqlDbType.NVarChar, 20).Value = AccountSession.MemberRole;

                    conn.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        // SAI tên đăng nhập hoặc mật khẩu -> báo lỗi, ở lại trang
                        bool found=reader.Read();
                        bool admin=found && reader["AdminSecret"]!=DBNull.Value;
                        if (admin && (string)Session["LoginForm"]!=Request.Form["loginFormKey"])
                        {
                            ShowError("Biểu mẫu đã hết hạn. Hãy tải lại trang.");
                            return;
                        }
                        if (!found || (admin && !AdminPassword.Matches(matKhau, (string)reader["AdminSecret"])) || (string.Equals(Convert.ToString(reader["VaiTro"]).Trim(),
                            AccountSession.MemberRole, StringComparison.OrdinalIgnoreCase) &&
                            !string.Equals(matKhau, Convert.ToString(reader["MatKhauHoiVien"]), StringComparison.Ordinal)))
                        {
                            if(admin) AdminLog.Record((int)reader["ID_TK"],"Đăng nhập","Xác thực không thành công.",false);
                            ShowError("Tên đăng nhập hoặc mật khẩu không đúng.");
                            return;
                        }

                        bool trangThai = reader["TrangThai"] != DBNull.Value
                                         && Convert.ToBoolean(reader["TrangThai"]);
                        if (!trangThai)
                        {
                            if(admin) AdminLog.Record((int)reader["ID_TK"],"Đăng nhập","Tài khoản bị khóa.",false);
                            ShowError("Tài khoản đã bị khóa. Vui lòng liên hệ phòng gym.");
                            return;
                        }

                        Session.Clear();
                        if (admin)
                        {
                            Session["AdminStamp"]=AdminPassword.Stamp((string)reader["AdminSecret"]);
                            Session["AdminForm"]=Guid.NewGuid().ToString("N");
                        }
                        Session["ID_TK"] = reader["ID_TK"];
                        Session["TenDangNhap"] = reader["TenDangNhap"].ToString();
                        Session["VaiTro"] = reader["VaiTro"].ToString();
                        Session["ID_MNV"] = reader["ID_MNV"] == DBNull.Value ? null : reader["ID_MNV"];
                    }
                }
            }
            catch (ArgumentException) when (Brand.ConnectionIssue!=null)
            {
                ShowError(Request.IsLocal ? Brand.ConnectionIssue : "Hiện chưa thể đăng nhập. Vui lòng liên hệ phòng gym.");
                return;
            }
            catch (SqlException ex)
            {
                ShowError(Request.IsLocal ? GymBrand.SqlHint(ex.Number) : "Hiện chưa thể đăng nhập. Vui lòng thử lại sau.");
                return;
            }

            AdminLog.Add(Session,"Đăng nhập","Bắt đầu phiên quản trị.");
            // Ghi nhớ đăng nhập bằng cookie (30 ngày)
            if (chkRemember.Checked)
            {
                HttpCookie cookie = new HttpCookie("RememberLogin");
                cookie.Values["TenDangNhap"] = tenDangNhap;
                cookie.Expires = DateTime.Now.AddDays(30);
                Response.Cookies.Add(cookie);
            }
            else
            {
                Response.Cookies.Add(new HttpCookie("RememberLogin") { Expires = DateTime.Now.AddDays(-1) });
            }

            RedirectToHome();
        }

        private void RedirectToHome()
        {
            Response.Redirect(ResolveUrl(AccountSession.Home(Session)), false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowError(string message)
        {
            litMessage.Text = Server.HtmlEncode(message);
            pnlAlert.Visible = true;
        }
    }
}
