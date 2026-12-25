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
            return IsMember(session) ? MemberHome : StaffHome;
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
            var setting=System.Configuration.ConfigurationManager.ConnectionStrings["GymConnectionString"];
            if(setting==null) return false;
            try
            {
                using(var db=new System.Data.SqlClient.SqlConnection(setting.ConnectionString))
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
            if (IsAdminAccount && !AccountSession.ActiveAdmin(Session))
            {
                AccountSession.SignOut(Session);
                Response.Redirect(ResolveUrl(AccountSession.LoginPage));
            }
            if (RequiresAdmin && !IsAdminAccount)
                throw new HttpException(403, "Chỉ quản trị viên được truy cập chức năng này.");

            ViewStateUserKey = Session.SessionID;
            base.OnPreInit(e);
        }
    }
}
