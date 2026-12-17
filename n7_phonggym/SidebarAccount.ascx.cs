using System;
using System.Web.UI;

namespace n7_phonggym
{
    public partial class SidebarAccount : UserControl
    {
        protected void LogoutButton_Click(object sender, EventArgs e)
        {
            AccountSession.SignOut(Session);

            Response.Redirect(ResolveUrl("~/WebForm1.aspx"), false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
