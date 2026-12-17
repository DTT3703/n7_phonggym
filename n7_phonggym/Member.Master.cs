using System;
using System.Web.UI;

namespace n7_phonggym
{
    public partial class MemberLayout : MasterPage
    {
        protected bool DataLoaded { get { return ((MemberPage)Page).DataLoaded; } }

        protected string CurrentLink(string page)
        {
            return string.Equals(Request.AppRelativeCurrentExecutionFilePath, page, StringComparison.OrdinalIgnoreCase)
                ? "page" : "false";
        }

        protected void Logout_Click(object sender, EventArgs e)
        {
            AccountSession.SignOut(Session);
            Response.Redirect(ResolveUrl(AccountSession.LoginPage), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
