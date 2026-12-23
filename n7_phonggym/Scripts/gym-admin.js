(() => {
    'use strict';
    const $ = id => document.getElementById(id);
    const menu = document.querySelector('.menu');
    function toggleMenu(open) {
        $('side').classList.toggle('open', open);
        $('shade').hidden = !open;
        menu.setAttribute('aria-expanded', open);
    }
    menu.onclick = () => toggleMenu(true);
    $('shade').onclick = () => toggleMenu(false);
    document.addEventListener('keydown', event => { if (event.key === 'Escape') toggleMenu(false); });

    if ($('holidays')) {
        $('addDay').onclick = () => {
            $('holidays').append($('dayTemplate').content.cloneNode(true));
            $('holidays').lastElementChild.querySelector('input').focus();
        };
        $('holidays').onclick = event => {
            if (event.target.matches('.remove')) event.target.parentNode.remove();
        };
        document.querySelectorAll('.upload').forEach(box => {
            const file = box.querySelector('[type=file]');
            const remove = box.querySelector('.remove');
            const flag = box.querySelector('[type=hidden]');
            const preview = box.querySelector('img');
            const original = preview.getAttribute('src');
            let url;
            function refresh() {
                if (url) URL.revokeObjectURL(url);
                url = file.files.length ? URL.createObjectURL(file.files[0]) : null;
                const src = url || (flag.value === '1' ? null : original);
                if (src) preview.src = src;
                else preview.removeAttribute('src');
                preview.hidden = remove.hidden = !src;
                if (box.dataset.key === 'AnhQR') {
                    $('qrStatus').textContent = url ? 'Chờ lưu' : src ? 'Đã thiết lập' : 'Chưa có QR';
                    $('qrStatus').className = 'pill ' + (src && !url ? 'state0' : 'state1');
                }
            }
            file.onchange = () => {
                const image = file.files[0];
                if (image && (image.size > 1572864 || !['image/png', 'image/jpeg'].includes(image.type))) {
                    file.value = '';
                    alert('Hãy chọn ảnh JPG hoặc PNG tối đa 1,5 MB.');
                }
                if (file.files.length) flag.value = '';
                refresh();
            };
            remove.onclick = () => {
                flag.value = '1';
                file.value = '';
                refresh();
            };
            refresh();
        });
    }

    if (!$('records')) return;
    const currency = value => Number(value).toLocaleString('vi-VN') + ' ₫';
    const caption = $('caption').textContent;
    function drawBars() {
        const mode = $('series').value;
        const bars = Array.from($('bars').children);
        const max = Math.max(1, ...bars.map(b => Number(b.dataset[mode])));
        bars.forEach(bar => {
            const amount = Number(bar.dataset[mode]);
            const label = mode === 'income' ? currency(amount) : String(amount);
            const column = bar.querySelector('b');
            column.style.height = amount / max * 80 + '%';
            column.dataset.label = mode === 'income' && amount >= 1000 ?
                new Intl.NumberFormat('vi-VN', {notation:'compact', maximumFractionDigits:1}).format(amount) : label;
            bar.title = bar.textContent.trim() + ' · ' + label;
        });
        $('caption').textContent = mode === 'income' ? 'Tổng tiền mặt và chuyển khoản đã xác nhận theo tháng thu.' : caption;
    }
    $('series').onchange = drawBars;
    drawBars();

    let active = 'registrations', page = 0;
    const limit = 8;
    const normalize = text => text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/đ/g, 'd');
    function render() {
        const query = normalize($('search').value.trim());
        const filter = $(active === 'registrations' ? 'state' : 'payment').value;
        let count = 0;
        for (const row of $(active).tBodies[0].rows) {
            const match = (!filter || row.dataset.filter === filter) && normalize(row.textContent).includes(query);
            row.hidden = !match || Math.floor(count / limit) !== page;
            if (match) count++;
        }
        $('summary').textContent = count ? (page * limit + 1) + ' – ' + Math.min(count, (page+1)*limit) + ' / ' + count + ' kết quả'
            : $(active).tBodies[0].rows.length ? 'Không tìm thấy kết quả.' : active === 'receipts' ? 'Chưa có phiếu thu.' : 'Chưa có đăng ký.';
        $('prev').disabled = page === 0;
        $('next').disabled = count <= (page + 1) * limit;
    }
    function switchTable(id, filter = '') {
        active = id;
        $('registrations').hidden = $('state').hidden = id !== 'registrations';
        $('receipts').hidden = $('payment').hidden = id !== 'receipts';
        $('search').value = $('payment').value = '';
        $('state').value = filter;
        document.querySelectorAll('[data-table]').forEach(btn => btn.classList.toggle('selected', btn.dataset.table === id));
        page = 0;
        render();
    }
    document.querySelectorAll('[data-table]').forEach(btn => btn.onclick = () => switchTable(btn.dataset.table));
    ['search','state','payment'].forEach(id => $(id).oninput = () => { page = 0; render(); });
    $('prev').onclick = () => { page--; render(); };
    $('next').onclick = () => { page++; render(); };
    render();
    function filterState(state) {
        switchTable('registrations', state);
        $('records').scrollIntoView({behavior:'smooth'});
    }
    $('expiring').onclick = () => filterState('1');
    const segments = [];
    const total = $('registrations').tBodies[0].rows.length;
    let angle = 0;
    document.querySelectorAll('[data-count]').forEach(item => {
        const end = angle + Number(item.dataset.count) * 360 / (total || 1);
        segments.push(getComputedStyle(item).getPropertyValue('--dot') + ' ' + angle + 'deg ' + end + 'deg');
        angle = end;
        item.onclick = () => filterState(item.dataset.state);
    });
    if (total) $('ring').style.background = 'conic-gradient(' + segments.join(',') + ')';

    const confirm = $('Confirm');
    const unavailable = new Set(Array.from(document.querySelectorAll('#registrations tbody tr'))
        .filter(row => ['0', '1', '4'].includes(row.dataset.filter))
        .map(row => row.dataset.member + '/' + row.dataset.plan));
    function updatePayment(reset) {
        const price = $('plan').selectedOptions[0].dataset.price;
        const duplicate = unavailable.has($('member').value + '/' + $('plan').value);
        const ready = !duplicate && !!price && !!$('member').value;
        $('duplicate').hidden = !duplicate;
        $('amount').value = price || '';
        $('price').textContent = ready ? currency(price) : '—';
        if ($('bank')) $('bank').hidden = !ready || !document.querySelector('[value=QR][type=radio]').checked;
        if (reset) $('received').checked = false;
        $('received').disabled = !ready;
        confirm.disabled = !$('received').checked || !ready;
    }
    $('checkout').onchange = e => updatePayment(e.target !== $('received'));
    $('checkout').addEventListener('show.bs.modal', () => updatePayment(true));
    updatePayment(true);
})();
