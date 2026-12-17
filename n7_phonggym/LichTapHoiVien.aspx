<%@ Page Language="C#" MasterPageFile="~/Member.Master" CodeBehind="LichTapHoiVien.aspx.cs" Inherits="n7_phonggym.LichTapHoiVien" Title="Lịch tập | N7 Fitness" %>

<asp:Content ID="ScheduleContent" ContentPlaceHolderID="MemberContent" runat="server">
    <section class="panel detail-panel" aria-labelledby="training-heading">
        <div class="section-heading">
            <span class="stat-icon"><i class="bi bi-calendar3" aria-hidden="true"></i></span>
            <h1 id="training-heading">Lịch tập theo gói</h1>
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
</asp:Content>
