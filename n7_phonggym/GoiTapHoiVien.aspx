<%@ Page Language="C#" MasterPageFile="~/Member.Master" CodeBehind="GoiTapHoiVien.aspx.cs" Inherits="n7_phonggym.GoiTapHoiVien" Title="Gói tập | N7 Fitness" %>

<asp:Content ID="PackagesContent" ContentPlaceHolderID="MemberContent" runat="server">
    <section class="panel detail-panel" aria-labelledby="package-heading">
        <div class="section-heading">
            <span class="stat-icon"><i class="bi bi-grid" aria-hidden="true"></i></span>
            <h1 id="package-heading">Gói tập của tôi</h1>
        </div>
        <% if (Packages.Count == 0) { %>
            <p class="empty-state">Bạn chưa có gói tập nào.</p>
        <% } else { %>
            <ul class="data-list">
                <% foreach (var package in Packages) { %>
                    <li class="package">
                        <div class="row-heading">
                            <div><h2><%: package.Name %></h2><p><%: package.Detail %></p></div>
                            <span class='status <%: package.IsActive ? "status-active" : "" %>'><%: package.Status %></span>
                        </div>
                        <dl class="package-details">
                            <div><dt>Thời hạn</dt><dd><%: package.Starts.ToString("dd/MM/yyyy") %> – <%: package.Ends.ToString("dd/MM/yyyy") %></dd></div>
                            <div><dt>Còn lại</dt><dd><%: package.Remaining %> lượt</dd></div>
                            <div><dt>Trong đó có PT</dt><dd><%: package.RemainingPT %></dd></div>
                        </dl>
                    </li>
                <% } %>
            </ul>
        <% } %>
    </section>
</asp:Content>
