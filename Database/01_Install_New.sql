:ON ERROR EXIT
-- Từ Database, dùng sqlcmd -v N7Database="ten_CSDL" hoặc xem README_SQL.md.
-- Không chứa tài khoản mặc định. Phần DDL nền lấy từ n7_phonggym.sql tại 629286e.
USE [master];
GO
DECLARE @target sysname=N'$(N7Database)';
IF LEN(@target) NOT BETWEEN 1 AND 100 OR @target COLLATE Latin1_General_BIN2 LIKE N'%[^a-zA-Z0-9_]%'
    THROW 51010,N'Tên CSDL chỉ dùng chữ Latin không dấu, số và dấu gạch dưới.',1;
IF DB_ID(@target) IS NOT NULL
    THROW 51011,N'CSDL đã tồn tại. Dừng cài mới. Hãy sao lưu và dùng 02_Update_Admin.sql.',1;
DECLARE @create nvarchar(300)=N'CREATE DATABASE '+QUOTENAME(@target);
EXEC sys.sp_executesql @create;
GO
USE [$(N7Database)];
GO
IF DB_NAME()<>N'$(N7Database)' OR DB_ID()<=4 OR EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
    THROW 51012,N'Sai CSDL hoặc CSDL không trống. Dừng cài đặt.',1;
