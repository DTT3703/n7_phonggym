<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Tổng quan" CodeBehind="WebForm1.aspx.cs" Inherits="n7_phonggym.WebForm1" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Register Src="~/AdminPeriod.ascx" TagPrefix="gym" TagName="Period" %>
<%@ Import Namespace="System.Globalization" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <div class="section-head">
        <div><h2>Hoạt động phòng gym</h2><small>Tháng <%: Today.ToString("MM/yyyy") %></small></div>
        <button type="button" class="primary" data-bs-toggle="modal" data-bs-target="#checkout"><svg><use href="Content/gym.svg#plus"/></svg>Đăng ký gói tập</button>
    </div>
    <section class="metrics">
        <article><div><i><svg><use href="Content/gym.svg#people"/></svg></i> Tổng hội viên</div>
            <strong><%: Members.Rows.Count %></strong><small><%: ActiveMembers %> hội viên có gói còn hạn</small></article>
        <article><div><i><svg><use href="Content/gym.svg#wallet"/></svg></i>Doanh thu tháng</div>
            <strong><%: Money(Cash + Transfers) %></strong><small>Tiền mặt <%: Money(Cash) %> · QR <%: Money(Transfers) %></small></article>
        <article><div><i><svg><use href="Content/gym.svg#calendar"/></svg></i>Lịch tập hôm nay</div>
            <strong><%: Sessions %></strong><a href="LichTap.aspx">Xem lịch tập →</a></article>
        <article><div><i><svg><use href="Content/gym.svg#clock"/></svg></i>Gói sắp hết hạn</div>
            <strong><%: Expiring %></strong><button type="button" class="plain" id="expiring">Trong <%: Field("SoNgayNhac") %> ngày tới →</button></article>
    </section>
    <% if (AdminMode) { %>
    <div class="adm-facts">
        <div>Thu hôm nay<strong><%: Money(Stats.TodayIncome) %></strong></div>
        <div>Hết hạn trong <%= ReminderDays %> ngày<strong><%: Stats.Soon.Length %></strong></div>
        <div>Đã hết hạn<strong><%: Stats.Expired %></strong></div>
        <div>Nhân viên · PT<strong><%: Stats.Staff %> · <%: Stats.Trainers %></strong></div>
        <div>Gói có người còn hạn<strong><%: Stats.ActivePlans %></strong></div>
    </div>
    <% if(Stats.Stale>0) { %><small class="alert alert-warning"><%: Stats.Stale %> đăng ký còn ghi hiệu lực dù đã quá hạn. Thống kê tính theo ngày thực tế.</small><% } %>
    <details class="adm-details" open>
        <summary>Phân tích theo kỳ · <%: Stats.Entries.Length %> lượt kích hoạt (gồm <%= Stats.Renewals.Length %> gia hạn) · <%: Money(Stats.Sales.Sum(r=>(decimal)r["SoTien"])) %></summary>
        <gym:Period runat="server" />
        <div class="charts">
            <div><h3>Gói được đăng ký nhiều nhất</h3>
                <% if (Stats.Entries.Length==0) { %><small>Chưa có lượt kích hoạt trong kỳ.</small><% } %>
                <% foreach (var group in Stats.Entries.GroupBy(r=>r["ID_MGT"]).OrderByDescending(g=>g.Count()).Take(5)) { %>
                    <div class="adm-list"><%: group.First()["TenGoiTap"] %><b><%: group.Count() %> lượt</b></div>
                    <div class="adm-track"><i style="width:<%= 100*group.Count()/Stats.Entries.Length %>%"></i></div>
                <% } %>
                <h3>Tình trạng hội viên hôm nay</h3>
                <% foreach(var item in new[]{new {Name="Còn hạn",N=Stats.Active},new {Name="Hết hạn",N=Stats.Expired},new {Name="Khác",N=Stats.Members-Stats.Active-Stats.Expired}}) { %>
                    <div class="line"><%: item.Name %><b><%: item.N %> · <%: Stats.Members==0 ? "—" : (100m*item.N/Stats.Members).ToString("0.#",Vi)+"%" %></b></div>
                    <div class="adm-track"><i style="width:<%= 100*item.N/Math.Max(1,Stats.Members) %>%"></i></div>
                <% } %>
            </div>
            <div><h3>Hội viên đăng ký theo tháng</h3>
                <small>Tính theo lần kích hoạt đầu tiên trong lịch sử.</small>
                <% foreach(var m in Stats.NewMembers.GroupBy(r=>((DateTime)r["LanDau"]).ToString("MM/yyyy"))) { %>
                    <div class="line"><%: m.Key %><b><%: m.Count() %></b></div>
                    <div class="adm-track"><i style="width:<%= 100*m.Count()/Stats.NewMembers.Length %>%"></i></div>
                <% } %>
                <% if(Stats.NewMembers.Length==0) { %><small>Chưa có dữ liệu trong kỳ.</small><% } %>
                <% foreach(DataRow row in Stats.NewMembers.Take(5)) { %><div class="adm-list"><%: row["HoTen"] %><b><%: ((DateTime)row["LanDau"]).ToString("dd/MM/yyyy") %></b></div><% } %>
                <h3>Giao dịch gần nhất trong kỳ</h3>
                <% if(Stats.Sales.Length==0) { %><small>Chưa có phiếu thu. Không suy ra doanh thu từ đăng ký.</small><% } %>
                <% foreach(DataRow row in Stats.Sales.Take(5)) { %><div class="adm-list"><%: row["HoTen"] %> · <%: ((DateTime)row["NgayThu"]).ToString("dd/MM/yyyy") %><b><%: Money((decimal)row["SoTien"]) %></b></div><% } %>
            </div>
        </div>
    </details>
    <details class="adm-details"><summary>Lịch hôm nay và hội viên sắp hết hạn</summary>
        <h3>Lịch tập hôm nay</h3>
        <% if (Sessions==0) { %><small>Không có lịch tập hôm nay.</small><% } %>
        <% foreach(var row in Stats.Schedule.AsEnumerable().Where(r=>(DateTime)r["NgayTap"]==Today && (string)r["TinhTrang"]!="Đã hủy")) { %>
            <div class="adm-list"><%: row["TenChiTietGoi"] %> · <%: row["HoTen"] %><b><%: row["KhungGio"] %></b></div>
        <% } %>
        <h3>Hội viên hết hạn trong <%= ReminderDays %> ngày</h3>
        <% if(Stats.Soon.Length==0) { %><small>Không có hội viên sắp hết hạn.</small><% } %>
        <% foreach(var row in Stats.Soon) { %><div class="adm-list"><%: row["HoTen"] %><b><%: ((DateTime)row["ConDen"]).ToString("dd/MM/yyyy") %></b></div><% } %>
    </details>
    <% if(Alerts!=null) {
        var due=Alerts.AsEnumerable().Where(r=>!r.IsNull("ID_TB")).ToArray(); %>
        <details class="adm-details"><summary>Cảnh báo thiết bị · <%= due.Length %></summary>
            <% if(due.Length==0){ %><small>Chưa có cảnh báo thiết bị.</small><% } %>
            <% foreach(var row in due){ %><div class="adm-list"><a href="ThietBi.aspx?id=<%= row["ID_TB"] %>"><%: row["Ten"] %></a><span><%: row["Loai"] %> · <%: row["ChiTiet"] %></span></div><% } %>
        </details>
    <% } } %>
    <section class="charts">
        <article>
            <div class="line"><h3>Thống kê 6 tháng</h3><select id="series" aria-label="Chọn chỉ số"><option value="packages">Gói kích hoạt</option><option value="income">Doanh thu</option></select></div>
            <div id="bars">
                <% for (int i=5; i>=0; i--) {
                    var start = Today.AddDays(1-Today.Day).AddMonths(-i);
                    var end = start.AddMonths(1);
                    int packages = Activations.AsEnumerable().Count(r => (DateTime)r["NgayKichHoat"] >= start && (DateTime)r["NgayKichHoat"] < end && (DateTime)r["NgayKichHoat"] <= Today);
                    decimal income = Receipts.AsEnumerable().Where(r => (DateTime)r["NgayThu"] >= start && (DateTime)r["NgayThu"] < end).Sum(r => (decimal)r["SoTien"]);
                %>
                <div data-packages="<%= packages %>" data-income="<%= income.ToString(CultureInfo.InvariantCulture) %>">
                    <b></b><span><%: start.ToString("MM/yyyy") %></span>
                </div>
                <% } %>
            </div>
            <small id="caption">Theo ngày kích hoạt của từng kỳ, gồm cả gia hạn.</small>
        </article>
        <article>
            <h3>Trạng thái đăng ký</h3>
            <div class="split">
                <div id="ring"><div><strong><%= Registrations.Rows.Count %></strong>đăng ký</div></div>
                <div class="legend">
                    <% for (int i=0;i<Labels.Length;i++) { if (i==4 && Counts[i]==0) continue; %>
                    <button type="button" class="plain state<%= i %>" data-count="<%= Counts[i] %>" data-state="<%= i %>"><i></i><%: Labels[i] %><b><%= Counts[i] %></b></button>
                    <% } %>
                </div>
            </div>
        </article>
    </section>
    <article id="records">
        <div class="line">
            <div class="switcher">
                <button type="button" class="plain selected" data-table="registrations">Đăng ký gói tập</button>
                <button type="button" class="plain" data-table="receipts">Lịch sử thu tiền</button>
            </div>
            <div class="filters"><label><svg><use href="Content/gym.svg#search"/></svg><input id="search" type="search" placeholder="Tìm hội viên, gói tập…" aria-label="Tìm kiếm" /></label>
            <select id="state" aria-label="Lọc trạng thái"><option value="">Mọi trạng thái</option>
                <% for (int i=0;i<Labels.Length;i++) { %><option value="<%= i %>"><%: Labels[i] %></option><% } %>
            </select>
            <select id="payment" aria-label="Lọc hình thức" hidden><option value="">Mọi hình thức</option><option value="CASH">Tiền mặt</option><option value="QR">Chuyển khoản QR</option></select></div>
        </div>
        <div class="scroll">
            <table id="registrations"><thead><tr><th>Hội viên</th><th>Gói tập</th><th>Kích hoạt</th><th>Hết hạn</th><th>Trạng thái</th></tr></thead>
                <tbody>
                <% foreach (DataRow row in Registrations.Rows) { int state=(int)row["State"]; %>
                    <tr data-filter="<%= state %>" data-member="<%: row["ID_MHV"] %>" data-plan="<%: row["ID_CTG"] %>">
                        <td><div class="person"><b><%: Initials((string)row["HoTen"]) %></b><div><strong><%: row["HoTen"] %></strong><small>HV<%: row["ID_MHV"] %></small></div></div></td>
                        <td><%: row["TenGoiTap"] %><small><%: row["TenChiTietGoi"] %></small></td>
                        <td><%: ((DateTime)row["NgayKichHoat"]).ToString("dd/MM/yyyy") %></td>
                        <td><%: ((DateTime)row["NgayHetHan"]).ToString("dd/MM/yyyy") %></td>
                        <td><span class="pill state<%= state %>"><i></i><%: Labels[state] %></span></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
            <table id="receipts" hidden><thead><tr><th>Phiếu thu</th><th>Hội viên</th><th>Gói tập</th><th>Hình thức</th><th>Số tiền</th><th>Người thu</th></tr></thead><tbody>
                <% foreach(DataRow row in Receipts.Rows) { %>
                <tr data-filter="<%: row["HinhThuc"] %>">
                    <td>PT<%: row["ID"] %><small><%: ((DateTime)row["NgayThu"]).ToString("dd/MM/yyyy HH:mm") %></small></td>
                    <td><%: row["HoTen"] %><small>HV<%: row["ID_MHV"] %></small></td>
                    <td><%: row["TenGoi"] %></td><td><%: (string)row["HinhThuc"]=="QR" ? "Chuyển khoản QR" : "Tiền mặt" %></td>
                    <td><strong><%: Money((decimal)row["SoTien"]) %></strong></td><td><%: row["TenDangNhap"] %></td>
                </tr>
                <% } %>
            </tbody></table>
        </div>
        <div class="line pager"><small id="summary" aria-live="polite"></small><div><button type="button" id="prev">Trước</button><button type="button" id="next">Sau</button></div></div>
    </article>
    <div class="modal fade" id="checkout" tabindex="-1" aria-labelledby="checkoutTitle">
        <div class="modal-dialog modal-dialog-centered"><div class="modal-content">
            <div class="line"><h2 id="checkoutTitle">Đăng ký gói tập</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
            <label>Hội viên<select name="member" id="member">
                <option value="">Chọn hội viên</option>
                <% foreach (DataRow row in Members.Rows) { %><option value="<%: row["ID_MHV"] %>"><%: row["HoTen"] %> · HV<%: row["ID_MHV"] %></option><% } %>
            </select></label>
            <a href="QuanLyHoiVien.aspx">+ Thêm hội viên mới</a>
            <% if(Plans.Rows.Count==0 && n7_phonggym.AccountSession.Can(Session,"CaTap.aspx")){ %><a href="CaTap.aspx">Chưa có ca mở. Tạo ca tập →</a><% } %>
            <label>Gói tập và ca tập<select name="plan" id="plan">
                <option value="">Chọn gói tập</option>
                <% foreach (DataRow row in Plans.Rows) { %>
                <option value="<%: row["ID_CTG"] %>" data-price="<%= ((decimal)row["MucGia"]).ToString(CultureInfo.InvariantCulture) %>" <%= (int)row["ConCho"] <= 0 ? "disabled" : "" %>><%: row["TenChiTietGoi"] %> · <%: row["SoThang"] %> tháng · <%: Money((decimal)row["MucGia"]) %><%: (int)row["ConCho"] <= 0 ? " (Đã đủ chỗ)" : "" %></option>
                <% } %>
            </select></label>
            <small>Kích hoạt hôm nay, áp dụng cho đăng ký mới hoặc gói đã hết hạn, đã hủy.</small>
            <p id="duplicate" hidden class="text-danger" role="alert">Hội viên đã đăng ký ca tập này và gói vẫn còn hạn hoặc sắp bắt đầu. Vui lòng chọn ca khác.</p>
            <div class="line total">Cần thu <strong id="price">—</strong><input type="hidden" name="amount" id="amount" /></div>
            <div class="methods">
                <label><input type="radio" name="method" value="CASH" checked /> Tiền mặt</label>
                <label><input type="radio" name="method" value="QR" <%= Gym.IsNull("AnhQR") ? "disabled" : "" %> /> Chuyển khoản QR</label>
            </div>
            <% if (Gym.IsNull("AnhQR")) { %><small>Quản trị viên cần tải ảnh QR lên trong Cài đặt hệ thống để nhận chuyển khoản.</small>
            <% } else { %>
            <div id="bank" hidden>
                <img src="<%= ImageUrl("AnhQR") %>" alt="QR ngân hàng phòng gym" />
                <strong><%: Field("NganHang") %> <%: Field("SoTaiKhoan") %></strong>
                <div><%: Field("ChuTaiKhoan") %></div>
                <small>Kiểm tra đúng người nhận, số tiền và báo có của ngân hàng trước khi xác nhận.</small>
            </div>
            <% } %>
            <label><input type="checkbox" id="received" name="received" value="yes" /> Tôi đã nhận đủ tiền</label>
            <asp:Button runat="server" ID="Confirm" ClientIDMode="Static" CssClass="primary" Text="Xác nhận và kích hoạt" OnClick="RegisterPlan" />
        </div></div>
    </div>
</asp:Content>
