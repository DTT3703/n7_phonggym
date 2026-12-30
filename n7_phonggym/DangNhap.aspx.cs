using System;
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

            const string query = @"SELECT t.ID_TK,t.TenDangNhap,t.VaiTro,t.ID_MNV,t.TrangThai,t.MatKhau,t.PhanHe,t.PhienBan,
                                    n.DangLam,h.ID_MNV AS Trainer
                                FROM dbo.TAI_KHOAN t LEFT JOIN dbo.NHAN_VIEN n ON n.ID_MNV=t.ID_MNV
                                LEFT JOIN dbo.HUAN_LUYEN_VIEN h ON h.ID_MNV=t.ID_MNV
                                WHERE t.TenDangNhap=@TenDangNhap";

            try
            {
                string connectionString = GymDatabase.ConnectionString;
                if (string.IsNullOrWhiteSpace(connectionString))
                {
                    ShowError("Hiện chưa thể đăng nhập. Vui lòng liên hệ phòng gym.");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.Add("@TenDangNhap", SqlDbType.NVarChar, 50).Value = tenDangNhap;

                    conn.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        // SAI tên đăng nhập hoặc mật khẩu -> báo lỗi, ở lại trang
                        bool found=reader.Read();
                        bool admin=found && (string)reader["VaiTro"]=="Admin";
                        if ((string)Session["LoginForm"]!=Request.Form["loginFormKey"])
                        {
                            ShowError("Biểu mẫu đã hết hạn. Hãy tải lại trang.");
                            return;
                        }
                        bool staff=found && (string)reader["VaiTro"]=="Nhân viên";
                        if (!found || !AdminPassword.Matches(matKhau,(string)reader["MatKhau"]))
                        {
                            if(admin) AdminLog.Record((int)reader["ID_TK"],"Đăng nhập","Xác thực không thành công.",false);
                            ShowError("Tên đăng nhập hoặc mật khẩu không đúng.");
                            return;
                        }

                        bool trangThai = reader["TrangThai"] != DBNull.Value
                                         && Convert.ToBoolean(reader["TrangThai"]);
                        if (staff && (reader.IsDBNull(reader.GetOrdinal("PhanHe")) || string.IsNullOrWhiteSpace((string)reader["PhanHe"])))
                        {
                            ShowError("Tài khoản chưa được phân quyền. Vui lòng liên hệ quản trị viên.");
                            return;
                        }
                        if (!trangThai || (staff && (!Equals(reader["DangLam"],true) || ((string)reader["PhanHe"]=="PT" && reader["Trainer"]==DBNull.Value))))
                        {
                            if(admin) AdminLog.Record((int)reader["ID_TK"],"Đăng nhập","Tài khoản bị khóa.",false);
                            ShowError("Tài khoản đã bị khóa. Vui lòng liên hệ phòng gym.");
                            return;
                        }

                        Session.Clear();
                        Session["AdminForm"]=Guid.NewGuid().ToString("N");
                        if (admin) Session["AdminStamp"]=AdminPassword.Stamp((string)reader["MatKhau"]);
                        if(staff)
                        {
                            Session["PhanHe"]=reader["PhanHe"];
                            Session["StaffVersion"]=Convert.ToBase64String((byte[])reader["PhienBan"]);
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
