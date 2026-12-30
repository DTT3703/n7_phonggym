<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Quản lý thiết bị" CodeBehind="ThietBi.aspx.cs" Inherits="n7_phonggym.ThietBi" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
<% if(Devices!=null){ %>
    <div class="section-head"><h2>Thiết bị phòng gym</h2><a href="ThietBi.aspx?mode=new" class="primary">+ Thêm thiết bị</a></div>
    <article>
        <div class="adm-facts"><% foreach(string state in States){ %>
            <div><%: state %><strong><%= Totals.AsEnumerable().Where(r=>(string)r[0]==state).Sum(r=>(int)r[1]) %></strong></div>
        <% } %></div>
        <div class="adm-tools" data-filters>
            <label>Tìm thiết bị<input type="search" name="q" maxlength="100" value="<%: Keyword %>" /></label>
            <label>Tình trạng<select name="state" data-value="<%: Status %>"><option value="">Tất cả</option>
                <% foreach(string s in States){ %><option><%: s %></option><% } %></select></label>
            <button type="button" class="primary" data-apply>Lọc</button><a class="secondary" href="ThietBi.aspx">Đặt lại</a>
        </div>
        <div class="scroll"><table data-page><thead><tr><th>Mã</th><th>Thiết bị</th><th>Sê-ri</th><th>Vị trí</th><th>Tình trạng</th><th>Thao tác</th></tr></thead><tbody>
        <% foreach(DataRow r in Devices.Rows){ %>
            <tr><td><%: r["MaTB"] %></td><td>
                <a class="adm-device-link" href="ThietBi.aspx?id=<%= r["ID_TB"] %>">
                    <% if((bool)r["CoAnh"]){ %>
                        <img loading="lazy" src="ThietBi.aspx?mode=photo&amp;id=<%= r["ID_TB"] %>" alt="" width="64" height="52" />
                    <% } else { %>
                        <svg aria-hidden="true"><use href="Content/gym.svg#gym"/></svg>
                    <% } %>
                    <span><%: r["TenTB"] %><small><%: r["LoaiTB"] %></small></span>
                </a>
            </td><td><%: r["SoSeri"] %></td>
            <td><%: r["ViTri"] %></td><td><%: r["TinhTrang"] %></td><td><a href="ThietBi.aspx?id=<%= r["ID_TB"] %>">Chi tiết</a>
            · <a href="ThietBi.aspx?id=<%= r["ID_TB"] %>&amp;mode=edit">Sửa</a></td></tr>
        <% } %>
        </tbody></table></div>
    </article>
<% } else if(Device==null || Mode=="edit"){ %>
    <article>
        <h2><%: Device==null?"Thêm thiết bị":"Sửa thiết bị" %></h2>
        <div class="upload">
            <div class="preview"><img alt="Thiết bị" <%= Device==null || Device.IsNull("HinhAnh")?"hidden":"src=\""+AdminInput.Picture(Device["HinhAnh"])+"\"" %> /></div>
            <div><label class="secondary">Chọn ảnh<input type="file" name="HinhAnh" accept="image/png,image/jpeg" class="visually-hidden" /></label>
            <button type="button" class="plain remove">Xóa</button><input type="hidden" name="removeHinhAnh" /><small>PNG, JPG hoặc JPEG, tối đa 2 MB.</small></div>
        </div>
        <div class="fields">
            <label>Mã thiết bị *<input required name="MaTB" maxlength="30" value="<%: Value("MaTB") %>"></label>
            <label>Tên thiết bị *<input required name="TenTB" maxlength="100" value="<%: Value("TenTB") %>"></label>
            <label>Loại *<input required name="LoaiTB" maxlength="80" value="<%: Value("LoaiTB") %>"></label>
            <label>Số sê-ri<input name="SoSeri" maxlength="80" value="<%: Value("SoSeri") %>"></label>
            <label>Ngày mua *<input type="date" required name="NgayMua" max="<%= AdminStats.Iso(Today) %>" value="<%: Value("NgayMua") %>"></label>
            <label>Giá mua (VNĐ) *<input type="number" required min="0" max="999999999999999" name="GiaMua" value="<%: Value("GiaMua") %>"></label>
            <label>Vị trí *<input required name="ViTri" maxlength="100" value="<%: Value("ViTri") %>"></label>
            <label>Tình trạng *<select name="TinhTrang"><% foreach(string s in States){ %><option <%= Value("TinhTrang")==s?"selected":"" %>><%: s %></option><% } %></select></label>
            <label class="wide">Ghi chú<textarea name="GhiChu" maxlength="500"><%: Value("GhiChu") %></textarea></label>
        </div>
        <div class="adm-actions"><button class="primary" name="action" value="save" onclick="return confirm('Lưu thông tin thiết bị?')">Lưu thiết bị</button><a class="secondary" href="ThietBi.aspx">Hủy</a></div>
    </article>
<% } else { %>
    <div class="section-head"><h2><%: Device["TenTB"] %></h2><a class="secondary" href="ThietBi.aspx">Danh sách</a></div>
    <div class="settings">
        <article>
            <% if(!Device.IsNull("HinhAnh")){ %><img class="adm-device" alt="Thiết bị" src="<%= AdminInput.Picture(Device["HinhAnh"]) %>" /><% } %>
            <div class="adm-list">Mã · Loại<strong><%: Device["MaTB"] %> · <%: Device["LoaiTB"] %></strong></div>
            <div class="adm-list">Sê-ri<strong><%: Device["SoSeri"] %></strong></div>
            <div class="adm-list">Ngày mua<strong><%: ((DateTime)Device["NgayMua"]).ToString("dd/MM/yyyy") %></strong></div>
            <div class="adm-list">Giá mua<strong><%: AdminStats.Money((decimal)Device["GiaMua"]) %></strong></div>
            <div class="adm-list">Vị trí<strong><%: Device["ViTri"] %></strong></div>
            <div class="adm-list">Tình trạng<strong><%: Device["TinhTrang"] %></strong></div>
            <div class="adm-list">Ghi chú<span><%: Device["GhiChu"] %></span></div>
            <div class="adm-actions"><a class="secondary" href="ThietBi.aspx?id=<%= DeviceId %>&amp;mode=edit">Sửa</a>
            <% if((string)Device["TinhTrang"]!=States[3]){ %>
                <button class="secondary" name="action" value="stop" formnovalidate onclick="return confirm('Ngừng sử dụng thiết bị này? Lịch sử vẫn được giữ.')">Ngừng sử dụng</button>
            <% } %></div>
        </article>
        <% if((string)Device["TinhTrang"]!=States[3]){ %>
        <article><h3>Ghi nhận bảo trì</h3>
            <div class="fields">
                <label>Ngày bảo trì *<input name="NgayBaoTri" type="date" required value="<%= AdminStats.Iso(Today) %>" max="<%= AdminStats.Iso(Today) %>"></label>
                <label>Lần tiếp theo<input name="NgayTiepTheo" type="date" value="<%: Value("NgayTiepTheo") %>"></label>
                <label class="wide">Chi phí (VNĐ) *<input type="number" name="ChiPhi" required min="0" max="999999999999999" value="<%: Value("ChiPhi") %>"></label>
                <label class="wide">Nội dung *<textarea name="NoiDung" required maxlength="500"><%: Value("NoiDung") %></textarea></label>
            </div>
            <div class="adm-actions"><button class="primary" name="action" value="maintain" onclick="return confirm('Ghi vào lịch sử bảo trì?')">Lưu bảo trì</button></div>
        </article>
        <% } %>
    </div>
    <article class="mt-3"><h3>Lịch sử bảo trì</h3>
        <div class="scroll"><table data-page><thead><tr><th>Ngày</th><th>Nội dung</th><th>Chi phí</th><th>Lần sau</th><th>Người ghi</th></tr></thead><tbody>
        <% foreach(DataRow r in History.Rows){ %><tr><td><%: ((DateTime)r["NgayBaoTri"]).ToString("dd/MM/yyyy") %></td><td><%: r["NoiDung"] %></td>
            <td><%: AdminStats.Money((decimal)r["ChiPhi"]) %></td><td><%: r.IsNull("NgayTiepTheo")?"—":((DateTime)r["NgayTiepTheo"]).ToString("dd/MM/yyyy") %></td><td><%: r["TenDangNhap"] %></td></tr><% } %>
        </tbody></table></div>
    </article>
<% } %>
</asp:Content>
