<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Ca làm &amp; thu nhập" CodeBehind="CaLam.aspx.cs" Inherits="n7_phonggym.CaLam" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
<article>
<div class="section-head"><h2>Chấm công tháng <%= Start.ToString("MM/yyyy") %></h2>
<% if(Manager){ %><a href="CaLam.aspx?mode=new">+ Phân ca</a><% } %></div>
<% if(Manager && Filter("mode")=="new"){ %>
<div class="fields">
    <label>Nhân viên<select name="employee" required><option value="">Chọn nhân viên</option>
    <% foreach(DataRow r in Staff.Rows){ if((bool)r["DangLam"]){ %><option value="<%= r[0] %>" <%= Value("employee")==r[0].ToString()?"selected":"" %>><%: r[1] %> · NV<%= r[0] %></option><% }} %>
    </select></label><div></div>
    <label>Bắt đầu<input type="datetime-local" name="begin" value="<%: Value("begin") %>" required></label>
    <label>Kết thúc<input type="datetime-local" name="end" value="<%: Value("end") %>" required></label>
    <label>Lương ca (đ)<input type="number" min="0" name="wage" value="<%: Value("wage",0) %>" required></label>
    <label>Thưởng ca (đ)<input type="number" min="0" name="bonus" value="<%: Value("bonus",0) %>" required></label>
</div>
<div class="adm-actions"><button class="primary" name="action" value="new">Lưu ca làm</button><a href="CaLam.aspx">Quay lại</a></div>
<% } else { %>
<div class="adm-tools" data-filters><label>Tháng<input name="month" type="month" value="<%= Start.ToString("yyyy-MM") %>"></label>
<% if(All){ %><label>Nhân viên<select name="nv" data-value="<%= Employee %>"><option value="0">Tất cả</option>
<% foreach(DataRow r in Staff.Rows){ %><option value="<%= r[0] %>"><%: r[1] %> · NV<%= r[0] %></option><% } %></select></label><% } %>
<button type="button" class="secondary" data-apply>Lọc</button></div>
<div class="scroll"><table data-page><thead><tr><th>Nhân viên</th><th>Ca làm</th><th>Vào</th><th>Ra</th><th>Tiền ca</th><th>Thao tác</th></tr></thead>
<tbody><% foreach(DataRow r in Shifts.Rows){ string key=":"+r[0]+":"+VersionOf(r); %>
<tr><td><%: r["HoTen"] %> · NV<%= r["ID_MNV"] %></td><td><%= Clock(r["BatDau"]) %> – <%= Clock(r["KetThuc"]) %></td>
<td><%= Clock(r["GioVao"]) %></td><td><%= Clock(r["GioRa"]) %></td><td><%: AdminStats.Money((decimal)r["TienCa"]) %></td>
<td><% if((bool)r["Huy"]){ %>Đã hủy<% }else if(!r.IsNull("GioRa")){ %>Đã chốt<% }else if(Manager || StaffId==(int)r["ID_MNV"]){ %>
<% if(r.IsNull("GioVao")){ %><button name="action" class="plain" value="in<%: key %>">Vào ca</button>
<% if(Manager){ %> · <button name="action" class="plain text-danger" value="cancel<%: key %>" onclick="return confirm('Hủy ca này?')">Hủy ca</button><% } %>
<% }else{ %><button name="action" class="plain" value="out<%: key %>">Ra ca</button><% }} %></td></tr>
<% } %></tbody></table></div>
<% } %></article>
<article class="mt-4"><h3>Thu nhập tạm tính</h3>
<small>Cộng lương và thưởng ca đã chốt, giá dạy và hoa hồng buổi hoàn thành. Hệ số 0,15 tương ứng 15% giá dạy. Chưa cộng phụ cấp VIP và hệ số kinh nghiệm.</small>
<div class="scroll"><table data-page><thead><tr><th>Nhân viên</th><th>Ca</th><th>Lương</th><th>Thưởng</th><th>Buổi dạy</th><th>Tiền dạy</th><th>Hoa hồng</th><th>Tổng</th></tr></thead>
<tbody><% foreach(DataRow r in Pay.Rows){ %><tr><td><%: r[1] %> · NV<%= r[0] %></td><td><%= r[2] %></td><td><%: AdminStats.Money((decimal)r[3]) %></td><td><%: AdminStats.Money((decimal)r[4]) %></td>
<td><%= r[5] %></td><td><%: AdminStats.Money((decimal)r[6]) %></td><td><%: AdminStats.Money((decimal)r[7]) %></td>
<td><b><%: AdminStats.Money((decimal)r[3]+(decimal)r[4]+(decimal)r[6]+(decimal)r[7]) %></b></td></tr><% } %></tbody></table></div></article>
</asp:Content>
