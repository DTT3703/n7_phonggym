<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Nhật ký hoạt động" CodeBehind="NhatKy.aspx.cs" Inherits="n7_phonggym.NhatKy" %>
<%@ Import Namespace="System.Data" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <article>
        <h2>Hoạt động quản trị</h2>
        <div class="adm-tools" data-filters>
            <label>Tìm kiếm<input type="search" name="q" maxlength="100" value="<%: Keyword %>" /></label>
            <label>Hành động<select name="event" data-value="<%: ActionName %>"><option value="">Tất cả</option>
            <% foreach(DataRow r in ActionsList.Rows){ %><option><%: r[0] %></option><% } %></select></label>
            <label>Từ ngày<input name="from" type="date" value="<%: FromDay %>" /></label>
            <label>Đến ngày<input name="to" type="date" value="<%: ToDay %>" /></label>
            <button type="button" class="primary" data-apply>Lọc</button><a class="secondary" href="NhatKy.aspx">Đặt lại</a>
        </div>
        <div class="scroll"><table data-page><thead><tr><th>Mã</th><th>Thời gian</th><th>Tài khoản</th><th>Hành động</th><th>Kết quả</th><th>Chi tiết</th></tr></thead><tbody>
        <% foreach(DataRow r in EventsList.Rows){ %>
            <tr><td>#<%: r["ID"] %></td><td><%: ((DateTime)r["ThoiGian"]).ToString("dd/MM/yyyy HH:mm:ss") %></td>
            <td><%: r["TenDangNhap"] %><small><%: r["VaiTro"] %> · TK<%: r["ID_TK"] %></small></td>
            <td><%: r["HanhDong"] %></td><td><%: (bool)r["ThanhCong"]?"Thành công":"Thất bại" %></td>
            <td><details><summary>Xem</summary><small><%: r["NoiDung"] %></small></details></td></tr>
        <% } %>
        </tbody></table></div>
    </article>
</asp:Content>
