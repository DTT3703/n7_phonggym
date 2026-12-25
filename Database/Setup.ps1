# Chỉ chạy khi mở Setup_Database.cmd. Dùng Windows Authentication.
$ErrorActionPreference='Stop'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
$server='.\SQLEXPRESS'
$db='n7_phongGym'
function Read-N7Setting($label,$default){
    $answer=(Read-Host "$label [$default]").Trim()
    if($answer){return $answer}
    return $default
}
function Confirm-N7Action($label){
    Write-Host "$label | Máy chủ $server | CSDL $db" -ForegroundColor Yellow
    return (Read-Host 'Nhập CO để xác nhận, Enter để bỏ qua') -eq 'CO'
}
function Invoke-N7Sql([string]$catalog,[string[]]$Options){
    & sqlcmd.exe -S $server -E -b -I -l 10 -d $catalog @Options
    if($LASTEXITCODE -ne 0){throw 'SQL Server báo lỗi. Dừng thao tác, xem thông báo ở trên.'}
}
Push-Location $PSScriptRoot
try{
    :menu while($true){
        Write-Host @"

N7 · Cài đặt SQL Server bằng Windows Authentication
1. Kiểm tra SQL Server và kết nối
2. Cài đặt CSDL mới
3. Cập nhật Admin trên CSDL đã sao lưu
4. Kiểm tra cấu trúc CSDL
5. Nạp mẫu trên CSDL demo riêng
6. Thoát
"@
        $option=Read-Host 'Chọn 1 đến 6'
        if($option -eq '6'){break}
        if($option -notin '1','2','3','4','5'){continue}
        try{
            if(!(Get-Command sqlcmd.exe -ErrorAction SilentlyContinue)){
                throw 'Chưa tìm thấy sqlcmd.exe. Mở README_SQL.md và làm theo mục SSMS.'
            }
            $server=Read-N7Setting 'SQL Server' $server
            if($option -eq '5' -and $db -notmatch '^N7_Demo(_.+)?$'){$db='N7_Demo'}
            $db=Read-N7Setting 'Tên CSDL' $db
            if($server -notmatch '^[a-zA-Z0-9.()_\\][a-zA-Z0-9.()_\\,-]*$' -or $db -notmatch '^[A-Za-z0-9_]{1,100}$'){
                throw 'Tên đích không hợp lệ. Xem ví dụ trong README_SQL.md.'
            }
            Write-Host "Đích đã chọn  $server / $db"
            switch($option){
                '1' {
                    Invoke-N7Sql master @('-Q',"SET NOCOUNT ON;SELECT @@SERVERNAME AS [Máy chủ], DB_ID(N'$db') AS [ID CSDL];")
                    Invoke-N7Sql $db @('-Q','SET NOCOUNT ON; SELECT DB_NAME() AS [CSDL đã mở];')
                }
                '2' {
                    if(!(Confirm-N7Action 'Tạo CSDL mới')){continue menu}
                    Invoke-N7Sql master @('-v',"N7Database=$db",'-i','01_Install_New.sql')
                    if(Confirm-N7Action 'Tạo tài khoản Admin đầu tiên'){
                        $login=Read-Host 'Tên đăng nhập Admin'
                        & .\New-Admin.ps1 -Server $server -Database $db -Login $login -Confirm:$false
                    }
                }
                '3' {
                    if(!(Confirm-N7Action 'Đã sao lưu. Chạy cập nhật Admin')){continue menu}
                    Invoke-N7Sql $db @('-i','02_Update_Admin.sql')
                }
                '4' {Invoke-N7Sql $db @('-i','04_Check_Database.sql')}
                '5' {
                    if($db -notmatch '^N7_Demo(_.+)?$'){throw 'Chỉ nạp vào N7_Demo hoặc N7_Demo_<tên> đã cài mới.'}
                    if(!(Confirm-N7Action 'Thêm dữ liệu demo')){continue menu}
                    Invoke-N7Sql $db @('-i','03_Demo_Data.sql')
                }
            }
            if($option -in '1','2','3' -and (Confirm-N7Action 'Tạo cấu hình web cục bộ nếu chưa có')){
                & .\Set-Connection.ps1 -Server $server -Database $db
            }
        }catch{Write-Host $_.Exception.Message -ForegroundColor Red}
    }
}finally{Pop-Location}
