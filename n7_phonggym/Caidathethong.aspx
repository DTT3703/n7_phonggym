<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Cài đặt hệ thống" CodeBehind="Caidathethong.aspx.cs" Inherits="n7_phonggym.CaiDatHeThong" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <div class="section-head">
        <div><h2>Cấu hình phòng gym</h2><small>Thông tin dùng chung cho quản trị viên và nhân viên.</small></div>
        <div class="actions"><a href="Caidathethong.aspx" class="secondary">Hủy thay đổi</a>
            <asp:Button runat="server" ID="Save" OnClientClick="return confirm('Lưu thay đổi cài đặt?')" OnClick="SaveSettings" CssClass="primary" Text="Lưu cài đặt" />
        </div>
    </div>
    <div class="settings">
        <div class="stack">
            <article>
                <h3><svg><use href="Content/gym.svg#gym"/></svg>Thông tin phòng gym</h3>
                <div class="upload" data-key="Logo">
                    <div class="preview logo-preview"><img alt="Logo" <%= Gym.IsNull("Logo") ? "hidden" : "src=\"" + ImageUrl("Logo") + "\"" %> /></div>
                    <div>
                        <label class="secondary"><svg><use href="Content/gym.svg#upload"/></svg>Chọn logo<input type="file" name="Logo" class="visually-hidden" accept="image/png,image/jpeg" /></label>
                        <button type="button" class="plain remove">Xóa</button><input type="hidden" name="removeLogo" />
                        <small>PNG, JPG hoặc JPEG, tối đa 2 MB.</small>
                    </div>
                </div>
                <div class="fields">
                    <label class="wide">Tên phòng gym<input name="TenGym" maxlength="100" required value="<%: Value("TenGym") %>" /></label>
                    <label>Điện thoại<input type="tel" name="DienThoai" maxlength="25" placeholder="Số liên hệ" value="<%: Value("DienThoai") %>" /></label>
                    <label>Email<input type="email" name="Email" maxlength="150" placeholder="Email liên hệ" value="<%: Value("Email") %>" /></label>
                    <label class="wide">Mô tả<textarea name="MoTa" maxlength="500" rows="3"><%: Value("MoTa") %></textarea></label>
                    <label class="wide">Địa chỉ<input name="DiaChi" maxlength="255" placeholder="Nhập địa chỉ phòng gym" value="<%: Value("DiaChi") %>" /></label>
                </div>
            </article>
            <article>
                <h3><svg><use href="Content/gym.svg#clock"/></svg>Giờ hoạt động và nhắc hạn</h3>
                <div class="fields">
                    <label>Mở cửa<input type="time" name="GioMo" required value="<%: Value("GioMo") %>" /></label>
                    <label>Đóng cửa<input type="time" name="GioDong" required value="<%: Value("GioDong") %>" /></label>
                </div>
                <small>Đặt hai giờ giống nhau nếu mở cửa 24 giờ.</small>
                <label class="reminder">Cảnh báo gói sắp hết hạn trước <input type="number" required name="SoNgayNhac" min="1" max="60" value="<%: Value("SoNgayNhac") %>" /> ngày</label>
                <small>Áp dụng cho Tổng quan, Báo cáo và Thông báo hội viên, từ 1 đến 60 ngày.</small>
            </article>
        </div>
        <div class="stack">
            <article>
                <h3><svg><use href="Content/gym.svg#wallet"/></svg>Phương thức thanh toán</h3>
                <div class="line method"><strong><svg><use href="Content/gym.svg#wallet"/></svg>Tiền mặt</strong><span class="pill state0">Tại quầy</span></div>
                <div class="line method"><strong><svg><use href="Content/gym.svg#qr"/></svg>Chuyển khoản QR</strong><span class="pill" id="qrStatus"></span></div>
                <div class="upload qr" data-key="AnhQR">
                    <div class="preview"><svg><use href="Content/gym.svg#qr"/></svg><img alt="QR ngân hàng" <%= Gym.IsNull("AnhQR") ? "hidden" : "src=\"" + ImageUrl("AnhQR") + "\"" %> /></div>
                    <div>
                        <label class="secondary"><svg><use href="Content/gym.svg#upload"/></svg>Tải ảnh QR lên<input type="file" name="AnhQR" class="visually-hidden" accept="image/png,image/jpeg" /></label>
                        <button type="button" class="plain remove">Xóa</button><input type="hidden" name="removeAnhQR" />
                        <small>Ảnh QR ngân hàng của phòng gym.<br />PNG, JPG hoặc JPEG, tối đa 2 MB.</small>
                    </div>
                </div>
                <small>Quét thử để kiểm tra người nhận trước khi lưu. Nhân viên xác nhận thủ công khi tiền đã vào tài khoản.</small>
                <div class="fields">
                    <label>Ngân hàng<input name="NganHang" maxlength="100" placeholder="Tên ngân hàng" value="<%: Value("NganHang") %>" /></label>
                    <label>Số tài khoản<input name="SoTaiKhoan" maxlength="30" pattern="[0-9a-zA-Z]+" placeholder="Nhập số tài khoản" value="<%: Value("SoTaiKhoan") %>" /></label>
                    <label class="wide">Chủ tài khoản<input name="ChuTaiKhoan" maxlength="100" placeholder="Tên người nhận" value="<%: Value("ChuTaiKhoan") %>" /></label>
                </div>
            </article>
            <article>
                <div class="line"><h3><svg><use href="Content/gym.svg#calendar"/></svg>Ngày nghỉ</h3><button type="button" class="plain" id="addDay">+ Thêm ngày</button></div>
                <small>Ngày nghỉ được hiển thị thay cho giờ mở cửa trên Tổng quan.</small>
                <div id="holidays">
                    <% foreach (var day in Holidays) { %>
                    <div class="holiday"><input type="date" name="holidayDate" required aria-label="Ngày nghỉ" value="<%: day.Date %>" /><input required maxlength="100" name="holidayReason" placeholder="Lý do nghỉ" aria-label="Lý do nghỉ" value="<%: day.Reason %>" /><button type="button" class="plain remove">Xóa</button></div>
                    <% } %>
                </div>
                <template id="dayTemplate">
                    <div class="holiday"><input type="date" name="holidayDate" required aria-label="Ngày nghỉ" /><input required maxlength="100" name="holidayReason" placeholder="Lý do nghỉ" aria-label="Lý do nghỉ" /><button type="button" class="plain remove">Xóa</button></div>
                </template>
            </article>
        </div>
    </div>
</asp:Content>
