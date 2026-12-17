<%@ Page Language="C#" MasterPageFile="~/Member.Master" CodeBehind="HoiVien.aspx.cs" Inherits="n7_phonggym.HoiVien" Title="Tổng quan hội viên | N7 Fitness" %>

<asp:Content ID="OverviewContent" ContentPlaceHolderID="MemberContent" runat="server">
    <section class="hero" aria-labelledby="welcome-heading">
        <div class="hero-content">
            <p class="hero-label"><span></span> Khu vực hội viên</p>
            <h1 id="welcome-heading">Chào, <%: MemberName %></h1>
            <a class="hero-action" href="LichTapHoiVien.aspx">Xem lịch tập <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
        </div>
    </section>

    <div class="summary" aria-label="Tổng quan gói tập và lịch tập">
        <a class="stat" href="GoiTapHoiVien.aspx">
            <span class="stat-icon"><i class="bi bi-ticket-perforated" aria-hidden="true"></i></span>
            <span><span class="stat-label">Gói đang hiệu lực</span><strong><%: ActivePackages %></strong></span>
        </a>
        <a class="stat" href="GoiTapHoiVien.aspx">
            <span class="stat-icon"><i class="bi bi-lightning-charge" aria-hidden="true"></i></span>
            <span><span class="stat-label">Lượt tập còn lại</span><strong><%: RemainingSessions %></strong></span>
        </a>
        <a class="stat" href="LichTapHoiVien.aspx">
            <span class="stat-icon"><i class="bi bi-calendar-event" aria-hidden="true"></i></span>
            <span><span class="stat-label">Buổi tập tiếp theo</span><strong><%: Upcoming.Count == 0 ? "Chưa có" : Upcoming[0].Day.ToString("dd/MM/yyyy") %></strong></span>
        </a>
    </div>
</asp:Content>
