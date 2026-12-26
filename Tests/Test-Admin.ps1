# Chạy sau cài đặt hoặc sau từng lần nâng cấp trên bản thử riêng.
# Nếu cung cấp Url, dùng IIS Express cục bộ trỏ đúng CSDL thử. Đăng nhập có thể ghi nhật ký.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][ValidatePattern('^N7_(Demo|New|Upgrade|Test|Preflight)(_[a-zA-Z0-9_]+)?$')][string]$Database,
    [ValidatePattern('^https?://(localhost|127\.0\.0\.1):[0-9]+/?$')][string]$Url,
    [PSCredential]$Admin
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
    $q.CommandText='DECLARE @tbl sysname,@ref sysname,@sql nvarchar(max);'+($blocks -join ' ')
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
       'QuanLyHoiVien','GoiTap','LichTap','Nhanvien'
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
