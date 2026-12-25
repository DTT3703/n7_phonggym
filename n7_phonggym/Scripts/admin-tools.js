(() => {
    const form = document.querySelector('form');
    form.addEventListener('submit', e => {
        if (e.submitter && e.submitter.value === 'csv') return;
        if (form.getAttribute('aria-busy') === 'true') { e.preventDefault(); return; }
        form.setAttribute('aria-busy','true');
        window.setTimeout(() => form.removeAttribute('aria-busy'),15000);
    });
    window.addEventListener('pageshow', () => form.removeAttribute('aria-busy'));
    const logout = document.getElementById('admLogout');
    if (logout) logout.onclick = () => {
        if (confirm('Đăng xuất khỏi hệ thống?')) document.querySelector('#side [id$="LogoutButton"]').click();
    };
    document.querySelectorAll('[data-show]').forEach(btn => btn.onclick = () => {
        const el = btn.previousElementSibling;
        el.type = el.type === 'password' ? 'text' : 'password';
        btn.textContent = el.type === 'password' ? 'Hiện' : 'Ẩn';
    });
    document.querySelectorAll('table[data-page]').forEach(table => {
        const rows = Array.from(table.tBodies[0].rows);
        let page = 0;
        const pager = document.createElement('div');
        pager.className = 'line pager adm-page';
        pager.innerHTML = '<small aria-live="polite"></small><div><button type="button">Trước</button><button type="button">Sau</button></div>';
        table.parentElement.after(pager);
        const [prev,next] = pager.querySelectorAll('button');
        function refresh() {
            rows.forEach((row,i) => row.hidden = Math.floor(i/10) !== page);
            pager.querySelector('small').textContent = rows.length ? (page*10+1)+' – '+Math.min(page*10+10,rows.length)+' / '+rows.length+' kết quả' : 'Không có dữ liệu phù hợp.';
            prev.disabled = page === 0;
            next.disabled = page*10+10 >= rows.length;
        }
        prev.onclick = () => { page--; refresh(); };
        next.onclick = () => { page++; refresh(); };
        refresh();
    });
    const fields = document.querySelectorAll('[data-filters] input,[data-filters] select');
    fields.forEach(el => {
        if (el.dataset.value) el.value = el.dataset.value;
        if (el.type === 'date' && document.querySelector('[name=range]'))
            el.oninput = () => document.querySelector('[name=range]').value = 'custom';
        el.onkeydown = e => { if (e.key === 'Enter') { e.preventDefault(); apply(); } };
    });
    function apply() {
        const params = new URLSearchParams();
        fields.forEach(el => params.set(el.name,el.value.trim()));
        location.search = params;
    }
    document.querySelectorAll('[data-apply]').forEach(button => button.onclick = apply);
})();
