using System;
using System.Web;
using System.Web.SessionState;
using System.Web.UI;

namespace n7_phonggym
{
    public static class AccountSession
    {
        public const string MemberRole = "Hội viên";
        public const string LoginPage = "~/DangNhap.aspx";
        public const string MemberHome = "~/HoiVien.aspx";
        public const string StaffHome = "~/WebForm1.aspx";

        public static bool IsMember(HttpSessionState session) { return HasRole(session, MemberRole); }
        public static bool IsAdmin(HttpSessionState session) { return HasRole(session, "Admin"); }
        public static bool IsStaff(HttpSessionState session) { return IsAdmin(session) || HasRole(session, "Nhân viên"); }

        public static string Home(HttpSessionState session)
        {
            if (IsMember(session)) return MemberHome;
            switch (session["PhanHe"] as string)
            {
                case "PT": return "~/LichTap.aspx";
                case "KyThuat": return "~/ThietBi.aspx";
                case "KeToan": return "~/BaoCao.aspx";
                case "Ca": return "~/CaLam.aspx";
                default: return StaffHome;
            }
        }

        public static bool Can(HttpSessionState session, string page)
        {
            if (IsAdmin(session)) return true;
            if (!IsStaff(session)) return false;
            string role = session["PhanHe"] as string;
            switch (page.ToLowerInvariant())
            {
                case "calam.aspx": return true;
                case "nhanvien.aspx": case "catap.aspx": return role == "QuanLy";
                case "lichtap.aspx": return role == "QuanLy" || role == "PT" || role == "LeTan";
                case "thietbi.aspx": return role == "KyThuat" || role == "QuanLy";
                case "baocao.aspx": return role == "KeToan" || role == "QuanLy";
                case "webform1.aspx": case "quanlyhoivien.aspx": case "goitap.aspx":
                    return role == "QuanLy" || role == "LeTan";
                default: return false;
            }
        }

        internal static bool ActiveStaff(HttpSessionState session)
        {
            if (session["StaffVersion"] == null || !(session["ID_MNV"] is int)) return false;
            try
            {
                using (var db = GymDatabase.CreateConnection())
                using (var cmd = db.CreateCommand())
                {
                    cmd.CommandText = @"SELECT t.PhienBan FROM dbo.TAI_KHOAN t JOIN dbo.NHAN_VIEN n ON n.ID_MNV=t.ID_MNV
                        WHERE t.ID_TK=@id AND t.ID_MNV=@nv AND t.VaiTro=N'Nhân viên' AND t.TrangThai=1 AND n.DangLam=1
                        AND (t.PhanHe<>'PT' OR EXISTS (SELECT 1 FROM dbo.HUAN_LUYEN_VIEN WHERE ID_MNV=n.ID_MNV))";
                    cmd.Parameters.AddWithValue("@id", session["ID_TK"]);
                    cmd.Parameters.AddWithValue("@nv", session["ID_MNV"]);
                    db.Open();
                    var stamp = cmd.ExecuteScalar() as byte[];
                    return stamp != null && Convert.ToBase64String(stamp) == (string)session["StaffVersion"];
                }
            }
            catch (System.Data.SqlClient.SqlException) { return false; }
        }

        public static void SignOut(HttpSessionState session)
        {
            AdminLog.Add(session,"Đăng xuất","Kết thúc phiên quản trị.");
            session.Clear();
            session.Abandon();
        }

        internal static bool ActiveAdmin(HttpSessionState session)
        {
            if (!IsAdmin(session) || session["AdminStamp"]==null) return false;
            string connectionString=GymDatabase.ConnectionString;
            if(string.IsNullOrWhiteSpace(connectionString)) return false;
            try
            {
                using(var db=new System.Data.SqlClient.SqlConnection(connectionString))
                using(var cmd=db.CreateCommand())
                {
                    cmd.CommandText=@"SELECT MatKhau FROM dbo.TAI_KHOAN WHERE ID_TK=@id AND VaiTro='Admin'
                        AND TrangThai=1 AND TenDangNhap=@name";
                    cmd.Parameters.AddWithValue("@id",session["ID_TK"]);
                    cmd.Parameters.AddWithValue("@name",session["TenDangNhap"]);
                    db.Open();
                    string stored=cmd.ExecuteScalar() as string;
                    return stored!=null && AdminPassword.Stamp(stored)==(string)session["AdminStamp"];
                }
            }
            catch(System.Data.SqlClient.SqlException) { return false; }
        }

        private static bool HasRole(HttpSessionState session, string role)
        {
            return session != null && session["ID_TK"] is int &&
                string.Equals(Convert.ToString(session["VaiTro"]).Trim(), role, StringComparison.OrdinalIgnoreCase);
        }
    }

    public abstract class StaffPage : Page
    {
        protected bool IsAdminAccount { get { return AccountSession.IsAdmin(Session); } }
        protected virtual bool RequiresAdmin { get { return false; } }

        protected override void OnPreInit(EventArgs e)
        {
            Response.Cache.SetNoStore();
            if (AccountSession.IsMember(Session))
                Response.Redirect(ResolveUrl(AccountSession.MemberHome));
            if (!AccountSession.IsStaff(Session))
                Response.Redirect(ResolveUrl(AccountSession.LoginPage));
            if (IsAdminAccount ? !AccountSession.ActiveAdmin(Session) : !AccountSession.ActiveStaff(Session))
            {
                AccountSession.SignOut(Session);
                Response.Redirect(ResolveUrl(AccountSession.LoginPage));
            }
            if ((RequiresAdmin && !IsAdminAccount) || !AccountSession.Can(Session, System.IO.Path.GetFileName(Request.Path)))
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Response.Write("<!doctype html><html lang='vi'><meta charset='utf-8'><title>Không có quyền truy cập</title>" +
                    "<p>Bạn không có quyền truy cập chức năng này.</p><a href='" +
                    ResolveUrl(AccountSession.Home(Session)) + "'>Về trang chính</a></html>");
                Response.End();
                return;
            }

            ViewStateUserKey = (string)Session["AdminForm"] ?? Session.SessionID;
            base.OnPreInit(e);
        }
    }
}
