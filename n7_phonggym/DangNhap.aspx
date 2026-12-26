<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="n7_phonggym.DangNhap" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Đăng nhập · <%: Brand.Name %></title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    <link href="Content/gym-theme.css" rel="stylesheet" />
    <link rel="icon" type="image/png" href="Content/gym-logo.png" />

    <style>
        body {
            background: linear-gradient(135deg, var(--brand-page), var(--brand-selected));
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .login-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            overflow: hidden;
            width: 100%;
            max-width: 420px;
        }

        .login-header {
            background-color: var(--brand);
            color: #ffffff;
            padding: 30px 20px;
            text-align: center;
        }

        .login-header .gym-logo {
            --logo-size: 66px;
            margin-bottom: 10px;
        }

        .btn-custom {
            background-color: var(--brand);
            color: #ffffff;
            font-weight: 600;
            padding: 10px;
            border-radius: 8px;
            transition: all 0.3s;
        }

        .btn-custom:hover {
            background-color: var(--brand-hover);
            color: #ffffff;
        }

        .btn-custom:focus-visible {
            color: #fff;
            background-color: var(--brand-hover);
            outline: 2px solid var(--brand-ink);
            outline-offset: 2px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <input type="hidden" name="loginFormKey" value="<%: Session["LoginForm"] %>" />
        <div class="card login-card">
            <!-- Header Card -->
            <div class="login-header">
                <img class="gym-logo" src="<%: Brand.Logo %>" alt="" />
                <h4 class="fw-bold mb-1" style="overflow-wrap:anywhere"><%: Brand.Name %></h4>
                <p class="small mb-0 opacity-75">Đăng nhập bằng tài khoản phòng gym</p>
            </div>

            <!-- Body Card -->
            <div class="card-body p-4 bg-white">
                <% if (Request.IsLocal && Brand.InitialAdmin && Brand.ConnectionIssue == null) { %>
                    <div class="alert alert-info small mb-3" role="status">
                        <strong>Đăng nhập lần đầu</strong><br />
                        Dùng tài khoản <strong>admin</strong> và mã 32 ký tự trong kết quả cài SQL.
                        Nếu chưa lưu mã, hãy chạy <strong>Chay-N7.cmd</strong> ở thư mục gốc để đặt mật khẩu riêng.
                    </div>
                <% } %>
                <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="alert alert-danger py-2 small mb-3">
                    <asp:Literal ID="litMessage" runat="server"></asp:Literal>
                </asp:Panel>

                <!-- Tên đăng nhập -->
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label text-secondary fw-semibold small">Tên đăng nhập</asp:Label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="bi bi-person"></i></span>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="50" autocomplete="username" Placeholder="Nhập tên đăng nhập"></asp:TextBox>
                    </div>
                </div>

                <!-- Mật khẩu -->
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label text-secondary fw-semibold small">Mật khẩu</asp:Label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="bi bi-lock"></i></span>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="128" autocomplete="current-password" Placeholder="Nhập mật khẩu"></asp:TextBox>
                    </div>
                </div>

                <!-- Ghi nhớ & Quên mật khẩu -->
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div class="form-check">
                        <asp:CheckBox ID="chkRemember" runat="server" CssClass="form-check-input" />
                        <label class="form-check-label small text-secondary" for="chkRemember">Ghi nhớ tên đăng nhập</label>
                    </div>
                </div>

                <!-- Nút đăng nhập -->
                <asp:Button ID="btnLogin" runat="server" Text="ĐĂNG NHẬP" CssClass="btn btn-custom w-100 mb-3" OnClick="btnLogin_Click" />

                <!-- Footer thông tin thêm -->
                <div class="text-center mt-3">
                    <p class="small text-muted mb-0">Liên hệ lễ tân nếu bạn cần được cấp tài khoản.</p>
                </div>
            </div>
        </div>
    </form>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="Scripts/bootstrap.bundle.min.js"></script>
</body>
</html>
