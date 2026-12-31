# Windows PowerShell 5.1. Chạy trên máy phát triển bằng tài khoản Windows hiện tại.
[CmdletBinding()]
param([switch]$NoBrowser)

$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$web=Join-Path $root 'n7_phonggym'
$config=Join-Path $web 'Database.local.config'
$legacyConfig=Join-Path $web 'Connections.local.config'
$example=Join-Path $web 'Connections.example.config'
$iisExe="$env:ProgramFiles\IIS Express\iisexpress.exe"
$vswhere=Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if(!(Test-Path $vswhere) -or !(Test-Path $iisExe)){
    throw 'Cần Visual Studio 2022 với ASP.NET and web development, .NET Framework 4.7.2 Developer Pack và IIS Express.'
}
$msbuild=& $vswhere -latest -products * -requires Microsoft.Component.MSBuild Microsoft.VisualStudio.Component.Web -find 'MSBuild\Current\Bin\MSBuild.exe' | Select-Object -First 1
if(!$msbuild){throw 'Hãy cài thêm ASP.NET and web development trong Visual Studio Installer.'}
$sln=Join-Path $root 'n7_phonggym.sln'
& $msbuild $sln /t:Restore /p:RestorePackagesConfig=true /v:quiet | Out-Host
if($LASTEXITCODE){throw 'Không khôi phục được gói NuGet. Kiểm tra mạng và nguồn NuGet.'}
& $msbuild $sln /t:Build /v:quiet | Out-Host
if($LASTEXITCODE){throw 'Build thất bại. Xem thông báo MSBuild ở trên.'}

# Đọc cùng cấu hình với website. Giữ nguyên đích đã cấu hình trên máy cũ.
$hasCurrentConfig=Test-Path -LiteralPath $config
if($hasCurrentConfig){
    $xml=[xml][IO.File]::ReadAllText($config)
    $entry=@($xml.appSettings.add | Where-Object key -eq 'GymDatabase')
    if($entry.Count -ne 1){throw 'Thiếu hoặc trùng GymDatabase trong Database.local.config.'}
    $connectionString=$entry[0].value
}else{
    $legacyXml=[xml][IO.File]::ReadAllText($legacyConfig)
    $entry=@($legacyXml.connectionStrings.add | Where-Object name -eq 'GymConnectionString')
    if($entry.Count -ne 1){throw 'Thiếu hoặc trùng GymConnectionString trong Connections.local.config.'}
    $connectionString=$entry[0].connectionString
}
$setting=[Data.SqlClient.SqlConnectionStringBuilder]::new($connectionString)
if(!$setting.IntegratedSecurity -or $setting.AttachDBFilename -or $setting.FailoverPartner){
    throw 'Trình khởi chạy chỉ hỗ trợ SQL cục bộ với Windows Authentication. Dùng Visual Studio cho cấu hình riêng.'
}
$server=$setting.DataSource
$db=$setting.InitialCatalog
if($db -notmatch '^n7_phongGym$|^N7_Test_[a-f0-9]{32}$' -or
   $server -notmatch '^(?:(?:\.|localhost|127\.0\.0\.1)(?:\\[a-z0-9_]+)?|\(localdb\)\\MSSQLLocalDB)$'){
    throw 'Cấu hình riêng. Hãy kiểm tra đích SQL và chạy bằng Visual Studio theo README.'
}

function Open-N7Server([string]$name){
    $cn=[Data.SqlClient.SqlConnection]::new("Server=$name;Database=master;Integrated Security=True;Connect Timeout=8;Pooling=False")
    try{$cn.Open();return $cn}catch [Data.SqlClient.SqlException]{$cn.Dispose();return $null}
}
$conn=Open-N7Server $server
if(!$conn -and $hasCurrentConfig -and (Get-FileHash $config).Hash -eq (Get-FileHash $example).Hash){
    foreach($candidate in '.','(localdb)\MSSQLLocalDB'){
        $conn=Open-N7Server $candidate
        if(!$conn){continue}
        if((Read-Host "Không mở được $server. Dùng $candidate cho bản này? Gõ Y để đồng ý") -ne 'Y'){
            $conn.Dispose()
            throw 'Đã dừng. Hãy kiểm tra SQL Server và Database.local.config.'
        }
        $server=$candidate
        $setting['Data Source']=$server
        $entry[0].value=$setting.ConnectionString
        $xml.Save($config)
        break
    }
}
if(!$conn){throw "Không kết nối được $server. Kiểm tra dịch vụ SQL Server hoặc cài SQL Server Express / LocalDB."}

