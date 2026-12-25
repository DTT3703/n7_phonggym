<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Hồ sơ cá nhân" CodeBehind="HoSoAdmin.aspx.cs" Inherits="n7_phonggym.HoSoAdmin" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <div class="settings">
        <article>
            <h3>Thông tin cá nhân</h3>
            <div class="upload" data-key="Avatar">
                <div class="preview"><img alt="Đại diện" <%= AdminProfile.IsNull("AnhDaiDien")?"hidden":"src=\""+AdminInput.Picture(AdminProfile["AnhDaiDien"])+"\"" %> /></div>
                <div><label class="secondary">Chọn ảnh<input type="file" class="visually-hidden" name="Avatar" accept="image/png,image/jpeg" /></label>
                    <button type="button" class="plain remove">Xóa</button><input type="hidden" name="removeAvatar" /><small>PNG, JPG hoặc JPEG, tối đa 2 MB.</small></div>
            </div>
            <div class="fields">
                <label>Tên đăng nhập<input readonly value="<%: Session["TenDangNhap"] %>" /></label>
                <label>Vai trò<input readonly value="Admin" /></label>
                <label class="wide">Họ tên *<input name="HoTen" maxlength="100" value="<%: AdminProfile["HoTen"] %>" /></label>
                <label class="wide">Email<input name="Email" type="email" maxlength="150" value="<%: AdminProfile["Email"] %>" /></label>
                <label class="wide">Điện thoại<input name="DienThoai" maxlength="25" value="<%: AdminProfile["DienThoai"] %>" /></label>
            </div>
            <div class="adm-actions"><button class="primary" name="action" value="profile">Lưu hồ sơ</button><a class="secondary" href="HoSoAdmin.aspx">Hủy</a></div>
        </article>
        <article id="password">
            <h3>Đổi mật khẩu</h3><small>Từ 8 đến 128 ký tự. Mật khẩu mới phải khác mật khẩu hiện tại.</small>
            <div class="fields">
            <% var keys=new[]{"current","newPassword","repeat"}; var labels=new[]{"Mật khẩu hiện tại","Mật khẩu mới","Xác nhận mật khẩu mới"};
               for(int i=0;i<3;i++){ %>
                <div class="wide"><label for="<%= keys[i] %>"><%: labels[i] %></label>
                <div class="adm-pass"><input id="<%= keys[i] %>" type="password" name="<%= keys[i] %>" autocomplete="<%= i==0?"current-password":"new-password" %>" maxlength="128" /><button type="button" class="plain" data-show>Hiện</button></div></div>
            <% } %>
            </div>
            <div class="adm-actions"><button class="primary" name="action" value="password" formnovalidate onclick="return confirm('Đổi mật khẩu tài khoản này?')">Đổi mật khẩu</button></div>
            <small>Hồ sơ Admin được lưu riêng. Thông tin nhân viên giữ nguyên.</small>
        </article>
    </div>
</asp:Content>
