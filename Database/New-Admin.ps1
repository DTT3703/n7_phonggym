# Chỉ cấp tài khoản đầu tiên, không đổi hoặc mở khóa tài khoản có sẵn.
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9_]{1,100}$')][string]$Database,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9._-]{3,50}$')][string]$Login,
    [Security.SecureString]$Secret
)
$ErrorActionPreference='Stop'
if(!$PSCmdlet.ShouldProcess("$Server / $Database / $Login",'Tạo Admin đầu tiên')){return}
if(!$Secret){
    $Secret=Read-Host 'Mật khẩu riêng, từ 12 đến 128 ký tự' -AsSecureString
    $again=Read-Host 'Nhập lại mật khẩu' -AsSecureString
    if([Net.NetworkCredential]::new('',$Secret).Password -cne [Net.NetworkCredential]::new('',$again).Password){
        throw 'Mật khẩu nhập lại chưa khớp.'
    }
}
if($Secret.Length -lt 12 -or $Secret.Length -gt 128){throw 'Mật khẩu cần 12–128 ký tự.'}
$plain=[Net.NetworkCredential]::new('',$Secret).Password
if([string]::IsNullOrWhiteSpace($plain)){throw 'Mật khẩu trống.'}
# Cùng định dạng AdminPassword trong AdminPage.cs. Không in hay lưu chuỗi gốc.
$kdf=[Security.Cryptography.Rfc2898DeriveBytes]::new($plain,16,600000,[Security.Cryptography.HashAlgorithmName]::SHA256)
$plain=$null
try{
    $hash='N7$PBKDF2-SHA256$600000$'+[Convert]::ToBase64String($kdf.Salt)+'$'+[Convert]::ToBase64String($kdf.GetBytes(32))
}finally{$kdf.Dispose()}
$builder=New-Object System.Data.SqlClient.SqlConnectionStringBuilder
$builder['Data Source']=$Server
$builder['Initial Catalog']=$Database
$builder['Integrated Security']=$true
$conn=[Data.SqlClient.SqlConnection]::new($builder.ConnectionString)
try{
    $conn.Open()
    $cmd=$conn.CreateCommand()
    $cmd.CommandText=@"
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
IF DB_NAME()<>@db OR DB_ID()<=4 OR OBJECT_ID('dbo.HO_SO_ADMIN','U') IS NULL
    THROW 51040,N'Sai đích hoặc thiếu cấu trúc Admin.',1;
BEGIN TRANSACTION;
IF EXISTS(SELECT 1 FROM dbo.TAI_KHOAN WITH (UPDLOCK,HOLDLOCK) WHERE VaiTro=N'Admin' OR TenDangNhap=@login)
    THROW 51041,N'Đã có Admin hoặc tên này đã được dùng. Không thay đổi tài khoản.',1;
INSERT dbo.TAI_KHOAN(TenDangNhap,MatKhau,VaiTro,TrangThai) VALUES(@login,@hash,N'Admin',1);
COMMIT;
"@
    [void]$cmd.Parameters.AddWithValue('@db',$Database)
    [void]$cmd.Parameters.AddWithValue('@login',$Login)
    [void]$cmd.Parameters.AddWithValue('@hash',$hash)
    [void]$cmd.ExecuteNonQuery()
    Write-Host 'Đã tạo Admin đầu tiên.'
}finally{$conn.Dispose()}