function Set-N7InitialPassword($command){
    # Chỉ chủ CSDL mới có thể thay mã khởi tạo, không đặt lại mật khẩu đã chọn.
    $eligible="TenDangNhap=N'admin' AND VaiTro=N'Admin' AND TrangThai=1 AND MatKhau LIKE N'N7`$INIT`$%' AND IS_MEMBER('db_owner')=1"
    $command.CommandText="SELECT COUNT(*) FROM dbo.TAI_KHOAN WHERE $eligible"
    if($command.ExecuteScalar() -ne 1){return}
    Write-Host 'Tài khoản admin vẫn dùng mã cài đặt. Đặt mật khẩu riêng từ 8 đến 128 ký tự.'
    do{
        $first=Read-Host 'Mật khẩu admin' -AsSecureString
        $second=Read-Host 'Nhập lại mật khẩu' -AsSecureString
        $password=[Net.NetworkCredential]::new('admin',$first).Password
        $match=[string]::Equals($password,[Net.NetworkCredential]::new('admin',$second).Password,[StringComparison]::Ordinal)
        $valid=$match -and $password.Length -ge 8 -and $password.Length -le 128 -and ![string]::IsNullOrWhiteSpace($password)
        if(!$valid){Write-Host 'Mật khẩu không hợp lệ hoặc không khớp. Vui lòng nhập lại.'}
    }until($valid)
    # Dùng đúng hàm băm mật khẩu của website vừa build.
    $assembly=[Reflection.Assembly]::LoadFrom("$web\bin\n7_phonggym.dll")
    $hash=$assembly.GetType('n7_phonggym.AdminPassword').GetMethod('Hash').Invoke($null,@($password))
    $command.CommandText="UPDATE dbo.TAI_KHOAN SET MatKhau=@hash WHERE $eligible; SELECT @@ROWCOUNT;"
    $command.Parameters.Add('@hash',[Data.SqlDbType]::NVarChar,128).Value=$hash
    if($command.ExecuteScalar() -ne 1){throw 'Tài khoản đã thay đổi. Vui lòng chạy lại.'}
    Write-Host 'Đã đặt mật khẩu admin. Mã cài đặt không còn hiệu lực.'
}

try{
    Write-Host "Máy chủ $server | CSDL $db"
    $cmd=$conn.CreateCommand()
    $cmd.CommandTimeout=120
    $cmd.CommandText="SELECT DB_ID(N'$db')"
    if($cmd.ExecuteScalar() -is [DBNull]){
        if((Read-Host "Chưa có $db trên $server. Tạo CSDL mới với dữ liệu ban đầu của N7? Gõ Y để đồng ý") -ne 'Y'){
            throw 'Đã dừng trước khi tạo CSDL.'
        }
        $sql=[IO.File]::ReadAllText("$root\n7_phonggym.sql").Replace('n7_phongGym',$db)
        foreach($batch in ($sql -split '(?im)^\s*GO\s*$')){
            if(!$batch.Trim()){continue}
            $cmd.CommandText=$batch
            $result=[Data.DataSet]::new()
            [void][Data.SqlClient.SqlDataAdapter]::new($cmd).Fill($result)
        }
        if($conn.Database -ne $db -or $result.Tables[$result.Tables.Count-1].Rows[0][0] -ne 'SẴN SÀNG theo các kiểm tra trên'){
            throw 'Cài đặt chưa hoàn tất. Kiểm tra CSDL theo README.'
        }
    }
    $conn.ChangeDatabase($db)
    $cmd.CommandText="SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') AND name IN
        ('TAI_KHOAN','HO_SO_ADMIN','NHAT_KY_ADMIN','THIET_BI','BAO_TRI_THIET_BI','THONG_BAO_DA_DOC')
        AND COL_LENGTH('dbo.CAI_DAT_GYM','MoTa') IS NOT NULL"
    if($cmd.ExecuteScalar() -ne 6){
        throw 'CSDL đã tồn tại nhưng thiếu cấu trúc gốc N7. Kiểm tra đúng máy chủ, tên CSDL và quyền truy cập trước khi tiếp tục.'
    }
    & "$PSScriptRoot\Update-N7Schema.ps1" -Connection $conn
    Set-N7InitialPassword $cmd
}finally{$conn.Dispose()}

$port=Get-Random -Minimum 20000 -Maximum 40000
$url="http://localhost:$port"
$iis=Start-Process -FilePath $iisExe -ArgumentList @("/path:""$web""","/port:$port","/systray:false") -WindowStyle Hidden -PassThru
$keepRunning=$false
try{
    for($i=0;$i -lt 20;$i++){
        if($iis.HasExited){throw 'IIS Express không khởi động. Đóng phiên cũ và thử lại.'}
        try{$page=Invoke-WebRequest "$url/DangNhap.aspx" -UseBasicParsing -TimeoutSec 60;break}
        catch{if($_.Exception.Response -or $i -eq 19){throw};Start-Sleep -Milliseconds 500}
    }
    if($iis.HasExited -or $page.Content -notmatch 'txtUsername' -or $page.Content -match 'alert-danger'){
        throw 'Trang đăng nhập chưa sẵn sàng. Kiểm tra kết nối và CSDL theo README.'
    }
    if($NoBrowser){
        $keepRunning=$true
        return [pscustomobject]@{Url=$url;Process=$iis}
    }
    Write-Host "N7 đang chạy tại $url"
    Start-Process "$url/DangNhap.aspx"
    [void](Read-Host 'Giữ cửa sổ này khi sử dụng. Nhấn Enter để dừng N7')
}finally{
    if(!$keepRunning -and !$iis.HasExited){$iis.Kill();$iis.WaitForExit()}
}
