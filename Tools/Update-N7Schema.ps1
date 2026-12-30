# Bổ sung cấu trúc nhân sự và lịch PT cho bản xuất N7 hiện có.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][System.Data.SqlClient.SqlConnection]$Connection,
    [switch]$Rehearse,
    [switch]$Apply
)

$ErrorActionPreference='Stop'
$db=$Connection.Database
if ($db -notmatch '^(n7_phongGym|N7_Test_[a-f0-9]{32})$') {
    throw 'Chỉ hỗ trợ CSDL N7 đã chọn trong cấu hình.'
}

# Không suy ra số lượt PT còn lại từ tổng lượt tập. CaTap.aspx sẽ đối soát.
# Tài khoản nhân viên cũ chưa có phân hệ phải được quản trị viên cấp quyền.
$columns = [ordered]@{
    'TAI_KHOAN.PhanHe' = 'varchar(15) NULL'
    'TAI_KHOAN.PhienBan' = 'rowversion NOT NULL'
    'NHAN_VIEN.DangLam' = 'bit NOT NULL DEFAULT (1)'
    'NHAN_VIEN.PhienBan' = 'rowversion NOT NULL'
    'CHI_TIET_DANG_KI.MoDangKy' = 'bit NOT NULL DEFAULT (1)'
    'CHI_TIET_DANG_KI.PhienBan' = 'rowversion NOT NULL'
    'LK_DANG_KY.LuotPTCon' = 'int NULL CHECK (LuotPTCon >= 0)'
    'LK_LICH_TAP.ID_Buoi' = 'int IDENTITY(1,1) NOT NULL UNIQUE'
    'LK_LICH_TAP.TinhTrang' = "nvarchar(20) NOT NULL DEFAULT (N'Đã đặt')"
    'LK_LICH_TAP.VaoDay' = 'datetime2(0) NULL'
    'LK_LICH_TAP.TienDay' = 'decimal(18,2) NULL'
    'LK_LICH_TAP.HoaHong' = 'decimal(18,2) NULL'
    'LK_LICH_TAP.PhienBan' = 'rowversion NOT NULL'
}
$tables = [ordered]@{
    DIEM_DANH_PT = @'
        ID_Buoi int NOT NULL REFERENCES dbo.LK_LICH_TAP(ID_Buoi),
        ID_MHV int NOT NULL REFERENCES dbo.HOI_VIEN(ID_MHV),
        CoMat bit NULL, PRIMARY KEY(ID_Buoi,ID_MHV)
'@
    SO_TAP_PT = @'
        ID int IDENTITY PRIMARY KEY, ID_MHV int NOT NULL REFERENCES dbo.HOI_VIEN(ID_MHV),
        ID_MNV int NOT NULL REFERENCES dbo.NHAN_VIEN(ID_MNV),
        NgayGhi datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
        CanNang decimal(5,2) NULL, TyLeMo decimal(5,2) NULL, KhoiCo decimal(5,2) NULL,
        GiaoAn nvarchar(1500) NOT NULL, DinhDuong nvarchar(1500) NOT NULL
'@
    CA_LAM = @'
        ID int IDENTITY PRIMARY KEY, ID_MNV int NOT NULL REFERENCES dbo.NHAN_VIEN(ID_MNV),
        BatDau datetime2(0) NOT NULL, KetThuc datetime2(0) NOT NULL,
        GioVao datetime2(0) NULL, GioRa datetime2(0) NULL,
        TienCa decimal(12,2) NOT NULL, Thuong decimal(12,2) NOT NULL,
        Huy bit NOT NULL DEFAULT (0), PhienBan rowversion NOT NULL,
        CHECK (KetThuc>BatDau AND TienCa>=0 AND Thuong>=0)
'@
}

