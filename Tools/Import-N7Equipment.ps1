# Chạy một lần sau khi nhập CSDL N7 nếu cần dữ liệu thiết bị mẫu.
# Bỏ qua mã đã có để giữ lại thông tin và ảnh do người dùng chỉnh sửa.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$web = Join-Path (Split-Path $PSScriptRoot) 'n7_phonggym'
$config = [xml][IO.File]::ReadAllText((Join-Path $web 'Database.local.config'))
$entry = $config.appSettings.add | Where-Object key -eq 'GymDatabase'
$settings = [Data.SqlClient.SqlConnectionStringBuilder]::new($entry.value)
if ($settings.InitialCatalog -ne 'n7_phongGym' -or !$settings.IntegratedSecurity -or
    $settings.DataSource -notmatch '^(\.|localhost|127\.0\.0\.1)(\\[a-zA-Z0-9_]+)?$' -or
    $settings.AttachDBFilename -or $settings.FailoverPartner) {
    throw 'Chỉ nhập thiết bị mẫu vào n7_phongGym trên SQL Server cục bộ bằng tài khoản Windows.'
}

$devices = @'
MaTB,TenTB,LoaiTB,ViTri,GiaMua,Anh
TB-001,Tạ đơn tháo lắp,Tạ tự do,Khu tạ đơn,450000,tb-ta-don-dieu-chinh.jpg
TB-002,Cặp tạ tay bọc cao su,Tạ tự do,Khu thể lực,220000,tb-ta-tay-do.jpg
TB-003,Bộ tạ đòn thẳng,Tạ tự do,Khu tạ đòn,1800000,tb-ta-don-thang.jpg
TB-004,Đòn tạ cong EZ,Thanh đòn,Khu tạ đòn,750000,tb-don-ta-ez.jpg
TB-005,Đòn tập tay sau,Thanh đòn,Khu tạ đòn,650000,tb-don-tap-tay-sau.jpg
TB-006,Tạ bình vôi 8 kg,Tạ tự do,Khu thể lực,480000,tb-ta-binh-voi.jpg
TB-007,Giá để bánh tạ,Giá đỡ,Khu tạ đòn,2300000,tb-gia-banh-ta.jpg
TB-008,Đòn tạ lục giác,Thanh đòn,Khu deadlift,2150000,tb-don-luc-giac.jpg
TB-009,Ghế tập tạ điều chỉnh,Ghế tập,Khu tạ đơn,2800000,tb-ghe-tap-ta.jpg
TB-010,Bộ dây kháng lực có tay cầm,Dây tập,Khu thể lực,350000,tb-day-khang-luc.jpg
TB-011,Dây nhảy tay cầm xốp,Cardio,Khu khởi động,120000,tb-day-nhay.jpg
TB-012,Thảm tập yoga,Yoga,Phòng yoga,380000,tb-tham-yoga.jpg
TB-013,Vòng treo thể dục bằng gỗ,Thể dục dụng cụ,Khu xà,620000,tb-vong-treo.jpg
TB-014,Bao cát đấm bốc treo xích,Boxing,Khu boxing,1650000,tb-bao-cat.jpg
TB-015,Bộ bóng tạ 7 kg và 9 kg,Bóng tập,Khu thể lực,1350000,tb-bong-ta.jpg
TB-016,Máy đạp đùi,Máy tập chân,Khu tập chân,28500000,tb-may-dap-dui.jpg
'@ | ConvertFrom-Csv

# Lưu PNG vào HinhAnh theo định dạng của AdminInput.ImageFile.
function Read-N7DevicePhoto([string]$Name) {
    $image = [Drawing.Image]::FromFile((Join-Path $web "anh\$Name"))
    $stream = [IO.MemoryStream]::new()
    try {
        $image.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
        return ,$stream.ToArray()
    } finally {
        $image.Dispose()
        $stream.Dispose()
    }
}

$db = [Data.SqlClient.SqlConnection]::new($settings.ConnectionString)
try {
    $db.Open()
    $tx = $db.BeginTransaction()
    $cmd = $db.CreateCommand()
    $cmd.Transaction = $tx
    $cmd.CommandText = @'
INSERT dbo.THIET_BI (MaTB,TenTB,LoaiTB,NgayMua,GiaMua,ViTri,TinhTrang,HinhAnh,GhiChu)
SELECT @code,@name,@type,CONVERT(date,'20250115',112),@price,@place,N'Đang hoạt động',@photo,
       N'Thiết bị mẫu. Ngày mua, giá mua và vị trí chỉ dùng để minh họa.'
WHERE NOT EXISTS (SELECT 1 FROM dbo.THIET_BI WITH (UPDLOCK,HOLDLOCK) WHERE MaTB=@code);
'@
    $added = 0
    foreach ($item in $devices) {
        $cmd.Parameters.Clear()
        $cmd.Parameters.Add('@code',[Data.SqlDbType]::NVarChar,30).Value = $item.MaTB
        $cmd.Parameters.Add('@name',[Data.SqlDbType]::NVarChar,100).Value = $item.TenTB
        $cmd.Parameters.Add('@type',[Data.SqlDbType]::NVarChar,80).Value = $item.LoaiTB
        $cmd.Parameters.Add('@place',[Data.SqlDbType]::NVarChar,100).Value = $item.ViTri
        $cmd.Parameters.Add('@price',[Data.SqlDbType]::Decimal).Value = [decimal]$item.GiaMua
        $cmd.Parameters.Add('@photo',[Data.SqlDbType]::VarBinary,-1).Value = Read-N7DevicePhoto $item.Anh
        $added += $cmd.ExecuteNonQuery()
    }
    $tx.Commit()
    Write-Host "Đã thêm $added thiết bị vào $($db.DataSource) / $($db.Database)."
} finally {
    if ($cmd) { $cmd.Dispose() }
    if ($tx) { $tx.Dispose() }
    $db.Dispose()
}
