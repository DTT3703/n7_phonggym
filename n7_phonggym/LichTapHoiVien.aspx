<%@ Page Language="C#" MasterPageFile="~/Member.Master" CodeBehind="LichTapHoiVien.aspx.cs" Inherits="n7_phonggym.LichTapHoiVien" Title="Lịch tập | N7 Fitness" %>

<asp:Content ID="ScheduleContent" ContentPlaceHolderID="MemberContent" runat="server">
    <section class="panel detail-panel" aria-labelledby="training-heading">
        <div class="section-heading">
            <span class="stat-icon"><i class="bi bi-calendar3" aria-hidden="true"></i></span>
            <h1 id="training-heading">Lịch tập của tôi</h1>
        </div>
        <% if (Upcoming.Count == 0) { %>
            <p class="empty-state">Chưa có lịch tập sắp tới trong các gói của bạn.</p>
        <% } else { %>
            <ul class="data-list">
                <% foreach (var training in Upcoming) { %>
                    <li class="training">
                        <time class="training-date" datetime='<%: training.Day.ToString("yyyy-MM-dd") %>'><strong><%: training.Day.ToString("dd") %></strong><span>Tháng <%: training.Day.Month %></span></time>
                        <div><h2><%: training.PackageName %></h2><p><%: training.Time %> · HLV <%: training.Coach %></p></div>
                    </li>
                <% } %>
            </ul>
        <% } %>
    </section>
    <% if(Journal.Rows.Count>0){ %>
    <section class="panel detail-panel" style="margin-top:20px; overflow-wrap:anywhere">
        <h2>Sổ tập &amp; InBody</h2>
        <% foreach(System.Data.DataRow r in Journal.Rows){ %>
        <article style="padding:16px 0;border-bottom:1px solid #ddd">
            <b><%= ((DateTime)r["NgayGhi"]).ToString("dd/MM/yyyy HH:mm") %> · PT <%: r["HoTen"] %></b>
            <p><%: r.IsNull("CanNang")?"":"Cân nặng "+r["CanNang"]+" kg · " %>
            <%: r.IsNull("KhoiCo")?"":"Khối cơ "+r["KhoiCo"]+" kg · " %>
            <%: r.IsNull("TyLeMo")?"":"Mỡ "+r["TyLeMo"]+"%" %></p>
            <% if((string)r["GiaoAn"]!=""){ %><p style="white-space:pre-wrap"><b>Giáo án</b> · <%: r["GiaoAn"] %></p><% } %>
            <% if((string)r["DinhDuong"]!=""){ %><p style="white-space:pre-wrap"><b>Dinh dưỡng</b> · <%: r["DinhDuong"] %></p><% } %>
        </article>
        <% } %>
    </section>
    <% } %>
</asp:Content>
