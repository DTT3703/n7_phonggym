# Tạo cấu hình Web Forms trên máy này. Chỉ dùng Windows Authentication.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9.()_\\][a-zA-Z0-9.()_\\,-]*$')][string]$Server,
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_]{1,100}$')][string]$Database
)
$ErrorActionPreference='Stop'
$web=Join-Path $PSScriptRoot '..\n7_phonggym'
$target=Join-Path $web 'Connections.local.config'
$builder=New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$builder['Data Source']=$Server
$builder['Initial Catalog']=$Database
$builder['Integrated Security']=$true
if(Test-Path -LiteralPath $target) {
    [xml]$existing=Get-Content -Raw -LiteralPath $target -Encoding UTF8
    foreach($name in 'GymConnectionString','n7_phongGym','n7_phongGymConn','GymDBConnectionString'){
        $key=@($existing.connectionStrings.add | Where-Object name -eq $name)
        if($key.Count -ne 1 -or $key[0].connectionString -ne $builder.ConnectionString) {
            throw "Cấu hình đã có và khác đích. Giữ nguyên $target. Hãy sao lưu và đổi tên tệp cũ trước khi tạo lại."
        }
    }
    Write-Host 'Đã có cấu hình đúng đích. Không ghi lại.'
    return
}
[xml]$xml=Get-Content -LiteralPath (Join-Path $web 'Connections.example.config') -Encoding UTF8 -Raw
foreach($node in $xml.connectionStrings.add){ $node.connectionString=$builder.ConnectionString }
if($PSCmdlet.ShouldProcess("$Server / $Database","Tạo $target")){
    $stream=[IO.File]::Open($target,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
    try { $xml.Save($stream) } finally { $stream.Dispose() }
    Write-Host "Đã tạo $target"
}
