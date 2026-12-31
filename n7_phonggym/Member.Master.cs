using System;
using System.Web.UI;

namespace n7_phonggym
{
    public partial class MemberLayout : MasterPage
    {
        protected readonly GymBrand Brand = GymBrand.Read();

        protected override void OnPreRender(EventArgs e)
        {
            Page.Title += " | " + Brand.Name;
            base.OnPreRender(e);
        }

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
