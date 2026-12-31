<%@ Page Language="C#" MasterPageFile="~/GymAdmin.Master" Title="Lịch tập &amp; PT" CodeBehind="LichTap.aspx.cs" Inherits="n7_phonggym.LichTap" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="n7_phonggym" %>
<asp:Content ContentPlaceHolderID="Body" runat="server">
<% if(Mode=="list"){ %>
<div class="section-head flex-wrap">
    <div><h2>Lịch tập &amp; PT</h2><small>Buổi cá nhân và lớp nhóm theo ca đăng ký</small></div>
    <div class="actions flex-wrap">
        <% if(Manager){ %><a class="secondary" href="CaTap.aspx">Quản lý ca tập</a><% } %>
        <a class="primary" href="LichTap.aspx?mode=new">+ Đặt Lịch Mới</a>
    </div>
</div>
<section class="metrics mb-4">
    <article>Buổi theo bộ lọc<strong><%= Sessions.Rows.Count %></strong></article>
    <article>Lượt đã xếp (trừ hủy)<strong><%= Sessions.AsEnumerable().Where(r=>(string)r["TinhTrang"]!="Đã hủy").Sum(r=>(long)(int)r["SoLuongHV"]) %></strong></article>
    <article>PT đang làm<strong><%= Coaches.AsEnumerable().Count(r=>(int)r["ActivePT"]==1) %></strong></article>
    <article>PT chuyên gia<strong><%= Coaches.AsEnumerable().Count(r=>(int)r["ActivePT"]==1 && !r.IsNull("VIP")) %></strong></article>
</section>
<article>
    <div class="adm-tools" data-filters>
        <label>Tìm kiếm<input name="q" type="search" placeholder="Tên, mã HV, PT, gói, giờ…" value="<%: Keyword %>" maxlength="100"></label>
        <% if(!Trainer){ %><label>Huấn luyện viên<select name="pt" data-value="<%= SelectedPT %>"><option value="0">Tất cả PT</option>
            <% foreach(DataRow r in Coaches.Rows){ %><option value="<%= r[0] %>"><%: r["HoTen"] %> · #<%= r[0] %><%= (int)r["ActivePT"]==0?" (lịch sử)":"" %></option><% } %>
        </select></label><% } %>
        <label>Chế độ xem<select name="view" data-value="<%= Weekly?"week":"list" %>">
            <option value="list">Danh sách</option><option value="week">Lịch tuần</option>
        </select></label>
        <label><%= Weekly?"Ngày trong tuần":"Ngày tập" %><input name="day" type="date" value="<%: Day %>"></label>
        <label>Trạng thái<select name="state" data-value="<%: Status %>"><option value="">Tất cả</option>
            <% foreach(var state in new[]{"Đã đặt","Đang dạy","Hoàn thành","Vắng","Đã hủy","Lịch cũ"}){ %><option><%: state %></option><% } %>
        </select></label>
        <button class="primary" type="button" data-apply>Lọc</button><a class="secondary" href="LichTap.aspx">Xóa lọc</a>
    </div>
    <% if(Plans.Rows.Count==0 || !Coaches.AsEnumerable().Any(r=>(int)r["ActivePT"]==1)){ %>
        <p class="alert alert-warning">Cần có ca tập và PT đang làm việc.
        <% if(Manager){ %><a href="CaTap.aspx">Tạo ca tập</a> · <a href="Nhanvien.aspx">Thêm huấn luyện viên</a><% } %></p>
    <% } %>
    <% if(Weekly){
        var byDay=Sessions.AsEnumerable().ToLookup(r=>((DateTime)r["NgayTap"]).Date);
        var labels=new[]{"Thứ hai","Thứ ba","Thứ tư","Thứ năm","Thứ sáu","Thứ bảy","Chủ nhật"}; %>
    <div class="section-head flex-wrap">
        <h3>Tuần <%= WeekStart.ToString("dd/MM/yyyy") %> – <%= WeekStart.AddDays(6).ToString("dd/MM/yyyy") %></h3>
        <div class="actions">
            <% if(WeekStart.Year>1753 || WeekStart.DayOfYear>7){ %><a class="secondary" href="<%: WeekUrl(WeekStart.AddDays(-7)) %>">‹ Tuần trước</a><% } %>
            <a class="secondary" href="<%: WeekUrl(Today) %>">Tuần này</a>
            <% if(WeekStart.AddDays(7).Year<9999){ %><a class="secondary" href="<%: WeekUrl(WeekStart.AddDays(7)) %>">Tuần sau ›</a><% } %>
        </div>
    </div>
    <div class="pt-week">
        <% for(int i=0;i<7;i++){ var date=WeekStart.AddDays(i); %>
        <section class="<%= date==Today?"is-today":"" %>">
            <h4><%= labels[i] %> <span><%= date.ToString("dd/MM") %></span></h4>
            <% if(!byDay.Contains(date)){ %><small>Trống</small><% } %>
            <% foreach(var r in byDay[date].OrderBy(x=>x["KhungGio"])){ %>
            <a href="LichTap.aspx?id=<%= r["ID_Buoi"] %>" data-status="<%: r["TrangThaiHienThi"] %>">
                <b><%: r["KhungGio"] %></b><strong><%: r["TenChiTietGoi"] %></strong>
                <span><%: r["HoTen"] %></span><small><%: r["TrangThaiHienThi"] %> · <%= r["SoLuongHV"] %> HV</small>
            </a>
            <% } %>
        </section>
        <% } %>
    </div>
    <% } else { %>
    <div class="scroll"><table data-page id="gvLichTap"><thead><tr><th>Ngày và giờ</th><th>Ca tập</th><th>PT</th><th>Sĩ số</th><th>Ghi chú</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
    <tbody><% foreach(DataRow r in Sessions.Rows){ %>
        <tr><td><%: ((DateTime)r["NgayTap"]).ToString("dd/MM/yyyy") %><small><%: r["KhungGio"] %></small></td>
        <td><%: r["TenChiTietGoi"] %><small><%: r["TenGoiTap"] %></small></td>
        <td><%: r["HoTen"] %> <%: r.IsNull("VIP")?"":"★" %><small><%: r["ChuyenMon"] %></small></td>
        <td><%= r["SoLuongHV"] %> / <%= r["SoLuongHVToiDa"] %></td><td style="max-width:240px;white-space:normal;overflow-wrap:anywhere"><%: r["DanhGiaBuoi"] %></td>
        <td><%: r["TrangThaiHienThi"] %></td>
        <td><a href="LichTap.aspx?id=<%= r["ID_Buoi"] %>">Chi tiết</a>
        <% if((string)r["TinhTrang"]=="Đã đặt" && r.IsNull("VaoDay")){ %> · <a href="LichTap.aspx?mode=edit&amp;id=<%= r["ID_Buoi"] %>">Sửa</a><% } %></td></tr>
    <% } %></tbody></table></div>
    <% } %>
</article>
<% } else if(Mode=="new" || Mode=="edit"){ %>
<article>
    <div class="section-head"><h2><%: Key==0?"Đặt lịch tập mới":"Cập nhật lịch #"+Key %></h2><a href="LichTap.aspx">Về lịch tập</a></div>
    <% if(Plans.Rows.Count==0 || Coaches.Rows.Count==0 || People.Rows.Count==0){ %>
        <p class="alert alert-warning">Cần có PT, ca tập và hội viên đã đăng ký gói còn hạn.
        <% if(Manager){ %><a href="Nhanvien.aspx">Nhân viên</a> · <a href="CaTap.aspx">Ca tập</a><% } %>
        <% if(!Trainer){ %> · <a href="WebForm1.aspx">Đăng ký gói</a><% } %></p>
    <% } else { %>

    <div class="fields">
        <label>Gói và ca tập<select id="ddlChiTietGoi" name="group" required><option value="">Chọn ca tập</option>
            <% foreach(DataRow r in Plans.Rows){ %><option value="<%= r[0] %>" <%= Group==(int)r[0]?"selected":"" %>><%: r["TenChiTietGoi"] %> · <%: r["TenGoiTap"] %> · tối đa <%= r["SoLuongHVToiDa"] %> HV</option><% } %>
        </select></label>
        <label>Huấn luyện viên<select id="ddlPT" name="coach" required><option value="">Chọn PT</option>
            <% foreach(DataRow r in Coaches.Rows){ %><option value="<%= r[0] %>" <%= SelectedPT==(int)r[0]?"selected":"" %>><%: r["HoTen"] %> · #<%= r[0] %> · <%: r["ChuyenMon"] %></option><% } %>
        </select></label>
        <label>Ngày tập<input id="txtNgayTap" type="date" name="date" required min="<%= AdminStats.Iso(Today) %>" value="<%: Value("date",AdminStats.Iso(Lesson==null?Today:(DateTime)Lesson["NgayTap"])) %>"></label>
        <div class="d-flex gap-2"><label class="flex-fill">Bắt đầu<input type="time" name="from" required value="<%: Value("from",Times[0]) %>"></label>
        <label class="flex-fill">Kết thúc<input type="time" name="to" required value="<%: Value("to",Times[1]) %>"></label></div>
    </div>
    <h3 class="mt-4">Hội viên tham gia <span id="size"></span></h3>
    <small>Chọn một người để tập 1–1 hoặc nhiều người cho lớp nhóm. Mỗi người có mặt sẽ dùng một lượt PT.</small>
    <div id="members" class="my-3" style="max-height:280px;overflow:auto">
        <% foreach(DataRow r in People.Rows){ var blocked=BookingBlock(r); %>
        <div data-group="<%= r["ID_CTG"] %>" class="py-2" data-block="<%: blocked %>"
             data-start="<%= AdminStats.Iso((DateTime)r["NgayKichHoat"]) %>" data-end="<%= AdminStats.Iso((DateTime)r["NgayHetHan"]) %>">
        <label><input type="checkbox" name="members" disabled value="<%= r["ID_MHV"] %>" <%= Chosen.Contains((int)r["ID_MHV"]) && Group==(int)r["ID_CTG"]?"checked":"" %>>
        <%: r["HoTen"] %> · HV<%= r["ID_MHV"] %> · đến <%= ((DateTime)r["NgayHetHan"]).ToString("dd/MM/yyyy") %>
        <span class="fw-semibold"><%: Balance(r) %></span>
        <span class="text-danger" data-reason><%: blocked %></span></label></div>
        <% } %>
    </div>
    <small id="empty">Chọn ca có hội viên đã đăng ký. Nếu danh sách trống, hãy kiểm tra đăng ký ở Tổng quan.</small>
    <small id="hint" role="status"></small>
    <label class="w-100 mt-3">Ghi chú (tối đa 500 ký tự)<textarea id="txtDanhGiaBuoi" class="form-control" maxlength="500" name="note"><%: Value("note",Lesson==null?"":Lesson["DanhGiaBuoi"]) %></textarea></label>
    <div class="adm-actions"><button class="primary" name="action" value="save" id="btnSaveLichTap" disabled>Lưu lịch tập</button><a href="LichTap.aspx">Hủy thay đổi</a></div>
    <script>
    (function(){
        const group=document.getElementById('ddlChiTietGoi'), box=document.getElementById('members');
        const date=document.getElementById('txtNgayTap'), hint=document.getElementById('hint');
        function refresh(){
            let count=0, visible=0, available=0;
            box.querySelectorAll('[data-group]').forEach(row=>{
                const cb=row.querySelector('input');
                row.hidden=row.dataset.group!==group.value;
                const reason=row.dataset.block || (!date.value ? 'Chọn ngày tập' :
                    date.value<row.dataset.start ? 'Chưa đến ngày kích hoạt' :
                    date.value>row.dataset.end ? 'Hết hạn vào ngày đã chọn' : '');
                cb.disabled=row.hidden || !!reason;
                row.querySelector('[data-reason]').textContent=reason ? ' · '+reason : '';
                if(row.hidden) return;
                visible++;
                if(cb.disabled) { cb.checked=false; return; }
                available++;
                if(cb.checked) count++;
            });
            document.getElementById('size').textContent='('+count+')';
            document.getElementById('empty').hidden=visible>0;
            hint.textContent=!visible || count ? '' : available ? 'Chọn hội viên để lưu lịch.' :
                'Không có hội viên đủ điều kiện. Hãy kiểm tra gói, lượt PT và ngày tập.';
            document.getElementById('btnSaveLichTap').disabled=!count;
        }
        box.onchange=group.onchange=date.oninput=refresh; refresh();
    })();
    </script>
    <% } %>
</article>
<% } else if(Mode=="detail"){ bool pending=(string)Lesson["TinhTrang"]=="Đã đặt", started=!Lesson.IsNull("VaoDay"); %>
<article>
    <div class="section-head"><h2>Buổi #<%= Key %> · <%: Lesson["TenChiTietGoi"] %></h2><a href="LichTap.aspx">Về lịch tập</a></div>
    <p><%: Lesson["HoTen"] %> · <%= ((DateTime)Lesson["NgayTap"]).ToString("dd/MM/yyyy") %> · <%: Lesson["KhungGio"] %> · <b><%: pending && started?"Đang dạy":Lesson["TinhTrang"] %></b></p>
    <small><%: started?"Vào dạy lúc "+((DateTime)Lesson["VaoDay"]).ToString("HH:mm"):"" %></small>

    <h3 class="mt-4">Danh sách hội viên</h3>
    <% if(Roster.Rows.Count==0){ %><p>Lịch cũ chưa có danh sách cá nhân.</p><% } %>
    <% foreach(DataRow r in Roster.Rows){ %>
        <div class="adm-list"><label><% if(pending && started && CanTeach){ %><input name="present" value="<%= r["ID_MHV"] %>" type="checkbox"> Có mặt · <% } %>
        <%: r["HoTen"] %> · HV<%= r["ID_MHV"] %> <%: r.IsNull("CoMat")?"":(bool)r["CoMat"]?"· Có mặt":"· Vắng" %></label>
        <% if(CanTeach && (string)Lesson["TinhTrang"]!="Đã hủy"){ %><a href="LichTap.aspx?mode=journal&amp;id=<%= Key %>&amp;member=<%= r["ID_MHV"] %>">Sổ tập &amp; InBody</a><% } %></div>
    <% } %>
    <% if(pending && started && CanTeach){ %>
        <label class="w-100 mt-3">Đánh giá buổi tập<textarea class="form-control" name="note" maxlength="500"><%: Value("note",Lesson["DanhGiaBuoi"]) %></textarea></label>
        <small>Đánh dấu người có mặt. Người vắng không bị trừ lượt. Chốt xong không thể sửa.</small>
    <% } else { %><p class="mt-3"><%: Lesson["DanhGiaBuoi"] %></p><% } %>
    <div class="adm-actions">
        <% if(pending && !started){ %>
            <% if(CanTeach && Roster.Rows.Count>0){ %><button class="primary" name="action" value="start">Vào dạy</button><% } %>
            <a class="secondary" href="LichTap.aspx?mode=edit&amp;id=<%= Key %>">Sửa lịch</a>
            <button class="secondary text-danger" name="action" value="cancel" onclick="return confirm('Hủy buổi này và giữ lịch sử?')">Hủy buổi</button>
        <% } else if(pending && CanTeach){ %><button name="action" value="finish" class="primary" onclick="return confirm('Chốt danh sách có mặt và trừ lượt PT?')">Chốt điểm danh</button><% } %>
    </div>
</article>
<% } else if(Mode=="journal"){ %>
<article>
    <div class="section-head"><h2>Sổ tập · <%: Lesson["HoTen"] %></h2><a href="LichTap.aspx?id=<%= Key %>">Về buổi tập</a></div>
    <p>PT phụ trách · <%: Lesson["TenPT"] %></p>
    <div class="adm-tools">
        <% foreach(string k in new[]{"weight","muscle","fat"}){ %>
        <label><%: k=="weight"?"Cân nặng (kg)":k=="muscle"?"Khối cơ (kg)":"Mỡ cơ thể (%)" %>
        <input name="<%= k %>" value="<%: Value(k) %>" type="number" min="0" step="0.01" max="<%= k=="fat"?"100":"999.99" %>"></label>
        <% } %>
    </div>
    <div class="fields"><label>Giáo án<textarea rows="4" class="form-control" name="plan" maxlength="1500"><%: Value("plan") %></textarea></label>
        <label>Dinh dưỡng<textarea rows="4" class="form-control" name="meal" maxlength="1500"><%: Value("meal") %></textarea></label></div>
    <div class="adm-actions"><button class="primary" name="action" value="journal">Lưu vào sổ tập</button><small>Hội viên có thể xem nội dung này trong Lịch tập.</small></div>
    <% foreach(DataRow r in Journal.Rows){ %><div class="border-top py-3"><b><%= ((DateTime)r["NgayGhi"]).ToString("dd/MM/yyyy HH:mm") %> · <%: r["HoTen"] %></b>
        <small>Cân nặng <%: r["CanNang"] %> · Khối cơ <%: r["KhoiCo"] %> · Mỡ <%: r["TyLeMo"] %></small>
        <p style="white-space:pre-wrap;overflow-wrap:anywhere"><%: r["GiaoAn"] %></p><p style="white-space:pre-wrap;overflow-wrap:anywhere"><%: r["DinhDuong"] %></p></div><% } %>
</article>
<% } %>
</asp:Content>