SET XACT_ABORT ON;
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRANSACTION;
    CREATE TABLE [dbo].[CHI_TIET_DANG_KI](
        [ID_CTG] [int] NOT NULL,
        [ID_MGT] [int] NOT NULL,
        [TenChiTietGoi] [nvarchar](100) NOT NULL,
        [SoLuongHVToiDa] [int] NOT NULL,
        CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED ([ID_CTG] ASC)
    );

    CREATE TABLE [dbo].[GOI_TAP](
        [ID_MGT] [int] NOT NULL,
        [TenGoiTap] [nvarchar](100) NOT NULL,
        [SoThang] [int] NOT NULL,
        [SoLuotPT] [int] NOT NULL,
        [SoLuotTuDo] [int] NOT NULL,
        [MucGia] [decimal](12, 2) NOT NULL,
        [HinhAnh] [nvarchar](255) NULL,
        CONSTRAINT [PK_GOI_TAP] PRIMARY KEY CLUSTERED ([ID_MGT] ASC)
    );

    CREATE TABLE [dbo].[HOI_VIEN](
        [ID_MHV] [int] NOT NULL,
        [HoTen] [nvarchar](100) NOT NULL,
        [NgaySinh] [date] NOT NULL,
        [GioiTinh] [nvarchar](10) NOT NULL,
        [DiaChi] [nvarchar](255) NOT NULL,
        CONSTRAINT [PK_HOI_VIEN] PRIMARY KEY CLUSTERED ([ID_MHV] ASC)
    );

    CREATE TABLE [dbo].[HUAN_LUYEN_VIEN](
        [ID_MNV] [int] NOT NULL,
        [GiaBieuDay] [decimal](12, 2) NOT NULL,
        [HeSoHoaHong] [decimal](5, 2) NOT NULL,
        CONSTRAINT [PK_HUAN_LUYEN_VIEN] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
    );

    CREATE TABLE [dbo].[HuanLuyenVien](
        [ID_MNV] [int] NOT NULL,
        [GiaBieuDay] [decimal](12, 2) NOT NULL,
        [HeSoHoaHong] [decimal](5, 2) NOT NULL,
        CONSTRAINT [PK_HuanLuyenVien] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
    );

    CREATE TABLE [dbo].[LK_DANG_KY](
        [ID_MHV] [int] NOT NULL,
        [ID_CTG] [int] NOT NULL,
        [NgayKichHoat] [date] NOT NULL,
        [NgayHetHan] [date] NOT NULL,
        [SoLuotConLai] [int] NOT NULL,
        [TrangThai] [nvarchar](30) NOT NULL,
        CONSTRAINT [PK_LK_DANG_KY] PRIMARY KEY CLUSTERED ([ID_MHV] ASC, [ID_CTG] ASC)
    );

    CREATE TABLE [dbo].[LK_LICH_TAP](
        [ID_CTG] [int] NOT NULL,
        [ID_MNV] [int] NOT NULL,
        [NgayTap] [date] NOT NULL,
        [KhungGio] [nvarchar](50) NOT NULL,
        [SoLuongHV] [int] NOT NULL,
        [DanhGiaBuoi] [nvarchar](500) NOT NULL,
        CONSTRAINT [PK_LK_LICH_TAP] PRIMARY KEY CLUSTERED ([ID_CTG] ASC, [ID_MNV] ASC, [NgayTap] ASC, [KhungGio] ASC)
    );

    CREATE TABLE [dbo].[NHAN_VIEN](
        [ID_MNV] [int] NOT NULL,
        [HoTen] [nvarchar](100) NOT NULL,
        [NgaySinh] [date] NOT NULL,
        [GioiTinh] [nvarchar](10) NOT NULL,
        [TrinhDo] [nvarchar](100) NOT NULL,
        [ChuyenMon] [nvarchar](100) NOT NULL,
        CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
    );

    CREATE TABLE [dbo].[PT_CHUYEN_GIA](
        [ID_MNV] [int] NOT NULL,
        [PhuCapVIP] [decimal](12, 2) NOT NULL,
        [HeSoKinhNghiem] [decimal](5, 2) NOT NULL,
        CONSTRAINT [PK_PT_CHUYEN_GIA] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
    );

    CREATE TABLE [dbo].[PT_ChuyenGia](
        [ID_MNV] [int] NOT NULL,
        [PhuCapVIP] [decimal](12, 2) NOT NULL,
        [HeSoKinhNghiem] [decimal](5, 2) NOT NULL,
        CONSTRAINT [PK_PT_ChuyenGia] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
    );

    CREATE TABLE [dbo].[TAI_KHOAN](
        [ID_TK] [int] IDENTITY(1,1) NOT NULL,
        [TenDangNhap] [nvarchar](50) NOT NULL,
        [MatKhau] [nvarchar](128) NOT NULL,
        [VaiTro] [nvarchar](20) NOT NULL,
        [ID_MNV] [int] NULL,
        [TrangThai] [bit] NOT NULL,
        [NgayTao] [datetime] NOT NULL,
        [ID_MHV] [int] NULL,
        CONSTRAINT [PK_TAI_KHOAN] PRIMARY KEY CLUSTERED ([ID_TK] ASC)
    );
    ALTER TABLE [dbo].[TAI_KHOAN] ADD CONSTRAINT [UQ_TAI_KHOAN_TenDangNhap] UNIQUE ([TenDangNhap]);
    ALTER TABLE [dbo].[TAI_KHOAN] ADD  CONSTRAINT [DF_TAI_KHOAN_TrangThai]  DEFAULT ((1)) FOR [TrangThai]
    ALTER TABLE [dbo].[TAI_KHOAN] ADD  CONSTRAINT [DF_TAI_KHOAN_NgayTao]  DEFAULT (getdate()) FOR [NgayTao]
    ALTER TABLE [dbo].[CHI_TIET_DANG_KI]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_GOI_GOI_TAP] FOREIGN KEY([ID_MGT])
    REFERENCES [dbo].[GOI_TAP] ([ID_MGT])
    ALTER TABLE [dbo].[CHI_TIET_DANG_KI] CHECK CONSTRAINT [FK_CHI_TIET_GOI_GOI_TAP]
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN]  WITH CHECK ADD  CONSTRAINT [FK_HUAN_LUYEN_VIEN_NHAN_VIEN] FOREIGN KEY([ID_MNV])
    REFERENCES [dbo].[NHAN_VIEN] ([ID_MNV])
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN] CHECK CONSTRAINT [FK_HUAN_LUYEN_VIEN_NHAN_VIEN]
    ALTER TABLE [dbo].[LK_DANG_KY]  WITH CHECK ADD  CONSTRAINT [FK_LK_DANG_KY_CHI_TIET_GOI] FOREIGN KEY([ID_CTG])
    REFERENCES [dbo].[CHI_TIET_DANG_KI] ([ID_CTG])
    ALTER TABLE [dbo].[LK_DANG_KY] CHECK CONSTRAINT [FK_LK_DANG_KY_CHI_TIET_GOI]
    ALTER TABLE [dbo].[LK_DANG_KY]  WITH CHECK ADD  CONSTRAINT [FK_LK_DANG_KY_HOI_VIEN] FOREIGN KEY([ID_MHV])
    REFERENCES [dbo].[HOI_VIEN] ([ID_MHV])
    ALTER TABLE [dbo].[LK_DANG_KY] CHECK CONSTRAINT [FK_LK_DANG_KY_HOI_VIEN]
    ALTER TABLE [dbo].[LK_LICH_TAP]  WITH CHECK ADD  CONSTRAINT [FK_LK_LICH_TAP_CHI_TIET_GOI] FOREIGN KEY([ID_CTG])
    REFERENCES [dbo].[CHI_TIET_DANG_KI] ([ID_CTG])
    ALTER TABLE [dbo].[LK_LICH_TAP] CHECK CONSTRAINT [FK_LK_LICH_TAP_CHI_TIET_GOI]
    ALTER TABLE [dbo].[LK_LICH_TAP]  WITH CHECK ADD  CONSTRAINT [FK_LK_LICH_TAP_NHAN_VIEN] FOREIGN KEY([ID_MNV])
    REFERENCES [dbo].[NHAN_VIEN] ([ID_MNV])
    ALTER TABLE [dbo].[LK_LICH_TAP] CHECK CONSTRAINT [FK_LK_LICH_TAP_NHAN_VIEN]
    ALTER TABLE [dbo].[PT_CHUYEN_GIA]  WITH CHECK ADD  CONSTRAINT [FK_PT_CHUYEN_GIA_HUAN_LUYEN_VIEN] FOREIGN KEY([ID_MNV])
    REFERENCES [dbo].[HUAN_LUYEN_VIEN] ([ID_MNV])
    ALTER TABLE [dbo].[PT_CHUYEN_GIA] CHECK CONSTRAINT [FK_PT_CHUYEN_GIA_HUAN_LUYEN_VIEN]
    ALTER TABLE [dbo].[PT_ChuyenGia]  WITH CHECK ADD  CONSTRAINT [FK_PT_ChuyenGia_HuanLuyenVien] FOREIGN KEY([ID_MNV])
    REFERENCES [dbo].[HuanLuyenVien] ([ID_MNV])
    ALTER TABLE [dbo].[PT_ChuyenGia] CHECK CONSTRAINT [FK_PT_ChuyenGia_HuanLuyenVien]
    ALTER TABLE [dbo].[TAI_KHOAN]  WITH CHECK ADD  CONSTRAINT [FK_TAI_KHOAN_NHAN_VIEN] FOREIGN KEY([ID_MNV])
    REFERENCES [dbo].[NHAN_VIEN] ([ID_MNV])
    ALTER TABLE [dbo].[TAI_KHOAN] CHECK CONSTRAINT [FK_TAI_KHOAN_NHAN_VIEN]
    ALTER TABLE [dbo].[CHI_TIET_DANG_KI]  WITH CHECK ADD  CONSTRAINT [CK_CHI_TIET_GOI_SoLuongHVToiDa] CHECK  (([SoLuongHVToiDa]>(0)))
    ALTER TABLE [dbo].[CHI_TIET_DANG_KI] CHECK CONSTRAINT [CK_CHI_TIET_GOI_SoLuongHVToiDa]
    ALTER TABLE [dbo].[GOI_TAP]  WITH CHECK ADD  CONSTRAINT [CK_GOI_TAP_MucGia] CHECK  (([MucGia]>=(0)))
    ALTER TABLE [dbo].[GOI_TAP] CHECK CONSTRAINT [CK_GOI_TAP_MucGia]
    ALTER TABLE [dbo].[GOI_TAP]  WITH CHECK ADD  CONSTRAINT [CK_GOI_TAP_SoLuotPT] CHECK  (([SoLuotPT]>=(0)))
    ALTER TABLE [dbo].[GOI_TAP] CHECK CONSTRAINT [CK_GOI_TAP_SoLuotPT]
    ALTER TABLE [dbo].[GOI_TAP]  WITH CHECK ADD  CONSTRAINT [CK_GOI_TAP_SoLuotTuDo] CHECK  (([SoLuotTuDo]>=(0)))
    ALTER TABLE [dbo].[GOI_TAP] CHECK CONSTRAINT [CK_GOI_TAP_SoLuotTuDo]
    ALTER TABLE [dbo].[GOI_TAP]  WITH CHECK ADD  CONSTRAINT [CK_GOI_TAP_SoThang] CHECK  (([SoThang]>(0)))
    ALTER TABLE [dbo].[GOI_TAP] CHECK CONSTRAINT [CK_GOI_TAP_SoThang]
    ALTER TABLE [dbo].[HOI_VIEN]  WITH CHECK ADD  CONSTRAINT [CK_HOI_VIEN_GioiTinh] CHECK  (([GioiTinh]=N'Khác' OR [GioiTinh]=N'Nữ' OR [GioiTinh]=N'Nam'))
    ALTER TABLE [dbo].[HOI_VIEN] CHECK CONSTRAINT [CK_HOI_VIEN_GioiTinh]
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN]  WITH CHECK ADD  CONSTRAINT [CK_HUAN_LUYEN_VIEN_GiaBieuDay] CHECK  (([GiaBieuDay]>=(0)))
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN] CHECK CONSTRAINT [CK_HUAN_LUYEN_VIEN_GiaBieuDay]
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN]  WITH CHECK ADD  CONSTRAINT [CK_HUAN_LUYEN_VIEN_HeSoHoaHong] CHECK  (([HeSoHoaHong]>=(0)))
    ALTER TABLE [dbo].[HUAN_LUYEN_VIEN] CHECK CONSTRAINT [CK_HUAN_LUYEN_VIEN_HeSoHoaHong]
    ALTER TABLE [dbo].[LK_DANG_KY]  WITH CHECK ADD  CONSTRAINT [CK_LK_DANG_KY_Ngay] CHECK  (([NgayHetHan]>=[NgayKichHoat]))
    ALTER TABLE [dbo].[LK_DANG_KY] CHECK CONSTRAINT [CK_LK_DANG_KY_Ngay]
    ALTER TABLE [dbo].[LK_DANG_KY]  WITH CHECK ADD  CONSTRAINT [CK_LK_DANG_KY_SoLuotConLai] CHECK  (([SoLuotConLai]>=(0)))
    ALTER TABLE [dbo].[LK_DANG_KY] CHECK CONSTRAINT [CK_LK_DANG_KY_SoLuotConLai]
    ALTER TABLE [dbo].[LK_DANG_KY]  WITH CHECK ADD  CONSTRAINT [CK_LK_DANG_KY_TrangThai] CHECK  (([TrangThai]=N'Đã hủy' OR [TrangThai]=N'Hết hạn' OR [TrangThai]=N'Đang hiệu lực'))
    ALTER TABLE [dbo].[LK_DANG_KY] CHECK CONSTRAINT [CK_LK_DANG_KY_TrangThai]
    ALTER TABLE [dbo].[LK_LICH_TAP]  WITH CHECK ADD  CONSTRAINT [CK_LK_LICH_TAP_SoLuongHV] CHECK  (([SoLuongHV]>=(0)))
    ALTER TABLE [dbo].[LK_LICH_TAP] CHECK CONSTRAINT [CK_LK_LICH_TAP_SoLuongHV]
    ALTER TABLE [dbo].[NHAN_VIEN]  WITH CHECK ADD  CONSTRAINT [CK_NHAN_VIEN_GioiTinh] CHECK  (([GioiTinh]=N'Khác' OR [GioiTinh]=N'Nữ' OR [GioiTinh]=N'Nam'))
    ALTER TABLE [dbo].[NHAN_VIEN] CHECK CONSTRAINT [CK_NHAN_VIEN_GioiTinh]
    ALTER TABLE [dbo].[PT_CHUYEN_GIA]  WITH CHECK ADD  CONSTRAINT [CK_PT_CHUYEN_GIA_HeSoKinhNghiem] CHECK  (([HeSoKinhNghiem]>=(0)))
    ALTER TABLE [dbo].[PT_CHUYEN_GIA] CHECK CONSTRAINT [CK_PT_CHUYEN_GIA_HeSoKinhNghiem]
    ALTER TABLE [dbo].[PT_CHUYEN_GIA]  WITH CHECK ADD  CONSTRAINT [CK_PT_CHUYEN_GIA_PhuCapVIP] CHECK  (([PhuCapVIP]>=(0)))
    ALTER TABLE [dbo].[PT_CHUYEN_GIA] CHECK CONSTRAINT [CK_PT_CHUYEN_GIA_PhuCapVIP]
    ALTER TABLE [dbo].[TAI_KHOAN]  WITH CHECK ADD  CONSTRAINT [CK_TAI_KHOAN_VaiTro] CHECK  (([VaiTro]=N'Hội viên' OR [VaiTro]=N'Nhân viên' OR [VaiTro]=N'Admin'))
    ALTER TABLE [dbo].[TAI_KHOAN] CHECK CONSTRAINT [CK_TAI_KHOAN_VaiTro]
