<%@ Control Language="C#" %>
<%@ Import Namespace="n7_phonggym" %>
<% var stats=((GymAdminPage)Page).Stats; %>
<div class="adm-tools" data-filters>
    <label>Thời gian<select name="range" data-value="<%: stats.Range %>">
        <option value="today">Hôm nay</option><option value="week">7 ngày gần nhất</option>
        <option value="month">Tháng này</option><option value="year">Năm nay</option><option value="custom">Tùy chọn</option>
    </select></label>
    <label>Từ ngày<input name="from" type="date" value="<%= AdminStats.Iso(stats.From) %>"></label>
    <label>Đến ngày<input name="to" type="date" value="<%= AdminStats.Iso(stats.To) %>"></label>
    <button type="button" class="primary" data-apply>Áp dụng</button>
    <a class="secondary" href="<%: Request.Path %>">Đặt lại</a>
</div>
