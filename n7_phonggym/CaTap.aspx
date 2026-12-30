<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Quản lý ca tập" CodeBehind="CaTap.aspx.cs" Inherits="n7_phonggym.CaTap" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
<div class="section-head"><h2>Ca tập theo gói</h2><a href="LichTap.aspx">Về lịch tập</a></div>
<article class="mb-4">
<% if(Filter("hv")!=""){ %>
    <h3>Đối soát lượt PT · HV<%: Filter("hv") %> · ca #<%: Filter("ca") %></h3>
    <div class="adm-tools"><label>Lượt PT còn lại theo hồ sơ<input type="number" min="0" required name="remaining"></label>
    <button class="primary" name="action" value="review">Xác nhận đối soát</button><a href="CaTap.aspx">Quay lại</a></div>
<% } else if(Plans.Rows.Count==0){ %><a href="GoiTap.aspx">Tạo gói tập trước khi mở ca →</a>
<% } else { %>
    <h3><%: Current==null?"Tạo ca tập":"Chỉnh sửa ca #"+Key %></h3>
    <small>Đóng đăng ký để ngừng nhận hội viên mới. Hội viên đã đăng ký vẫn được xếp lịch.</small>
    <div class="adm-tools">
    <label>Gói tập<select name="plan" required <%= Current==null?"":"disabled" %>><option value="">Chọn gói</option>
        <% foreach(DataRow r in Plans.Rows){ %><option value="<%= r[0] %>" <%= Value("plan",Current==null?null:Current["ID_MGT"])==r[0].ToString()?"selected":"" %>><%: r[1] %> · <%= r[2] %> lượt PT</option><% } %>
    </select></label>
    <label>Tên ca<input required maxlength="100" name="name" value="<%: Value("name",Current==null?null:Current["TenChiTietGoi"]) %>"></label>
    <label>Sức chứa<input type="number" required min="1" name="capacity" value="<%: Value("capacity",Current==null?1:Current["SoLuongHVToiDa"]) %>"></label>
    <% if(Current!=null){ %>
    <label><input type="checkbox" name="open" value="yes" <%= (bool)Current["MoDangKy"]?"checked":"" %>> Mở đăng ký</label><a href="CaTap.aspx">Hủy sửa</a><% } %>
    <button class="primary" name="action" value="save">Lưu ca tập</button></div>
<% } %>
</article>
<article><div class="section-head"><h3>Danh sách ca</h3><a href="WebForm1.aspx">Đăng ký gói cho hội viên →</a></div>
<div class="scroll"><table data-page><thead><tr><th>Mã</th><th>Gói tập</th><th>Tên ca</th><th>Sức chứa</th><th>Đăng ký</th><th></th></tr></thead>
<tbody><% foreach(DataRow r in Groups.Rows){ %><tr><td><%= r[0] %></td><td><%: r["TenGoiTap"] %></td><td><%: r["TenChiTietGoi"] %></td><td><%= r["SoLuongHVToiDa"] %></td>
<td><%: (bool)r["MoDangKy"]?"Mở":"Đóng" %></td><td><a href="CaTap.aspx?id=<%= r[0] %>">Sửa</a></td></tr><% } %></tbody></table></div></article>
<% if(Review.Rows.Count>0){ %><article class="mt-4"><h3>Đăng ký cũ cần đối soát</h3>
<% foreach(DataRow r in Review.Rows){ %><div class="adm-list"><span><%: r["HoTen"] %> · HV<%= r["ID_MHV"] %> · <%: r["TenChiTietGoi"] %> · tổng còn <%= r["SoLuotConLai"] %> · tối đa <%= r["SoLuotPT"] %> lượt PT</span>
<a href="CaTap.aspx?hv=<%= r["ID_MHV"] %>&amp;ca=<%= r["ID_CTG"] %>">Đối soát</a></div><% } %></article><% } %>
</asp:Content>
