<%@ Page Language="C#" MasterPageFile="~/Member.Master" CodeBehind="HoSoHoiVien.aspx.cs" Inherits="n7_phonggym.HoSoHoiVien" Title="Hồ sơ hội viên | N7 Fitness" %>

<asp:Content ID="ProfileContent" ContentPlaceHolderID="MemberContent" runat="server">
    <section class="panel detail-panel" aria-labelledby="profile-heading">
        <div class="section-heading">
            <span class="stat-icon"><i class="bi bi-person" aria-hidden="true"></i></span>
            <h1 id="profile-heading">Hồ sơ hội viên</h1>
        </div>
        <dl class="profile-details">
            <div><dt>Họ và tên</dt><dd><%: MemberName %></dd></div>
            <div><dt>Mã hội viên</dt><dd>HV<%: MemberId %></dd></div>
            <div><dt>Ngày sinh</dt><dd><%: BirthDate.ToString("dd/MM/yyyy") %></dd></div>
            <div><dt>Giới tính</dt><dd><%: Gender %></dd></div>
            <div class="profile-address"><dt>Địa chỉ</dt><dd><%: Address %></dd></div>
        </dl>
    </section>
</asp:Content>
