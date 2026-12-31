<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Thông báo" CodeBehind="ThongBao.aspx.cs" Inherits="n7_phonggym.ThongBao" %>
<%@ Import Namespace="System.Data" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <article>
        <div class="section-head">
            <div><h2><%= Unread %> thông báo chưa đọc</h2><small>Hạn hội viên trong <%= ReminderDays %> ngày, bảo trì trong 7 ngày, các mục quá hạn và dữ liệu cần đối chiếu.</small></div>
            <% if(Unread>0){ %><button class="primary" name="read" value="all" onclick="return confirm('Đánh dấu tất cả thông báo đã đọc?')">Đọc tất cả</button><% } %>
        </div>
        <% if(Alerts.Rows.Count==0){ %><small>Chưa có thông báo.</small><% } %>
        <% foreach(DataRow r in Alerts.Rows){ %>
        <div class="adm-list adm-alert">
            <details><summary><strong><%: r["Loai"] %></strong> · <%: r["Ten"] %></summary>
                <small><%: r["ChiTiet"] %></small>
                <% if(!r.IsNull("ID_TB")){ %><a href="ThietBi.aspx?id=<%= r["ID_TB"] %>">Xem thiết bị</a><% } %>
            </details>
            <% if(r.IsNull("NgayDoc")){ %><button class="secondary" name="read" value="<%: r["Ma"] %>">Đánh dấu đã đọc</button>
            <% } else { %><small>Đã đọc · <%: ((DateTime)r["NgayDoc"]).ToString("dd/MM/yyyy HH:mm") %></small><% } %>
        </div>
        <% } %>
    </article>
</asp:Content>
