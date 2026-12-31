<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="QuanLyHoiVien.aspx.cs" Inherits="n7_phonggym.QuanLyHoiVien" %>
<%@ Register Src="~/AdminSidebar.ascx" TagPrefix="gym" TagName="AdminSidebar" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Quản Lý Hội Viên | N7</title>

    <!-- Bootstrap 5 CSS -->
    <link href="Content/bootstrap.min.css" rel="stylesheet" />
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />

    <style>

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: var(--brand-page);
        }






        .top-header {
            background-color: #fff;
            padding: 15px 30px;
            border-bottom: 1px solid #e9ecef;
        }

        .main-content {
            padding: 30px;
        }

        footer.main-footer {
            text-align: center;
            padding: 15px;
            color: #6c757d;
            font-size: 0.875rem;
            margin-top: auto;
        }
    </style>
    <link rel="stylesheet" href="Content/gym-theme.css" />
    <link rel="stylesheet" href="Content/gym-navigation.css" />
    <link rel="icon" type="image/png" href="Content/gym-logo.png" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <gym:AdminSidebar ID="AdminSidebar" runat="server" />

            <!-- Main Content Container -->
            <div class="workspace d-flex flex-column min-vh-100">
                <!-- Top Header -->
                <header class="top-header d-flex flex-wrap align-items-center gap-2">
                    <button type="button" class="gym-menu" aria-label="Mở trình đơn" aria-controls="side" aria-expanded="false"><svg aria-hidden="true"><use href="Content/gym.svg#menu"/></svg></button>
                    <h5 class="mb-0 fw-bold me-auto">Quản Lý Hội Viên</h5>
                    <span class="text-muted small"><i class="bi bi-clock me-1"></i><%= DateTime.Now.ToString("dd/MM/yyyy HH:mm") %></span>
                </header>

                <!-- Page Body Content -->
                <main class="main-content flex-grow-1">
                    <div class="row mb-4 align-items-center">
                        <div class="col-md-6">
                            <div class="input-group">
                                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" Placeholder="Tìm kiếm theo tên hoặc mã hội viên..."></asp:TextBox>
                                <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn btn-outline-secondary" OnClick="btnSearch_Click" />
                            </div>
                        </div>
                        <div class="col-md-6 text-end">
                            <button type="button" id="btnThemMoi" class="btn btn-primary" onclick="moFormThem(); return false;">
                                <i class="bi bi-person-plus-fill me-1"></i> Thêm hội viên mới
                            </button>
                        </div>
                    </div>

                    <!-- Bảng danh sách hội viên -->
                    <div class="card shadow-sm">
                        <div class="card-header bg-white py-3">
                            <h6 class="card-title mb-0 fw-bold"><i class="bi bi-people-fill me-2"></i>Danh Sách Hội Viên</h6>
                        </div>
                        <div class="card-body p-0">
                            <div class="table-responsive">
                                <asp:GridView ID="gvHoiVien" runat="server" AutoGenerateColumns="False"
                                    CssClass="table table-hover align-middle mb-0" GridLines="None"
                                    DataKeyNames="ID_MHV,PhienBan" OnRowCommand="gvHoiVien_RowCommand">
                                    <Columns>
                                        <asp:BoundField DataField="ID_MHV" HeaderText="Mã HV" />
                                        <asp:BoundField DataField="HoTen" HeaderText="Họ và Tên" />
                                        <asp:BoundField DataField="NgaySinh" HeaderText="Ngày Sinh" DataFormatString="{0:dd/MM/yyyy}" />
                                        <asp:BoundField DataField="GioiTinh" HeaderText="Giới Tính" />
                                        <asp:BoundField DataField="DiaChi" HeaderText="Địa Chỉ" />
                                        <asp:TemplateField HeaderText="Thao tác">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="lnkSua" runat="server" CommandName="SuaHV"
                                                    CommandArgument='<%# Eval("ID_MHV") %>'
                                                    CssClass="btn btn-sm btn-outline-primary me-1">
                                                    <i class="bi bi-pencil-square"></i> Sửa
                                                </asp:LinkButton>
                                                <asp:LinkButton ID="lnkXoa" runat="server" CommandName="XoaHV"
                                                    CommandArgument='<%# Eval("ID_MHV") %>'
                                                    CssClass="btn btn-sm btn-outline-danger"
                                                    OnClientClick="return confirm('Bạn có chắc muốn xóa hội viên này?');">
                                                    <i class="bi bi-trash"></i> Xóa
                                                </asp:LinkButton>
                                                <asp:HyperLink ID="lnkTaiKhoan" runat="server"
                                                    Visible='<%# IsAdminAccount %>'
                                                    NavigateUrl='<%# Eval("ID_MHV", "~/TaiKhoanHoiVien.aspx?id={0}") %>'
                                                    CssClass="btn btn-sm btn-outline-primary ms-1">Tài khoản</asp:HyperLink>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                    <HeaderStyle CssClass="table-light" />
                                    <EmptyDataTemplate>
                                        <div class="text-center text-muted py-4">Không có hội viên nào.</div>
                                    </EmptyDataTemplate>
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </main>

                <footer class="main-footer">
                    &copy; 2026 - Giao diện quản trị Admin WebForms.
                </footer>
            </div>
        </div>

        <!-- Modal Thêm / Sửa Hội Viên -->
        <div class="modal fade" id="addHoiVienModal" tabindex="-1" aria-labelledby="addHoiVienModalLabel" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="addHoiVienModalLabel">
                            <asp:Literal ID="litTitle" runat="server" Text="Thêm Hội Viên Mới"></asp:Literal>
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfID" runat="server" ClientIDMode="Static" />
                        <div class="mb-3">
                            <label class="form-label">Họ và Tên</label>
                            <asp:TextBox ID="txtHoTen" runat="server" ClientIDMode="Static" CssClass="form-control" Placeholder="Nhập họ và tên"></asp:TextBox>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Ngày Sinh</label>
                            <asp:TextBox ID="txtNgaySinh" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-control"></asp:TextBox>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Giới Tính</label>
                            <asp:DropDownList ID="ddlGioiTinh" runat="server" ClientIDMode="Static" CssClass="form-select">
                                <asp:ListItem Text="Nam" Value="Nam"></asp:ListItem>
                                <asp:ListItem Text="Nữ" Value="Nữ"></asp:ListItem>
                                <asp:ListItem Text="Khác" Value="Khác"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Địa Chỉ</label>
                            <asp:TextBox ID="txtDiaChi" runat="server" ClientIDMode="Static" CssClass="form-control" Placeholder="Nhập địa chỉ"></asp:TextBox>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                        <asp:Button ID="btnSave" runat="server" Text="Lưu Hội Viên" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                    </div>
                </div>
            </div>
        </div>
    </form>

    <script src="Scripts/bootstrap.bundle.min.js"></script>
    <script>
        // Mở modal (dùng cho nút Thêm và cho nút Sửa từ code-behind)
        function showModal() {
            var el = document.getElementById('addHoiVienModal');
            if (el && window.bootstrap) {
                bootstrap.Modal.getOrCreateInstance(el).show();
            } else {
                alert('Không tải được Bootstrap. Hãy kiểm tra kết nối Internet.');
            }
        }

        function setVal(id, value) {
            var el = document.getElementById(id);
            if (el) el.value = value;
        }

        // Nút "Thêm hội viên mới"
        function moFormThem() {
            // Xóa dữ liệu cũ (nếu còn sót sau khi bấm Sửa)
            setVal('hfID', '');
            setVal('txtHoTen', '');
            setVal('txtNgaySinh', '');
            setVal('txtDiaChi', '');
            var gt = document.getElementById('ddlGioiTinh');
            if (gt) gt.selectedIndex = 0;

            var title = document.getElementById('addHoiVienModalLabel');
            if (title) title.innerText = 'Thêm Hội Viên Mới';

            showModal();
        }
    </script>
</body>
</html>
