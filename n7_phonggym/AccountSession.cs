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
            session.Clear();
            session.Abandon();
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
            if (RequiresAdmin && !IsAdminAccount)
                throw new HttpException(403, "Chỉ quản trị viên được truy cập chức năng này.");

            ViewStateUserKey = Session.SessionID;
            base.OnPreInit(e);
        }
    }
}