$cmd=$Connection.CreateCommand()
$cmd.CommandTimeout=120
try {
    $cmd.CommandText=@'
SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo') AND name IN
('TAI_KHOAN','NHAN_VIEN','HUAN_LUYEN_VIEN','CHI_TIET_DANG_KI','LK_DANG_KY','LK_LICH_TAP','HOI_VIEN')
AND COL_LENGTH('dbo.CAI_DAT_GYM','MoTa') IS NOT NULL
'@
    if ($cmd.ExecuteScalar() -ne 7) { throw 'Thiếu cấu trúc gốc N7. Kiểm tra lại CSDL đã chọn.' }
    $changes = @()
    foreach ($key in $columns.Keys) {
        $table,$column=$key.Split('.')
        $cmd.CommandText="SELECT COL_LENGTH('dbo.$table','$column')"
        if ($cmd.ExecuteScalar() -is [DBNull]) {
            $changes += "ALTER TABLE dbo.$table ADD $column $($columns[$key])"
            if ($key -eq 'LK_LICH_TAP.TinhTrang') {
                $changes += "UPDATE dbo.LK_LICH_TAP SET TinhTrang=N'Lịch cũ' WHERE NgayTap<CONVERT(date,GETDATE())"
            }
        }
    }
    foreach ($table in $tables.Keys) {
        $cmd.CommandText="SELECT OBJECT_ID('dbo.$table','U')"
        if ($cmd.ExecuteScalar() -is [DBNull]) {
            $changes += "CREATE TABLE dbo.$table ($($tables[$table]))"
        }
    }
    if (!$changes) { return }
    if (!$Rehearse) {
        if (!$Apply -and (Read-Host "Sao lưu và bổ sung cấu trúc nhân sự, lịch PT cho $($Connection.DataSource) / $db? Gõ Y để đồng ý") -ne 'Y') {
            throw 'Đã dừng trước khi cập nhật CSDL.'
        }
        # SQL Server lưu tên tệp tương đối trong thư mục Backup mặc định.
        $backup="N7_before_staff_$(Get-Date -Format yyyyMMdd_HHmmss)_$([guid]::NewGuid().ToString('N')).bak"
        $cmd.CommandText="BACKUP DATABASE [$db] TO DISK=N'$backup' WITH COPY_ONLY, CHECKSUM"
        [void]$cmd.ExecuteNonQuery()
        Write-Host "Bản sao trong thư mục Backup của SQL Server: $backup"
        $cmd.CommandText="RESTORE VERIFYONLY FROM DISK=N'$backup' WITH CHECKSUM"
        [void]$cmd.ExecuteNonQuery()
    }
    $tx=$Connection.BeginTransaction()
    try {
        $cmd.Transaction=$tx
        foreach ($change in $changes) {
            $cmd.CommandText=$change
            [void]$cmd.ExecuteNonQuery()
        }
        $cmd.CommandText=@'
SELECT TOP (0) t.PhanHe,t.PhienBan,n.DangLam,n.PhienBan,h.ID_MNV
FROM dbo.TAI_KHOAN t LEFT JOIN dbo.NHAN_VIEN n ON n.ID_MNV=t.ID_MNV
LEFT JOIN dbo.HUAN_LUYEN_VIEN h ON h.ID_MNV=t.ID_MNV;
SELECT TOP (0) l.ID_Buoi,l.TinhTrang,l.VaoDay,l.TienDay,l.HoaHong,l.PhienBan,a.CoMat,a.ID_MHV
FROM dbo.LK_LICH_TAP l LEFT JOIN dbo.DIEM_DANH_PT a ON a.ID_Buoi=l.ID_Buoi;
SELECT TOP (0) c.MoDangKy,c.PhienBan,d.LuotPTCon FROM dbo.CHI_TIET_DANG_KI c
JOIN dbo.LK_DANG_KY d ON d.ID_CTG=c.ID_CTG;
'@
        [void]$cmd.ExecuteNonQuery()
        if ($Rehearse) { $tx.Rollback(); Write-Host 'Chạy thử thành công, đã hoàn tác.' }
        else { $tx.Commit(); Write-Host 'Đã cập nhật cấu trúc N7.' }
    } finally { $tx.Dispose() }
} finally { $cmd.Dispose() }
