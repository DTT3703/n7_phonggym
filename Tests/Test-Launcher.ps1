# Chạy trong bản thử đã build. Chỉ dùng CSDL có tên ngẫu nhiên, không dùng thông tin thật.
param([ValidateSet('(localdb)\MSSQLLocalDB','.\SQLEXPRESS')][string]$Server)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$root=Split-Path $PSScriptRoot
$start=Join-Path $root 'Tools\Start-N7.ps1'
$cfg=Join-Path $root 'n7_phonggym\Connections.local.config'
if(!(Test-Path "$root\Chay-N7.cmd") -or !(Test-Path $start)){throw 'Thiếu trình khởi chạy.'}
$previous=[IO.File]::ReadAllBytes($cfg)
$db='N7_Test_'+[guid]::NewGuid().ToString('N')
$secret=ConvertTo-SecureString ([guid]::NewGuid().ToString('N')+'!') -AsPlainText -Force
$admin=[pscredential]::new('admin',$secret)
$prompts=[Collections.Generic.Queue[object]]::new()
$prompts.Enqueue('Y')
$prompts.Enqueue($secret)
$prompts.Enqueue($secret)
function Read-Host([string]$Prompt,[switch]$AsSecureString){
    if(!$prompts.Count){throw "Yêu cầu nhập ngoài dự kiến $Prompt"}
    $answer=$prompts.Dequeue()
    if([bool]$AsSecureString -ne ($answer -is [securestring])){throw 'Sai kiểu câu hỏi.'}
    return $answer
}
$conn=[Data.SqlClient.SqlConnection]::new("Server=$Server;Database=master;Integrated Security=True;Pooling=False")
$clean=$false
try{
    $conn.Open()
    $cmd=$conn.CreateCommand()
    $cmd.CommandText="SELECT DB_ID(N'$db')"
    if($cmd.ExecuteScalar() -isnot [DBNull]){throw 'Tên thử đã tồn tại.'}
    $clean=$true
    $xml=[xml][IO.File]::ReadAllText("$root\n7_phonggym\Connections.example.config")
    foreach($item in $xml.connectionStrings.add){
        $b=[Data.SqlClient.SqlConnectionStringBuilder]::new($item.connectionString)
        $b['Initial Catalog']=$db
        $b['Data Source']=$Server
        $item.connectionString=$b.ConnectionString
    }
    $xml.Save($cfg)
    foreach($round in 1,2){
        $site=& $start -NoBrowser
        try{
            if($prompts.Count){throw 'Thiếu bước đặt mật khẩu.'}
            $login=Invoke-WebRequest "$($site.Url)/DangNhap.aspx" -UseBasicParsing
            if($login.Content.Contains('Chay-N7.cmd')){throw 'Tài khoản vẫn dùng mã khởi tạo.'}
            & "$PSScriptRoot\Test-Admin.ps1" -Server $Server -Database $db -Url $site.Url -Admin $admin
            Write-Host "PASS launcher $round, đăng nhập cùng mật khẩu"
        }finally{
            if($site.Process -and !$site.Process.HasExited){$site.Process.Kill();$site.Process.WaitForExit()}
        }
    }
}finally{
    [IO.File]::WriteAllBytes($cfg,$previous)
    if($clean){
        $cmd.CommandText="IF DB_ID(N'$db') IS NOT NULL DROP DATABASE [$db]"
        [void]$cmd.ExecuteNonQuery()
    }
    $conn.Dispose()
}
