<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Tài khoản nhân viên" CodeBehind="TaiKhoanNV.aspx.cs" Inherits="n7_phonggym.TaiKhoanNV" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
<article>
<div class="section-head"><h2><%: Staff["HoTen"] %> · NV<%= Key %></h2><a href="Nhanvien.aspx">Về nhân viên</a></div>
<% if(Accounts.Rows.Count>1){ foreach(DataRow r in Accounts.Rows){ %><a class="secondary" href="TaiKhoanNV.aspx?id=<%= Key %>&amp;tk=<%= r[0] %>"><%: r[1] %></a><% }} %>
<% if(Account!=null){ %>

    <div class="adm-list"><b><%: Account["TenDangNhap"] %> · <%: (bool)Account["TrangThai"]?"Đang hoạt động":"Đã khóa" %></b>
    <% if((bool)Account["TrangThai"]){ %><button name="action" value="lock" formnovalidate class="secondary text-danger">Khóa tài khoản</button>
    <% } else if((bool)Staff["DangLam"]){ %><button name="action" value="unlock" formnovalidate class="secondary">Mở khóa tài khoản</button><% } %></div>
<% } %>
<% if((bool)Staff["DangLam"]){ %>
    <div class="fields">
    <% if(Account==null){ %><label>Tên đăng nhập<input name="login" value="<%: Value("login") %>" minlength="3" maxlength="50" autocomplete="off" required></label><% } %>
    <label>Quyền truy cập<select name="role" required>
    <% foreach(var pair in Roles){ if(pair.Key=="PT" && Staff.IsNull("HLV"))continue; %>
        <option value="<%= pair.Key %>" <%= Value("role",Account==null?null:Account["PhanHe"])==pair.Key?"selected":"" %>><%: pair.Value %></option>
    <% } %></select></label>
    <label>Mật khẩu mới<input name="password" type="password" autocomplete="new-password" minlength="12" maxlength="128" <%= Account==null?"required":"" %>>
    <small>12–128 ký tự. <%: Account==null?"":"Để trống nếu không đổi mật khẩu." %></small></label>
    </div>
    <div class="adm-actions"><button class="primary" name="action" value="save"><%: Account==null?"Cấp tài khoản":"Lưu tài khoản" %></button></div>
    <small>Quản lý được sửa nhân sự, xếp lịch, xem báo cáo và thu nhập. PT chỉ quản lý lịch của mình. Lễ tân quản lý hội viên, gói và xếp lịch. Kỹ thuật quản lý thiết bị. Kế toán xem báo cáo và thu nhập.</small>
<% } else { %><p>Nhân viên đã nghỉ việc.</p><% } %>
</article>
</asp:Content>