-- Tài khoản hội viên
IF OBJECT_ID(N'dbo.FK_TAI_KHOAN_HOI_VIEN', N'F') IS NULL
    EXEC(N'ALTER TABLE dbo.TAI_KHOAN WITH CHECK ADD CONSTRAINT FK_TAI_KHOAN_HOI_VIEN
           FOREIGN KEY (ID_MHV) REFERENCES dbo.HOI_VIEN (ID_MHV);');

IF OBJECT_ID(N'dbo.CK_TAI_KHOAN_HoiVien', N'C') IS NULL
    EXEC(N'ALTER TABLE dbo.TAI_KHOAN WITH CHECK ADD CONSTRAINT CK_TAI_KHOAN_HoiVien
           CHECK ((VaiTro = N''Hội viên'' AND ID_MHV IS NOT NULL AND ID_MNV IS NULL)
               OR (VaiTro <> N''Hội viên'' AND ID_MHV IS NULL));');

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TAI_KHOAN') AND name = N'UX_TAI_KHOAN_HoiVien')
    EXEC(N'CREATE UNIQUE INDEX UX_TAI_KHOAN_HoiVien ON dbo.TAI_KHOAN (ID_MHV) WHERE ID_MHV IS NOT NULL;');

-- Cài đặt phòng gym và sổ thu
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
END;

IF NOT EXISTS (SELECT 1 FROM dbo.CAI_DAT_GYM WHERE ID = 1)
    INSERT dbo.CAI_DAT_GYM (ID, TenGym) VALUES (1, N'N7 Fitness');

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
:r .\02_Update_Admin.sql
GO
