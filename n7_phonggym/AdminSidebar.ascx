<%@ Control Language="C#" %>
<%@ Register Src="~/SidebarAccount.ascx" TagPrefix="gym" TagName="SidebarAccount" %>
<%@ Import Namespace="n7_phonggym" %>
<script runat="server">
    protected string CurrentLink(string page)
    {
        return string.Equals(Request.AppRelativeCurrentExecutionFilePath, "~/" + page, StringComparison.OrdinalIgnoreCase)
            ? "page" : "false";
    }
</script>

<aside id="side">
    <% var admin = Page as GymAdminPage;
       var brand = admin==null && AccountSession.IsAdmin(Session) ? GymBrand.Read() : null; %>
    <div class="gym-sidebar-brand">
        <% if (admin != null && admin.Gym != null && !admin.Gym.IsNull("Logo")) { %>
            <img class="gym-logo gym-logo-uploaded" src="<%= admin.ImageUrl("Logo") %>" alt="" />
        <% } else if (brand!=null) { %>
            <img class="gym-logo gym-logo-uploaded" src="<%: brand.Logo %>" alt="" />
        <% } else { %>
            <img class="gym-logo" src="Content/gym-logo.png" alt="" />
        <% } %>
        <div class="gym-brand-text"><strong><%: brand!=null ? brand.Name : admin == null || admin.Gym == null ? "N7" : admin.Field("TenGym") %></strong><small>QUẢN LÝ PHÒNG GYM</small></div>
    </div>
    <nav aria-label="Menu chính">
        <a href="WebForm1.aspx" aria-current='<%= CurrentLink("WebForm1.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#grid"/></svg>Tổng quan</a>
        <a href="QuanLyHoiVien.aspx" aria-current='<%= CurrentLink("QuanLyHoiVien.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#people"/></svg>Quản lý hội viên</a>
        <a href="GoiTap.aspx" aria-current='<%= CurrentLink("GoiTap.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#box"/></svg>Gói tập &amp; Dịch vụ</a>
        <a href="LichTap.aspx" aria-current='<%= CurrentLink("LichTap.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#calendar"/></svg>Lịch tập &amp; PT</a>
        <a href="Nhanvien.aspx" aria-current='<%= CurrentLink("Nhanvien.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#id"/></svg>Nhân viên</a>
        <% if (AccountSession.IsAdmin(Session)) { %>
        <a href="ThietBi.aspx" aria-current='<%= CurrentLink("ThietBi.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#gym"/></svg>Quản lý thiết bị</a>
        <a href="BaoCao.aspx" aria-current='<%= CurrentLink("BaoCao.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#wallet"/></svg>Thống kê &amp; Báo cáo</a>
        <a href="NhatKy.aspx" aria-current='<%= CurrentLink("NhatKy.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#clock"/></svg>Nhật ký hoạt động</a>
        <a href="Caidathethong.aspx" aria-current='<%= CurrentLink("Caidathethong.aspx") %>'><svg aria-hidden="true"><use href="Content/gym.svg#settings"/></svg>Cài đặt hệ thống</a>
        <% } %>
    </nav>
    <gym:SidebarAccount runat="server" ID="account" />
</aside>
<div id="shade" hidden></div>
<script src="Scripts/gym-navigation.js" defer="defer"></script>
