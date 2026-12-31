<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="TaiKhoanHoiVien.aspx.cs" Inherits="n7_phonggym.TaiKhoanHoiVien" %>
<!DOCTYPE html>
<html lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Tài khoản hội viên | <%: Brand.Name %></title>
    <link rel="stylesheet" href="Content/bootstrap.min.css" />
    <link rel="stylesheet" href="Content/gym-theme.css" />
    <link rel="icon" type="image/png" href="Content/gym-logo.png" />
</head>
<body style="background-color: var(--brand-page)">
    <header class="bg-primary text-white py-3">
        <div class="container fw-bold"><img class="gym-logo me-2" src="<%: Brand.Logo %>" alt="" /><%: Brand.Name %> <span class="fw-normal ms-2">Quản trị</span></div>
    </header>
    <main class="container py-5" style="max-width: 40rem">
        <a class="link-primary d-inline-block mb-3" href="QuanLyHoiVien.aspx">&larr; Danh sách hội viên</a>
        <form id="form1" runat="server" class="card border-0 shadow-sm">
            <div class="card-body p-4 p-md-5">
                <h1 class="h3 fw-bold mb-3">Tài khoản hội viên</h1>
                <% if (MemberName != null) { %>
                    <p class="text-body-secondary mb-4"><%: MemberName %> · Mã HV<%: MemberId %></p>
                <% } %>
                <% if (ErrorMessage != null) { %>
                    <p class="alert alert-danger" role="alert"><%: ErrorMessage %></p>
                <% } %>
                <% if (ExistingUsername != null) { %>
                    <div class="alert alert-success mb-0" role="status">
                        Tài khoản đăng nhập <strong><%: ExistingUsername %></strong>
                    </div>
                <% } %>
                <asp:PlaceHolder ID="CreateForm" runat="server" Visible="false">
                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="Username" CssClass="form-label">Tên đăng nhập</asp:Label>
                        <asp:TextBox ID="Username" runat="server" CssClass="form-control" MaxLength="50" autocomplete="off" required="required" />
                    </div>
                    <div class="mb-4">
                        <asp:Label runat="server" AssociatedControlID="Password" CssClass="form-label">Mật khẩu ban đầu</asp:Label>
                        <asp:TextBox ID="Password" runat="server" CssClass="form-control" TextMode="Password" ValidateRequestMode="Disabled" MaxLength="128" minlength="12" autocomplete="new-password" required="required" aria-describedby="passwordHelp" />
                        <div id="passwordHelp" class="form-text">Dùng ít nhất 12 ký tự.</div>
                    </div>
                    <asp:Button ID="CreateAccount" runat="server" Text="Cấp tài khoản" CssClass="btn btn-primary" OnClick="CreateAccount_Click" />
                </asp:PlaceHolder>
            </div>
        </form>
    </main>
</body>
</html>
