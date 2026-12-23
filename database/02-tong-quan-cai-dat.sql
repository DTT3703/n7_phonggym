-- Chạy trên database của GymConnectionString. Có thể chạy lại mà không mất dữ liệu.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.CAI_DAT_GYM', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CAI_DAT_GYM (
        ID tinyint NOT NULL PRIMARY KEY CHECK (ID = 1),
        TenGym nvarchar(100) NOT NULL,
        DienThoai nvarchar(25) NOT NULL DEFAULT '',
        Email nvarchar(150) NOT NULL DEFAULT '',
        DiaChi nvarchar(255) NOT NULL DEFAULT '',
        GioMo time(0) NOT NULL DEFAULT '05:30',
        GioDong time(0) NOT NULL DEFAULT '21:30',
        SoNgayNhac int NOT NULL DEFAULT 7 CHECK (SoNgayNhac BETWEEN 1 AND 60),
        NgayNghi nvarchar(max) NOT NULL DEFAULT '[]',
        Logo varbinary(max) NULL,
        AnhQR varbinary(max) NULL,
        NganHang nvarchar(100) NOT NULL DEFAULT '',
        SoTaiKhoan nvarchar(30) NOT NULL DEFAULT '',
        ChuTaiKhoan nvarchar(100) NOT NULL DEFAULT '',
        PhienBan rowversion
    );
    INSERT dbo.CAI_DAT_GYM (ID, TenGym) VALUES (1, N'N7 Fitness');
END;

IF OBJECT_ID(N'dbo.PHIEU_THU_GOI', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PHIEU_THU_GOI (
        ID bigint IDENTITY PRIMARY KEY,
        MaYeuCau uniqueidentifier NOT NULL UNIQUE,
        ID_MHV int NOT NULL,
        ID_CTG int NOT NULL,
        ID_TK int NOT NULL REFERENCES dbo.TAI_KHOAN(ID_TK),
        TenGoi nvarchar(100) NOT NULL,
        NgayKichHoat date NOT NULL,
        NgayHetHan date NOT NULL,
        NgayThu datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
        SoTien decimal(12,2) NOT NULL CHECK (SoTien >= 0),
        HinhThuc varchar(4) NOT NULL CHECK (HinhThuc IN ('CASH','QR')),
        FOREIGN KEY (ID_MHV, ID_CTG) REFERENCES dbo.LK_DANG_KY(ID_MHV, ID_CTG)
    );
    CREATE INDEX IX_PhieuThu_Ngay ON dbo.PHIEU_THU_GOI(NgayThu) INCLUDE (SoTien, HinhThuc);
END;
COMMIT;
GO
