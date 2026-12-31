# Chạy sau cài đặt hoặc sau từng lần nâng cấp trên bản thử riêng.
# Nếu cung cấp Url, dùng IIS Express cục bộ trỏ đúng CSDL thử. Đăng nhập có thể ghi nhật ký.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][ValidatePattern('^N7_(Demo|New|Upgrade|Test|Preflight)(_[a-zA-Z0-9_]+)?$')][string]$Database,
    [ValidatePattern('^https?://(localhost|127\.0\.0\.1):[0-9]+/?$')][string]$Url,
    [PSCredential]$Admin,
    [switch]$TestFlows
)
$ErrorActionPreference='Stop'
$builder=[Data.SqlClient.SqlConnectionStringBuilder]::new()
$builder['Data Source']=$Server
$builder['Initial Catalog']=$Database
$builder['Integrated Security']=$true
$builder['Pooling']=$false
$conn=[Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
try{
    $conn.Open()
    $q=$conn.CreateCommand()
    # Chỉ lấy hai khối đọc, không chạy phần cài đặt hoặc cập nhật.
    $script=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\n7_phonggym.sql'))
    $blocks=foreach($label in 'SPEC','CHECK'){
        $block=[regex]::Matches($script,"(?s)-- N7_${label}_BEGIN(.*?)-- N7_${label}_END")
        if($block.Count -ne 1){throw "Không tìm được khối kiểm tra $label"}
        $block[0].Groups[1].Value
    }
    $q.CommandText=$blocks -join ' '
    $result=[Data.DataSet]::new()
    [void][Data.SqlClient.SqlDataAdapter]::new($q).Fill($result)
    $n=$result.Tables.Count
    if($n -lt 2 -or $result.Tables[$n-1].Rows[0][0] -ne 'SẴN SÀNG theo các kiểm tra trên'){
        if($n -ge 2){$result.Tables[$n-2] | Out-Host}
        throw 'Xem các lỗi trong phần kiểm tra n7_phonggym.sql trước khi tiếp tục.'
    }
    Write-Output "PASS SQL $Server / $Database"
}finally{$conn.Dispose()}
if(!$Url){return}
$Url=$Url.TrimEnd('/')
$projectPath=Join-Path $PSScriptRoot '..\n7_phonggym'
$currentConfig=Join-Path $projectPath 'Database.local.config'
if(Test-Path -LiteralPath $currentConfig){
    [xml]$config=Get-Content -LiteralPath $currentConfig -Encoding UTF8 -Raw
    $item=$config.appSettings.add | Where-Object key -eq 'GymDatabase'
    $connectionString=$item.value
}else{
    [xml]$config=Get-Content -LiteralPath (Join-Path $projectPath 'Connections.local.config') -Encoding UTF8 -Raw
    $item=$config.connectionStrings.add | Where-Object name -eq 'GymConnectionString'
    $connectionString=$item.connectionString
}
$dest=[Data.SqlClient.SqlConnectionStringBuilder]::new($connectionString)
if($dest.DataSource -ne $Server -or $dest.InitialCatalog -ne $Database){throw 'Sai cấu hình SQL của phòng gym'}
$pages='WebForm1','Caidathethong','HoSoAdmin','BaoCao','NhatKy','ThietBi','ThongBao',
       'QuanLyHoiVien','GoiTap','LichTap','Nhanvien','CaTap','CaLam'
$markers=@{
    WebForm1='Hoạt động phòng gym'
    Caidathethong='Cấu hình phòng gym'
    BaoCao='Xuất CSV'
    NhatKy='Hoạt động quản trị'
    ThietBi='Thiết bị phòng gym'
    ThongBao='thông báo chưa đọc'
    HoSoAdmin='Thông tin cá nhân'
    QuanLyHoiVien='Thêm hội viên mới'
    GoiTap='Thêm Gói Tập Mới'
    LichTap='Đặt Lịch Mới'
    Nhanvien='Thêm Nhân Viên Mới'
    CaTap='Ca tập theo gói'
    CaLam='Thu nhập tạm tính'
}
foreach($page in $pages){
    $guest=Invoke-WebRequest "$Url/$page.aspx" -UseBasicParsing
    if($guest.BaseResponse.ResponseUri.AbsolutePath -ne '/DangNhap.aspx'){throw "Khách truy cập được $page"}
}
Write-Output 'PASS khách được đưa về đăng nhập'
if(!$Admin){return}
$form=Invoke-WebRequest "$Url/DangNhap.aspx" -UseBasicParsing -SessionVariable session
if($form.Content -match 'alert-danger'){throw 'Trang đăng nhập báo lỗi cấu hình hoặc CSDL.'}
$body=@{txtUsername=$Admin.UserName;txtPassword=$Admin.GetNetworkCredential().Password;btnLogin='ĐĂNG NHẬP'}
foreach($field in $form.InputFields){
    if($field.type -eq 'hidden' -and $field.name){$body[$field.name]=$field.value}
}
try{
    $login=Invoke-WebRequest "$Url/DangNhap.aspx" -UseBasicParsing -WebSession $session -Method Post -Body $body
    if($login.BaseResponse.ResponseUri.AbsolutePath -ne '/WebForm1.aspx'){throw 'Đăng nhập thất bại'}
}finally{$body.Clear()}
foreach($page in $pages){
    $r=Invoke-WebRequest "$Url/$page.aspx" -UseBasicParsing -WebSession $session
    if($r.StatusCode -ne 200 -or $r.BaseResponse.ResponseUri.AbsolutePath -ne "/$page.aspx" -or
       $r.Content -match 'class="alert alert-danger' -or
       !$r.Content.Contains($markers[$page])){throw "Kiểm tra lại trang $page"}
    Write-Output "PASS Admin $page"
}

# Bài thử có ghi dữ liệu, chỉ Test-Install gọi trong CSDL tạm do nó tạo.
if (!$TestFlows) { return }
if ($Database -cnotmatch '^N7_Test_[0-9a-f]{32}$') { throw 'Cần CSDL thử tự dọn của Test-Install.' }

function Get-N7Page($page, $client=$session) {
    Invoke-WebRequest "$Url/$page" -WebSession $client -UseBasicParsing
}
function Submit-N7Form($page, $values, $form=$null, $client=$session) {
    if (!$form) { $form=Get-N7Page $page $client }
    $fields=@{}
    foreach ($f in $form.InputFields) {
        if ($f.type -eq 'hidden' -and $f.name) { $fields[$f.name]=[Net.WebUtility]::HtmlDecode($f.value) }
    }
    foreach ($key in $values.Keys) { $fields[$key]=$values[$key] }
    Invoke-WebRequest "$Url/$page" -Method Post -Body $fields -WebSession $client -UseBasicParsing
}
function Assert-N7Text($result, $text) {
    $html=[Net.WebUtility]::HtmlDecode($result.Content)
    if (!$html.Contains($text)) {
        $detail=[regex]::Match($html,'class="alert alert-danger[^"]*">([^<]*)').Groups[1].Value
        throw "Thiếu '$text' tại $($result.BaseResponse.ResponseUri.AbsolutePath). $detail"
    }
}
function Get-N7Number([string]$sql) {
    $q.CommandText=$sql
    [int]$q.ExecuteScalar()
}

$conn=[Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
try {
    $conn.Open()
    $q=$conn.CreateCommand()
    $hv=@{txtHoTen='N7 Tester';txtNgaySinh='1995-01-01';ddlGioiTinh='Nam';txtDiaChi='A';btnSave='Save'}
    $gt=@{txtTenGoiTap='N7 Plan';txtSoThang=1;txtSoLuotPT=3;txtSoLuotTuDo=7;txtMucGia=450000;btnSaveGoiTap='Save'}
    Assert-N7Text (Submit-N7Form 'QuanLyHoiVien.aspx' $hv) 'Đã thêm hội viên'
    Assert-N7Text (Submit-N7Form 'GoiTap.aspx' $gt) 'Đã thêm gói tập'
    $id=Get-N7Number "SELECT ID_MHV FROM HOI_VIEN WHERE HoTen='N7 Tester' AND NgayTao IS NOT NULL"
    $plan=Get-N7Number "SELECT ID_MGT FROM GOI_TAP WHERE TenGoiTap='N7 Plan'"
    if (!$id -or !$plan) { throw 'Thiếu hội viên hoặc gói vừa tạo.' }

    # Hai biểu mẫu cùng phiên bản. Trang xếp theo mã giảm dần, bản vừa tạo ở dòng đầu.
    foreach ($test in @(
        @{page='QuanLyHoiVien.aspx';grid='gvHoiVien';values=$hv;key='txtDiaChi';value='B'},
        @{page='GoiTap.aspx';grid='gvGoiTap';values=$gt;key='txtMucGia';value='490000'}
    )) {
        $edit=@{__EVENTTARGET=($test.grid+'$ctl02$lnkSua');__EVENTARGUMENT=''}
        $a=Submit-N7Form $test.page $edit
        $b=Submit-N7Form $test.page $edit
        $values=$test.values.Clone()
        $values[$test.key]=$test.value
        Assert-N7Text (Submit-N7Form $test.page $values $a) 'Đã cập nhật'
        Assert-N7Text (Submit-N7Form $test.page $test.values $b) 'đã thay đổi'
    }
    if ((Get-N7Number "SELECT COUNT(*) FROM HOI_VIEN WHERE ID_MHV=$id AND DiaChi='B'") -ne 1 -or
        (Get-N7Number "SELECT MucGia FROM GOI_TAP WHERE ID_MGT=$plan") -ne 490000) { throw 'Biểu mẫu cũ ghi đè dữ liệu.' }
    Write-Output 'PASS chặn ghi đè hội viên và gói tập'

    $loginName='member'+$id
    $secret=[guid]::NewGuid().ToString('N')
    $memberSession=New-Object Microsoft.PowerShell.Commands.WebRequestSession
    Assert-N7Text (Submit-N7Form "TaiKhoanHoiVien.aspx?id=$id" @{Username=$loginName;Password=$secret;CreateAccount='Save'}) 'Tài khoản đăng nhập'
    $member=Submit-N7Form 'DangNhap.aspx' @{txtUsername=$loginName;txtPassword=$secret;btnLogin='Login'} $null $memberSession
    Assert-N7Text $member 'N7 Tester'
    Write-Output 'PASS cấp tài khoản và đăng nhập hội viên'

    Assert-N7Text (Submit-N7Form 'Caidathethong.aspx' @{'ctl00$Body$Save'='Save';TenGym='N7 Test Gym';DiaChi='Ha Noi';DienThoai='0900000000';Email='qa@example.com';GioMo='05:00';GioDong='22:00';SoNgayNhac=40}) 'Đã lưu cài đặt'
    Assert-N7Text (Submit-N7Form 'CaTap.aspx' @{action='save';plan=$plan;name='N7 Group';capacity=2}) 'Tạo ca tập thành công'
    $ca=Get-N7Number "SELECT ID_CTG FROM CHI_TIET_DANG_KI WHERE ID_MGT=$plan"
    $sale=@{'ctl00$Body$Confirm'='Confirm';member=$id;plan=$ca;amount=490000;method='CASH';received='yes'}
    Assert-N7Text (Submit-N7Form 'WebForm1.aspx' $sale) 'Đã kích hoạt gói'
    $pkg=Get-N7Page 'GoiTapHoiVien.aspx' $memberSession
    Assert-N7Text $pkg 'N7 Test Gym'
    Assert-N7Text $pkg '10 lượt'
    Assert-N7Text (Get-N7Page 'ThongBao.aspx') "N7 Tester · HV$id"
    Assert-N7Text (Get-N7Page 'WebForm1.aspx') 'Hết hạn trong 40 ngày'
    Assert-N7Text (Get-N7Page 'BaoCao.aspx?kind=6') 'Trong 40 ngày'
    Assert-N7Text (Get-N7Page 'NhatKy.aspx') 'Thu tiền gói tập'
    Write-Output 'PASS liên kết thu phí, cấu hình, nhật ký và nhắc hạn 40 ngày'

    # Chuyển kỳ vừa tạo về quá khứ để thử gia hạn cùng ca, không sửa đồng hồ hệ thống.
    $q.CommandText="DECLARE @now date=GETDATE();
        UPDATE LK_DANG_KY SET NgayKichHoat=DATEADD(month,-2,@now),NgayHetHan=DATEADD(month,-1,@now) WHERE ID_MHV=$id;
        UPDATE PHIEU_THU_GOI SET NgayThu=DATEADD(month,-2,@now),NgayKichHoat=DATEADD(month,-2,@now),NgayHetHan=DATEADD(month,-1,@now) WHERE ID_MHV=$id;
        UPDATE LICH_SU_DANG_KY SET NgayKichHoat=DATEADD(month,-2,@now),NgayHetHan=DATEADD(month,-1,@now) WHERE ID_MHV=$id;"
    [void]$q.ExecuteNonQuery()
    Assert-N7Text (Submit-N7Form 'WebForm1.aspx' $sale) 'Đã kích hoạt gói'
    $report=Get-N7Page 'BaoCao.aspx?kind=6&range=today&q=Tester'
    Assert-N7Text $report 'N7 Tester'
    Assert-N7Text $report '<td>—</td><td>1</td>'
    if ((Get-N7Number "SELECT COUNT(*) FROM LICH_SU_DANG_KY WHERE ID_MHV=$id AND ID_Phieu IS NOT NULL") -ne 2) { throw 'Sai số kỳ kích hoạt.' }
    Write-Output 'PASS gia hạn giữ kỳ trước và không tính hội viên mới'

    $day=(Get-Date).AddDays(2).ToString('yyyy-MM-dd')
    $lesson=@{action='save';group=$ca;coach=1;members=$id;date=$day;from='13:15';to='14:15';note='Test'}
    Assert-N7Text (Submit-N7Form 'LichTap.aspx?mode=new' $lesson) 'Đặt lịch thành công'
    $buoi=Get-N7Number "SELECT ID_Buoi FROM LK_LICH_TAP WHERE ID_CTG=$ca"
    Assert-N7Text (Submit-N7Form "LichTap.aspx?id=$buoi" @{action='cancel'}) 'Hủy buổi tập thành công'
    Assert-N7Text (Submit-N7Form 'LichTap.aspx?mode=new' $lesson) 'Đặt lịch thành công'
    Assert-N7Text (Submit-N7Form 'LichTap.aspx?mode=new' $lesson) 'đã có lịch trùng giờ'
    $lich=Get-N7Page 'LichTapHoiVien.aspx' $memberSession
    if ([regex]::Matches($lich.Content,'13:15 - 14:15').Count -ne 1 -or
        (Get-N7Number "SELECT COUNT(*) FROM LK_LICH_TAP WHERE ID_CTG=$ca AND TinhTrang=N'Đã hủy'") -ne 1) { throw 'Sai lịch sau khi đặt lại.' }
    Write-Output 'PASS đặt lại đúng giờ sau khi hủy, giữ lịch sử và chặn đặt trùng'

    $open=Get-N7Number "SELECT ID_Buoi FROM LK_LICH_TAP WHERE ID_CTG=$ca AND TinhTrang=N'Đã đặt'"
    Assert-N7Text (Get-N7Page 'LichTap.aspx?mode=new') 'Còn 3 lượt PT · Đã đặt 1 · Khả dụng 2'
    Assert-N7Text (Get-N7Page "LichTap.aspx?mode=edit&id=$open") 'Còn 3 lượt PT · Đã đặt 0 · Khả dụng 3'
    $week=Get-N7Page "LichTap.aspx?view=week&day=$day&q=HV$id"
    Assert-N7Text $week 'class="pt-week"'
    Assert-N7Text $week "LichTap.aspx?id=$open"
    $q.CommandText="UPDATE LK_LICH_TAP SET VaoDay=GETDATE() WHERE ID_Buoi=$open"
    [void]$q.ExecuteNonQuery()
    $state=[uri]::EscapeDataString('Đang dạy')
    Assert-N7Text (Get-N7Page "LichTap.aspx?state=$state&q=Tester") "LichTap.aspx?id=$open"
    $period="range=custom&from=$day&to=$day"
    Assert-N7Text (Get-N7Page "BaoCao.aspx?kind=8&$period&q=13:15") '<td>Đang dạy</td>'
    Assert-N7Text (Get-N7Page "BaoCao.aspx?kind=7&$period") 'Buổi hoàn thành theo PT'
    Assert-N7Text (Get-N7Page "BaoCao.aspx?kind=9&$period&q=Tester") '100%'
    $q.CommandText="UPDATE LK_LICH_TAP SET TinhTrang=N'Hoàn thành' WHERE ID_Buoi=$open;
        UPDATE DIEM_DANH_PT SET CoMat=1 WHERE ID_Buoi=$open"
    [void]$q.ExecuteNonQuery()
    Assert-N7Text (Get-N7Page "BaoCao.aspx?kind=9&$period&q=Tester") '<td>2</td><td>1</td><td>50%</td><td>0</td><td>0%</td><td>1</td><td>50%</td>'
    Assert-N7Text (Get-N7Page "BaoCao.aspx?kind=10&$period") '<td>Lượt tập PT</td><td>0</td><td>1</td><td>+1</td><td>—</td>'
    Assert-N7Text (Get-N7Page 'Nhanvien.aspx') 'CaLam.aspx?nv=1'
    Write-Output 'PASS lịch tuần, lượt khả dụng, trạng thái dạy, chuyên cần và so sánh hai kỳ'
} finally { $conn.Dispose() }
