# Windows PowerShell 5.1. Chỉ chạy trong bản giải nén mới, đã chép Tests vào cạnh solution.
param(
    [ValidateSet('(localdb)\MSSQLLocalDB','.\SQLEXPRESS')]
    [string]$Server='(localdb)\MSSQLLocalDB'
)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$root=Split-Path $PSScriptRoot
$web=Join-Path $root 'n7_phonggym'
$config=Join-Path $web 'Database.local.config'
if((Test-Path -LiteralPath $config) -or (Test-Path -LiteralPath (Join-Path $web 'Connections.local.config'))){
    throw 'Cần bản giải nén mới chưa có cấu hình riêng.'
}
$sqlFiles=@(Get-ChildItem $root -File -Filter *.sql)
if($sqlFiles.Count -ne 1 -or $sqlFiles[0].FullName -ne (Join-Path $root 'n7_phonggym.sql')){
    throw 'Gói cài phải chứa duy nhất n7_phonggym.sql ở thư mục gốc.'
}
$vswhere=Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$msbuild=& $vswhere -latest -products * -requires Microsoft.Component.MSBuild -find 'MSBuild\Current\Bin\MSBuild.exe' | Select-Object -First 1
$sln=Join-Path $root 'n7_phonggym.sln'
& $msbuild $sln /t:Restore /p:RestorePackagesConfig=true /v:minimal
if($LASTEXITCODE){throw 'NuGet restore thất bại.'}
& $msbuild $sln /t:Rebuild /v:minimal
if($LASTEXITCODE){throw 'Build thất bại.'}
if((Get-FileHash $config).Hash -ne (Get-FileHash "$web\Connections.example.config").Hash){
    throw 'Build chưa tạo đúng tệp kết nối.'
}

$db='N7_Test_'+[guid]::NewGuid().ToString('N')
$xml=[xml][IO.File]::ReadAllText($config)
$item=$xml.appSettings.add | Where-Object key -eq 'GymDatabase'
$builder=[Data.SqlClient.SqlConnectionStringBuilder]::new($item.value)
$builder['Data Source']=$Server
$builder['Initial Catalog']=$db
$item.value=$builder.ConnectionString
$xml.Save($config)
$hash=(Get-FileHash $config).Hash
& $msbuild $sln /t:Rebuild /v:minimal
if($LASTEXITCODE -or (Get-FileHash $config).Hash -ne $hash){throw 'Rebuild không giữ cấu hình riêng.'}
Write-Output 'PASS restore, build, cấu hình mặc định và cấu hình riêng'

# Chỉ đổi đích trong bộ nhớ. Tạo CSDL có tên ngẫu nhiên và chỉ dọn CSDL vừa tạo.
$sql=[IO.File]::ReadAllText($sqlFiles[0].FullName).Replace('n7_phongGym',$db)
if(!$sql.Contains("USE [$db];")){throw 'Sai đích cài thử.'}
$conn=[Data.SqlClient.SqlConnection]::new("Server=$Server;Database=master;Integrated Security=True;Pooling=False")
$created=$false
$iis=$null
try{
    $conn.Open()
    $cmd=$conn.CreateCommand()
    $cmd.CommandText="SELECT DB_ID(N'$db')"
    if($cmd.ExecuteScalar() -isnot [DBNull]){throw 'Tên CSDL thử đã tồn tại.'}
    $created=$true
    foreach($round in 1,2){
        $results=[Data.DataSet]::new()
        foreach($batch in ($sql -split '(?im)^\s*GO\s*$')){
            if(!$batch.Trim()){continue}
            $cmd.CommandText=$batch
            [void][Data.SqlClient.SqlDataAdapter]::new($cmd).Fill($results)
        }
        if($conn.Database -ne $db -or $results.Tables[$results.Tables.Count-1].Rows[0][0] -ne 'SẴN SÀNG theo các kiểm tra trên'){
            throw "Cài SQL lần $round chưa đạt."
        }
        if($round -eq 1){
            $code=$results.Tables[0].Rows[0][1]
            if($code -cnotmatch '^[0-9A-F]{32}$'){throw 'Thiếu mã ban đầu.'}
            $admin=[pscredential]::new('admin',(ConvertTo-SecureString $code -AsPlainText -Force))
        }elseif($results.Tables[0].Columns.Contains('Tên đăng nhập')){
            throw 'Chạy lại đã cấp lại mã.'
        }
        Write-Output "PASS chạy SQL lần $round"
    }
    $port=Get-Random -Minimum 20000 -Maximum 40000
    $url="http://localhost:$port"
    $iis=Start-Process -FilePath "$env:ProgramFiles\IIS Express\iisexpress.exe" -ArgumentList @("/path:""$web""","/port:$port","/systray:false") -WindowStyle Hidden -PassThru
    for($i=0;$i -lt 20;$i++){
        if($iis.HasExited){throw 'IIS Express không khởi động.'}
        try{$landing=Invoke-WebRequest "$url/" -UseBasicParsing; break}
        catch{if($_.Exception.Response -or $i -eq 19){throw}; Start-Sleep -Milliseconds 500}
    }
    if($landing.Content -notmatch 'txtUsername' -or $landing.Content -match 'alert-danger'){throw 'Trang mặc định lỗi.'}
    if(!$landing.Content.Contains('Chay-N7.cmd')){throw 'Thiếu hướng dẫn tài khoản khởi tạo.'}
    & "$PSScriptRoot\Test-Admin.ps1" -Server $Server -Database $db -Url $url -Admin $admin -TestFlows
}finally{
    if($iis -and !$iis.HasExited){$iis.Kill(); $iis.WaitForExit()}
    if($created){
        $conn.ChangeDatabase('master')
        $cmd.CommandText="IF DB_ID(N'$db') IS NOT NULL DROP DATABASE [$db]"
        [void]$cmd.ExecuteNonQuery()
    }
    $conn.Dispose()
}
& "$PSScriptRoot\Test-Launcher.ps1" -Server $Server
