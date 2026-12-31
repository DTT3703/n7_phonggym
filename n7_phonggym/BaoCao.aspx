<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Thống kê &amp; Báo cáo" CodeBehind="BaoCao.aspx.cs" Inherits="n7_phonggym.BaoCao" %>
<%@ Import Namespace="System.Linq" %>
<%@ Register Src="~/AdminPeriod.ascx" TagPrefix="gym" TagName="Period" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
    <article>
        <div class="section-head">
            <div><h2><%: Names[Kind] %></h2><small><%: Stats.From.ToString("dd/MM/yyyy") %> – <%: Stats.To.ToString("dd/MM/yyyy") %><%: QueryText==""?"":" · "+QueryText %></small></div>
            <div class="actions"><button type="button" class="secondary" onclick="window.print()">In báo cáo</button>
            <button class="primary" name="action" value="csv">Xuất CSV</button></div>
        </div>
        <div class="adm-tools" data-filters>
            <label>Báo cáo<select name="kind" data-value="<%= Kind %>"><% for(int i=0;i<Names.Length;i++){ %><option value="<%= i %>"><%: Names[i] %></option><% } %></select></label>
            <label>Tìm trong kết quả<input type="search" name="q" maxlength="100" value="<%: QueryText %>" /></label>
        </div>
        <gym:Period runat="server" />
        <% if(Kind==6) { %>
        <div class="adm-facts"><div>Hội viên<strong><%= Stats.Members %></strong></div><div>Mới trong kỳ*<strong><%= Stats.NewMembers.Length %></strong></div>
            <div>Lượt gia hạn<strong><%= Stats.Renewals.Length %></strong></div>
            <div>Còn hạn<strong><%= Stats.Active %></strong></div><div>Trong <%= ReminderDays %> ngày<strong><%= Stats.Soon.Length %></strong></div><div>Đã hết hạn<strong><%= Stats.Expired %></strong></div></div>
        <small>* Hội viên mới được tính theo lần kích hoạt đầu tiên. Gia hạn tính từ lần kích hoạt thứ hai cùng ca. Dấu — ở ngày tạo hồ sơ là dữ liệu cũ chưa có ngày tạo.</small>
        <% } else if(Kind==10) { %>
        <small>So với <%= (Stats.To-Stats.From).Days+1 %> ngày liền trước. Doanh thu theo ngày thu và lượt PT theo từng người có mặt trong buổi hoàn thành. Dấu — nghĩa là kỳ trước bằng 0, chưa tính được phần trăm thay đổi.</small>
        <% } else if(Kind==9) { int all=Present+Absent+Canceled; %>
        <div class="adm-facts">
            <div>Có mặt · <%= Present %><strong class="text-success"><%= Rate(Present,all) %></strong></div>
            <div>Vắng · <%= Absent %><strong><%= Rate(Absent,all) %></strong></div>
            <div>Hủy · <%= Canceled %><strong class="text-danger"><%= Rate(Canceled,all) %></strong></div>
        </div>
        <small>Mỗi người trong một buổi đã chốt hoặc đã hủy tính một lượt. Buổi nhóm tính riêng từng người. Loại trừ lịch cũ thiếu danh sách và buổi đang chờ điểm danh.</small>
        <% } else if(Kind>=7) { %>
        <small>Hiện có <%: Stats.Staff %> nhân viên, trong đó <%: Stats.Trainers %> PT. Tổng lịch gồm cả buổi đã hủy và lịch cũ. Chỉ buổi hoàn thành được tính là đã dạy.</small>
        <% } else { %>
        <small>Chỉ cộng phiếu thu đã ghi nhận. Không đủ căn cứ xác định doanh thu của đăng ký thiếu phiếu.</small>
        <% if(Kind==5){ %><small>Tính từng kỳ kích hoạt, gồm cả gia hạn. Doanh thu theo ngày thu.</small><% } %>
        <% } %>
        <% if(Kind==7 && Performance.Count>0){ %>
        <section class="pt-performance">
            <h3>Buổi hoàn thành theo PT</h3>
            <p>Độ dài thanh thể hiện số buổi hoàn thành. Tỷ lệ thực dạy tính trên các buổi đã hoàn thành, vắng hoặc hủy.</p>
            <% foreach(var coach in Performance.OrderByDescending(x=>x.Completed)){ %>
            <div class="pt-bar">
                <b><%: coach.Name %></b>
                <div class="adm-track" aria-hidden="true"><i style="width:<%= 100L*coach.Completed/Math.Max(1,MaxCompleted) %>%"></i></div>
                <strong><%= coach.Completed %> buổi</strong>
                <span><%= coach.Closed==0 ? "Chưa có kết quả" : Math.Round(100m*coach.Completed/coach.Closed,1).ToString("0.#")+"%" %></span>
            </div>
            <% } %>
        </section>
        <% } %>
        <div class="adm-list"><b>Tổng sau lọc</b><strong id="total"><%: Total %></strong></div>
        <div class="scroll"><table data-page><thead><tr><% foreach(var col in Head){ %><th><%: col %></th><% } %></tr></thead>
        <tbody><% foreach(var row in ReportRows){ %><tr><% foreach(var cell in row){ %><td><%: cell %></td><% } %></tr><% } %></tbody></table></div>
    </article>
</asp:Content>
