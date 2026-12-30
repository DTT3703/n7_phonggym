<%@ Control Language="C#" CodeBehind="SidebarAccount.ascx.cs" Inherits="n7_phonggym.SidebarAccount" %>

<div class="gym-sidebar-account mt-auto border-top border-white border-opacity-10">
    <% if (Session["ID_TK"] != null) { %>
        <div class="dropup">
            <button type="button" class="btn btn-link text-white text-decoration-none w-100 fw-semibold dropdown-toggle"
                id="sidebarAccountToggle" data-bs-toggle="dropdown" aria-expanded="false"><%: Session["TenDangNhap"] %> · <%: Session["VaiTro"] %></button>
            <ul class="dropdown-menu w-100" aria-labelledby="sidebarAccountToggle">
                <li>
                    <asp:LinkButton ID="LogoutButton" runat="server" CssClass="dropdown-item" CausesValidation="false" OnClick="LogoutButton_Click">
                        <i class="bi bi-box-arrow-right me-2" aria-hidden="true"></i>Đăng xuất
                    </asp:LinkButton>
                </li>
            </ul>
        </div>
    <% } else { %>
        <a href='<%= ResolveUrl("~/DangNhap.aspx") %>' class="btn btn-light w-100 fw-semibold">
            <i class="bi bi-box-arrow-in-right me-2" aria-hidden="true"></i>Đăng nhập
        </a>
    <% } %>
</div>
