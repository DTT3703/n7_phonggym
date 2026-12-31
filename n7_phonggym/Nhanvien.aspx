<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="NhanVien.aspx.cs" Inherits="n7_phonggym.NhanVien" %>
<%@ Register Src="~/AdminSidebar.ascx" TagPrefix="gym" TagName="AdminSidebar" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Quản Lý Nhân Viên & PT | N7</title>

    <link href="Content/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />

    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: var(--brand-page); }
        .top-header { background-color: #fff; padding: 15px 30px; border-bottom: 1px solid #e9ecef; }
        .main-content { padding: 30px; }
        footer.main-footer { text-align: center; padding: 15px; color: #6c757d; font-size: 0.875rem; margin-top: auto; }
        .table th, .table td { white-space: nowrap; }
        .pager-grid td { text-align: center; padding: 12px; }
        .pager-grid a, .pager-grid span { display: inline-block; padding: 4px 10px; margin: 0 2px; border-radius: 4px; text-decoration: none; }
        .pager-grid a { color: var(--brand); border: 1px solid var(--brand-line); }
        .pager-grid span { background: var(--brand-selected); color: var(--brand-ink); font-weight: 700; }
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
                <header class="top-header d-flex flex-wrap align-items-center gap-2">
                    <button type="button" class="gym-menu" aria-label="Mở trình đơn" aria-controls="side" aria-expanded="false"><svg aria-hidden="true"><use href="Content/gym.svg#menu"/></svg></button>
                    <h5 class="mb-0 fw-bold me-auto">Quản Lý Nhân Viên & Huấn Luyện Viên (PT)</h5>
                    <span class="text-muted small"><i class="bi bi-clock me-1"></i><%= DateTime.Now.ToString("dd/MM/yyyy HH:mm") %></span>
                </header>

                <main class="main-content flex-grow-1">

                    <!-- Thông báo kết quả / lỗi -->
                    <asp:Label ID="lblMessage" runat="server" Visible="false" EnableViewState="false"></asp:Label>

                    <!-- Thống kê nhanh -->
                    <div class="row g-3 mb-4">
                        <div class="col-md-3">
                            <div class="card shadow-sm"><div class="card-body py-3">
                                <div class="text-muted small">Đang làm việc</div>
                                <div class="fs-4 fw-bold"><asp:Label ID="lblTong" runat="server" Text="0"></asp:Label></div>
                            </div></div>
                        </div>
                        <div class="col-md-3">
                            <div class="card shadow-sm"><div class="card-body py-3">
                                <div class="text-muted small">Huấn luyện viên</div>
                                <div class="fs-4 fw-bold text-primary"><asp:Label ID="lblHLV" runat="server" Text="0"></asp:Label></div>
                            </div></div>
                        </div>
                        <div class="col-md-3">
                            <div class="card shadow-sm"><div class="card-body py-3">
                                <div class="text-muted small">PT chuyên gia</div>
                                <div class="fs-4 fw-bold text-warning"><asp:Label ID="lblPT" runat="server" Text="0"></asp:Label></div>
                            </div></div>
                        </div>
                        <div class="col-md-3">
                            <div class="card shadow-sm"><div class="card-body py-3">
                                <div class="text-muted small">Nhân viên khác</div>
                                <div class="fs-4 fw-bold text-secondary"><asp:Label ID="lblKhac" runat="server" Text="0"></asp:Label></div>
                            </div></div>
                        </div>
                    </div>

                    <!-- Tìm kiếm, lọc, nút thêm -->
                    <asp:Panel ID="pnlTimKiem" runat="server" DefaultButton="btnSearch">
                        <div class="row mb-4 align-items-center">
                            <div class="col-xl-10">
                                <div class="d-flex align-items-center flex-wrap gap-2">
                                    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control"
                                        style="flex:1 1 220px" MaxLength="92" placeholder="Mã NV, tên, chuyên môn, trình độ"></asp:TextBox>
                                    <asp:DropDownList ID="ddlLocVaiTro" runat="server" CssClass="form-select"
                                        style="max-width: 200px;" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlLocVaiTro_SelectedIndexChanged">
                                        <asp:ListItem Value="" Text="Tất cả vai trò"></asp:ListItem>
                                        <asp:ListItem Value="NV" Text="Nhân viên"></asp:ListItem>
                                        <asp:ListItem Value="HLV" Text="Huấn luyện viên"></asp:ListItem>
                                        <asp:ListItem Value="PT" Text="PT chuyên gia"></asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:DropDownList ID="ddlCongViec" runat="server" CssClass="form-select w-auto" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlLocVaiTro_SelectedIndexChanged" aria-label="Tình trạng làm việc">
                                        <asp:ListItem Value="ON" Text="Đang làm việc" />
                                        <asp:ListItem Value="OFF" Text="Đã nghỉ việc" />
                                        <asp:ListItem Value="ALL" Text="Mọi nhân viên" />
                                    </asp:DropDownList>
                                    <asp:DropDownList ID="ddlTaiKhoan" runat="server" CssClass="form-select w-auto" AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlLocVaiTro_SelectedIndexChanged" aria-label="Tình trạng tài khoản">
                                        <asp:ListItem Value="" Text="Mọi tài khoản" />
                                        <asp:ListItem Value="1" Text="Đang hoạt động" />
                                        <asp:ListItem Value="0" Text="Đã khóa" />
                                        <asp:ListItem Value="NONE" Text="Chưa cấp" />
                                    </asp:DropDownList>
                                    <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn btn-outline-secondary"
                                        CausesValidation="false" OnClick="btnSearch_Click" />
                                    <asp:Button ID="btnReset" runat="server" Text="Xóa lọc" CssClass="btn btn-outline-secondary"
                                        CausesValidation="false" OnClick="btnReset_Click" />
                                </div>
                            </div>
                            <div class="col-xl-2 text-end">
                                <asp:LinkButton ID="btnMoThem" runat="server" CssClass="btn btn-primary"
                                    CausesValidation="false" OnClick="btnMoThem_Click">
                                    <i class="bi bi-person-plus-fill me-1"></i> Thêm Nhân Viên Mới
                                </asp:LinkButton>
                            </div>
                        </div>
                    </asp:Panel>

                    <!-- Bảng danh sách Nhân viên -->
                    <div class="card shadow-sm">
                        <div class="card-header bg-white py-3">
                            <h6 class="card-title mb-0 fw-bold"><i class="bi bi-person-badge-fill me-2"></i>Danh Sách Nhân Viên & Huấn Luyện Viên</h6>
                        </div>
                        <div class="card-body p-0">
                            <div class="table-responsive">
                                <asp:GridView ID="gvNhanVien" runat="server" AutoGenerateColumns="False"
                                    CssClass="table table-hover align-middle mb-0" GridLines="None"
                                    DataKeyNames="ID_MNV,PhienBan,DangLam" AllowPaging="True" PageSize="10"
                                    OnPageIndexChanging="gvNhanVien_PageIndexChanging"
                                    OnRowCommand="gvNhanVien_RowCommand">
                                    <PagerStyle CssClass="pager-grid" />
                                    <EmptyDataTemplate>
                                        <div class="text-center text-muted py-4">Không có nhân viên nào phù hợp.</div>
                                    </EmptyDataTemplate>
                                    <Columns>
                                        <asp:BoundField DataField="ID_MNV" HeaderText="Mã NV" />
                                        <asp:TemplateField HeaderText="Họ tên / Tài khoản">
                                            <ItemTemplate>
                                                <strong><%#: Eval("HoTen") %></strong>
                                                <%# (bool)Eval("DangLam") ? "" : " · Đã nghỉ" %>
                                                <div><span class='badge rounded-pill <%# Eval("TrangThaiTK")==DBNull.Value ? "bg-light text-secondary" : (int)Eval("TrangThaiTK")==1 ? "bg-success-subtle text-success-emphasis" : "bg-danger-subtle text-danger-emphasis" %>'>
                                                    <%# Eval("TrangThaiTK")==DBNull.Value ? "Chưa cấp" : (int)Eval("TrangThaiTK")==1 ? "Đang hoạt động" : "Đã khóa" %>
                                                </span></div>
                                                <div class="mt-1 small d-flex gap-2">
                                                    <a href='CaLam.aspx?nv=<%# Eval("ID_MNV") %>'>Ca làm</a>
                                                    <asp:HyperLink runat="server" Visible='<%# (int)Eval("CoLichDay")==1 %>'
                                                        NavigateUrl='<%# Eval("ID_MNV","LichTap.aspx?pt={0}") %>' Text="Lịch dạy" />
                                                </div>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:BoundField DataField="NgaySinh" HeaderText="Ngày Sinh" DataFormatString="{0:dd/MM/yyyy}" />
                                        <asp:BoundField DataField="GioiTinh" HeaderText="Giới Tính" />
                                        <asp:BoundField DataField="TrinhDo" HeaderText="Trình Độ" />
                                        <asp:BoundField DataField="ChuyenMon" HeaderText="Chuyên Môn" />
                                        <asp:TemplateField HeaderText="Vai Trò">
                                            <ItemTemplate>
                                                <span class='badge <%# BadgeClass(Eval("VaiTro")) %>'><%# Eval("VaiTro") %></span>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                        <asp:BoundField DataField="GiaBieuDay" HeaderText="Giá Biểu Dạy" DataFormatString="{0:N0} VNĐ" NullDisplayText="-" />
                                        <asp:BoundField DataField="HeSoHoaHong" HeaderText="Hệ Số HH" DataFormatString="{0:0.##}" NullDisplayText="-" />
                                        <asp:BoundField DataField="PhuCapVIP" HeaderText="Phụ Cấp VIP" DataFormatString="{0:N0} VNĐ" NullDisplayText="-" />
                                        <asp:BoundField DataField="HeSoKinhNghiem" HeaderText="Hệ Số KN" DataFormatString="{0:0.##}" NullDisplayText="-" />
                                        <asp:TemplateField HeaderText="Thao tác">
                                            <ItemTemplate>
                                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-primary me-1"
                                                    Visible='<%# Eval("DangLam") %>' CommandName="Sua" CommandArgument='<%# Eval("ID_MNV") %>' CausesValidation="false">
                                                    <i class="bi bi-pencil-square"></i> Sửa
                                                </asp:LinkButton>
                                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger"
                                                    CommandName="TrangThai" CommandArgument='<%# Eval("ID_MNV") %>' CausesValidation="false"
                                                    OnClientClick="return confirm('Đổi trạng thái làm việc? Khi nghỉ việc, tài khoản nhân viên sẽ bị khóa và lịch sử vẫn được giữ.');">
                                                    <%# (bool)Eval("DangLam") ? "Nghỉ việc" : "Làm lại" %>
                                                </asp:LinkButton>
                                                <asp:HyperLink runat="server" Visible='<%# IsAdminAccount %>' CssClass="btn btn-sm btn-outline-secondary"
                                                    NavigateUrl='<%# Eval("ID_MNV","TaiKhoanNV.aspx?id={0}") %>' Text="Tài khoản" />
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                    <HeaderStyle CssClass="table-light" />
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

        <!-- Modal Thêm / Sửa Nhân Viên -->
        <div class="modal fade" id="addNhanVienModal" tabindex="-1" aria-labelledby="addNhanVienModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="addNhanVienModalLabel">
                            <asp:Label ID="lblModalTitle" runat="server" Text="Thêm Nhân Viên / Huấn Luyện Viên Mới"></asp:Label>
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <asp:Label ID="lblModalError" runat="server" Visible="false" CssClass="alert alert-danger d-block"></asp:Label>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Họ và Tên</label>
                                <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control" placeholder="Nguyễn Văn A" MaxLength="100"></asp:TextBox>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Ngày Sinh</label>
                                <asp:TextBox ID="txtNgaySinh" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Giới Tính</label>
                                <asp:DropDownList ID="ddlGioiTinh" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="Nam" Value="Nam"></asp:ListItem>
                                    <asp:ListItem Text="Nữ" Value="Nữ"></asp:ListItem>
                                    <asp:ListItem Text="Khác" Value="Khác"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Trình Độ</label>
                                <asp:TextBox ID="txtTrinhDo" runat="server" CssClass="form-control" placeholder="Cử nhân ĐH Thể Dục Thể Thao" MaxLength="100"></asp:TextBox>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Chuyên Môn / Lĩnh Vực</label>
                                <asp:TextBox ID="txtChuyenMon" runat="server" CssClass="form-control" placeholder="Tăng cơ giảm mỡ, Gym, Yoga, Lễ tân..." MaxLength="100"></asp:TextBox>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Vai Trò</label>
                                <asp:DropDownList ID="ddlVaiTro" runat="server" CssClass="form-select">
                                    <asp:ListItem Text="Nhân viên (lễ tân, vệ sinh, ...)" Value="NV"></asp:ListItem>
                                    <asp:ListItem Text="Huấn luyện viên" Value="HLV"></asp:ListItem>
                                    <asp:ListItem Text="PT chuyên gia" Value="PT"></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <div id="boxHLV" class="col-12">
                                <hr />
                                <h6 class="fw-bold text-primary mb-3"><i class="bi bi-award me-1"></i>Thông tin Huấn Luyện Viên</h6>
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Giá Biểu Dạy (đ/buổi)</label>
                                        <asp:TextBox ID="txtGiaBieuDay" runat="server" TextMode="Number" CssClass="form-control" placeholder="300000" step="0.01" min="0"></asp:TextBox>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Hệ Số Hoa Hồng (0,15 = 15%)</label>
                                        <asp:TextBox ID="txtHeSoHoaHong" runat="server" TextMode="Number" CssClass="form-control" placeholder="0.15" title="0.15 tương ứng 15% giá dạy" step="0.01" min="0"></asp:TextBox>
                                    </div>
                                </div>
                            </div>

                            <div id="boxPT" class="col-12">
                                <h6 class="fw-bold text-warning mb-3"><i class="bi bi-star me-1"></i>Thông tin PT Chuyên Gia</h6>
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Phụ Cấp VIP (đ)</label>
                                        <asp:TextBox ID="txtPhuCapVIP" runat="server" TextMode="Number" CssClass="form-control" placeholder="2000000" step="0.01" min="0"></asp:TextBox>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Hệ Số Kinh Nghiệm</label>
                                        <asp:TextBox ID="txtHeSoKinhNghiem" runat="server" TextMode="Number" CssClass="form-control" placeholder="1.5" step="0.01" min="0"></asp:TextBox>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                        <asp:Button ID="btnSaveNhanVien" runat="server" Text="Lưu Nhân Viên" CssClass="btn btn-primary" OnClick="btnSaveNhanVien_Click" />
                    </div>
                </div>
            </div>
        </div>
    </form>

    <script src="Scripts/bootstrap.bundle.min.js"></script>
    <script>
        // Tìm theo hậu tố ID để không phụ thuộc cách ASP.NET sinh ClientID
        function getEl(suffix) {
            return document.querySelector('[id$="' + suffix + '"]');
        }

        // Ẩn/hiện các ô nhập theo vai trò đang chọn
        function applyRole() {
            var ddl = getEl('ddlVaiTro');
            var boxHLV = document.getElementById('boxHLV');
            var boxPT = document.getElementById('boxPT');
            if (!ddl || !boxHLV || !boxPT) return;
            var role = ddl.value;
            boxHLV.style.display = (role === 'HLV' || role === 'PT') ? '' : 'none';
            boxPT.style.display = (role === 'PT') ? '' : 'none';
        }

        // Được server gọi sau khi bấm Thêm / Sửa (hoặc khi lưu bị lỗi)
        function showNhanVienModal() {
            try { applyRole(); } catch (e) { console.error(e); }
            var el = document.getElementById('addNhanVienModal');
            if (!el || typeof bootstrap === 'undefined') {
                console.error('Không mở được modal: thiếu phần tử modal hoặc Bootstrap JS chưa tải.');
                return;
            }
            bootstrap.Modal.getOrCreateInstance(el).show();
        }

        window.addEventListener('load', function () {
            var ddl = getEl('ddlVaiTro');
            if (ddl) ddl.addEventListener('change', applyRole);
            applyRole();
        });
    </script>
</body>
</html>
