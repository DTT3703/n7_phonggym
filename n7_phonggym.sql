-- N7 Phòng Gym | SQL Server 2012 trở lên | Mở trong SSMS và chạy cả tệp bằng F5.
-- Chỉ sử dụng n7_phongGym trên máy chủ đang kết nối. Không cần SQLCMD hoặc tệp phụ.
-- Đã có dữ liệu: sao lưu trước, không chạy khi có người đang ghi dữ liệu.
-- Máy mới: lưu mã đăng nhập ở bảng kết quả đầu tiên rồi đổi trong Hồ sơ Admin.
-- Nếu dùng tên CSDL riêng, thay toàn bộ chữ n7_phongGym trong cửa sổ này trước khi chạy.
USE [master];
GO
IF @@TRANCOUNT <> 0 OR (2 & @@OPTIONS) = 2
    THROW 51000,N'Hãy mở cửa sổ truy vấn mới với chế độ giao dịch tự động.',1;
IF DB_ID(N'n7_phongGym') IS NULL
    EXEC(N'CREATE DATABASE [n7_phongGym];');
GO
USE [n7_phongGym];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME()<>N'n7_phongGym' OR DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS) = 2
    THROW 51000,N'Không thể mở đúng CSDL hoặc đang có giao dịch. Dừng cài đặt.',1;

-- N7_SPEC_BEGIN
DECLARE @spec TABLE (tbl sysname,col sysname,typ sysname,bytes smallint,p tinyint,s tinyint,
    nullable bit,ident bit,PRIMARY KEY(tbl,col));
INSERT @spec VALUES
('BAO_TRI_THIET_BI','ID_BT','int',4,10,0,0,1),
('BAO_TRI_THIET_BI','ID_TB','int',4,10,0,0,0),
('BAO_TRI_THIET_BI','NgayBaoTri','date',3,10,0,0,0),
('BAO_TRI_THIET_BI','NoiDung','nvarchar',1000,0,0,0,0),
('BAO_TRI_THIET_BI','ChiPhi','decimal',9,15,0,0,0),
('BAO_TRI_THIET_BI','NgayTiepTheo','date',3,10,0,1,0),
('BAO_TRI_THIET_BI','ID_TK','int',4,10,0,0,0),
('BAO_TRI_THIET_BI','MaYeuCau','uniqueidentifier',16,0,0,0,0),
('CAI_DAT_GYM','ID','tinyint',1,3,0,0,0),
('CAI_DAT_GYM','TenGym','nvarchar',200,0,0,0,0),
('CAI_DAT_GYM','DienThoai','nvarchar',50,0,0,0,0),
('CAI_DAT_GYM','Email','nvarchar',300,0,0,0,0),
('CAI_DAT_GYM','DiaChi','nvarchar',510,0,0,0,0),
('CAI_DAT_GYM','GioMo','time',3,8,0,0,0),
('CAI_DAT_GYM','GioDong','time',3,8,0,0,0),
('CAI_DAT_GYM','SoNgayNhac','int',4,10,0,0,0),
('CAI_DAT_GYM','NgayNghi','nvarchar',-1,0,0,0,0),
('CAI_DAT_GYM','Logo','varbinary',-1,0,0,1,0),
('CAI_DAT_GYM','AnhQR','varbinary',-1,0,0,1,0),
('CAI_DAT_GYM','NganHang','nvarchar',200,0,0,0,0),
('CAI_DAT_GYM','SoTaiKhoan','nvarchar',60,0,0,0,0),
('CAI_DAT_GYM','ChuTaiKhoan','nvarchar',200,0,0,0,0),
('CAI_DAT_GYM','PhienBan','timestamp',8,0,0,0,0),
('CAI_DAT_GYM','MoTa','nvarchar',1000,0,0,1,0),
('CHI_TIET_DANG_KI','ID_CTG','int',4,10,0,0,0),
('CHI_TIET_DANG_KI','ID_MGT','int',4,10,0,0,0),
('CHI_TIET_DANG_KI','TenChiTietGoi','nvarchar',200,0,0,0,0),
('CHI_TIET_DANG_KI','SoLuongHVToiDa','int',4,10,0,0,0),
('GOI_TAP','ID_MGT','int',4,10,0,0,0),
('GOI_TAP','TenGoiTap','nvarchar',200,0,0,0,0),
('GOI_TAP','SoThang','int',4,10,0,0,0),
('GOI_TAP','SoLuotPT','int',4,10,0,0,0),
('GOI_TAP','SoLuotTuDo','int',4,10,0,0,0),
('GOI_TAP','MucGia','decimal',9,12,2,0,0),
('GOI_TAP','HinhAnh','nvarchar',510,0,0,1,0),
('HO_SO_ADMIN','ID_TK','int',4,10,0,0,0),
('HO_SO_ADMIN','HoTen','nvarchar',200,0,0,0,0),
('HO_SO_ADMIN','Email','nvarchar',300,0,0,0,0),
('HO_SO_ADMIN','DienThoai','nvarchar',50,0,0,0,0),
('HO_SO_ADMIN','AnhDaiDien','varbinary',-1,0,0,1,0),
('HO_SO_ADMIN','PhienBan','timestamp',8,0,0,0,0),
('HOI_VIEN','ID_MHV','int',4,10,0,0,0),
('HOI_VIEN','HoTen','nvarchar',200,0,0,0,0),
('HOI_VIEN','NgaySinh','date',3,10,0,0,0),
('HOI_VIEN','GioiTinh','nvarchar',20,0,0,0,0),
('HOI_VIEN','DiaChi','nvarchar',510,0,0,0,0),
('HUAN_LUYEN_VIEN','ID_MNV','int',4,10,0,0,0),
('HUAN_LUYEN_VIEN','GiaBieuDay','decimal',9,12,2,0,0),
('HUAN_LUYEN_VIEN','HeSoHoaHong','decimal',5,5,2,0,0),
('HuanLuyenVien','ID_MNV','int',4,10,0,0,0),
('HuanLuyenVien','GiaBieuDay','decimal',9,12,2,0,0),
('HuanLuyenVien','HeSoHoaHong','decimal',5,5,2,0,0),
('LK_DANG_KY','ID_MHV','int',4,10,0,0,0),
('LK_DANG_KY','ID_CTG','int',4,10,0,0,0),
('LK_DANG_KY','NgayKichHoat','date',3,10,0,0,0),
('LK_DANG_KY','NgayHetHan','date',3,10,0,0,0),
('LK_DANG_KY','SoLuotConLai','int',4,10,0,0,0),
('LK_DANG_KY','TrangThai','nvarchar',60,0,0,0,0),
('LK_LICH_TAP','ID_CTG','int',4,10,0,0,0),
('LK_LICH_TAP','ID_MNV','int',4,10,0,0,0),
('LK_LICH_TAP','NgayTap','date',3,10,0,0,0),
('LK_LICH_TAP','KhungGio','nvarchar',100,0,0,0,0),
('LK_LICH_TAP','SoLuongHV','int',4,10,0,0,0),
('LK_LICH_TAP','DanhGiaBuoi','nvarchar',1000,0,0,0,0),
('NHAN_VIEN','ID_MNV','int',4,10,0,0,0),
('NHAN_VIEN','HoTen','nvarchar',200,0,0,0,0),
('NHAN_VIEN','NgaySinh','date',3,10,0,0,0),
('NHAN_VIEN','GioiTinh','nvarchar',20,0,0,0,0),
('NHAN_VIEN','TrinhDo','nvarchar',200,0,0,0,0),
('NHAN_VIEN','ChuyenMon','nvarchar',200,0,0,0,0),
('NHAT_KY_ADMIN','ID','bigint',8,19,0,0,1),
('NHAT_KY_ADMIN','ID_TK','int',4,10,0,0,0),
('NHAT_KY_ADMIN','TenDangNhap','nvarchar',100,0,0,0,0),
('NHAT_KY_ADMIN','VaiTro','nvarchar',40,0,0,0,0),
('NHAT_KY_ADMIN','HanhDong','nvarchar',160,0,0,0,0),
('NHAT_KY_ADMIN','NoiDung','nvarchar',600,0,0,0,0),
('NHAT_KY_ADMIN','ThoiGian','datetime2',6,19,0,0,0),
('NHAT_KY_ADMIN','ThanhCong','bit',1,1,0,0,0),
('PHIEU_THU_GOI','ID','bigint',8,19,0,0,1),
('PHIEU_THU_GOI','MaYeuCau','uniqueidentifier',16,0,0,0,0),
('PHIEU_THU_GOI','ID_MHV','int',4,10,0,0,0),
('PHIEU_THU_GOI','ID_CTG','int',4,10,0,0,0),
('PHIEU_THU_GOI','ID_TK','int',4,10,0,0,0),
('PHIEU_THU_GOI','TenGoi','nvarchar',200,0,0,0,0),
('PHIEU_THU_GOI','NgayKichHoat','date',3,10,0,0,0),
('PHIEU_THU_GOI','NgayHetHan','date',3,10,0,0,0),
('PHIEU_THU_GOI','NgayThu','datetime2',6,19,0,0,0),
('PHIEU_THU_GOI','SoTien','decimal',9,12,2,0,0),
('PHIEU_THU_GOI','HinhThuc','varchar',4,0,0,0,0),
('PT_CHUYEN_GIA','ID_MNV','int',4,10,0,0,0),
('PT_CHUYEN_GIA','PhuCapVIP','decimal',9,12,2,0,0),
('PT_CHUYEN_GIA','HeSoKinhNghiem','decimal',5,5,2,0,0),
('PT_ChuyenGia','ID_MNV','int',4,10,0,0,0),
('PT_ChuyenGia','PhuCapVIP','decimal',9,12,2,0,0),
('PT_ChuyenGia','HeSoKinhNghiem','decimal',5,5,2,0,0),
('TAI_KHOAN','ID_TK','int',4,10,0,0,1),
('TAI_KHOAN','TenDangNhap','nvarchar',100,0,0,0,0),
('TAI_KHOAN','MatKhau','nvarchar',256,0,0,0,0),
('TAI_KHOAN','VaiTro','nvarchar',40,0,0,0,0),
('TAI_KHOAN','ID_MNV','int',4,10,0,1,0),
('TAI_KHOAN','TrangThai','bit',1,1,0,0,0),
('TAI_KHOAN','NgayTao','datetime',8,23,3,0,0),
('TAI_KHOAN','ID_MHV','int',4,10,0,1,0),
('THIET_BI','ID_TB','int',4,10,0,0,1),
('THIET_BI','MaTB','nvarchar',60,0,0,0,0),
('THIET_BI','TenTB','nvarchar',200,0,0,0,0),
('THIET_BI','LoaiTB','nvarchar',160,0,0,0,0),
('THIET_BI','SoSeri','nvarchar',160,0,0,1,0),
('THIET_BI','NgayMua','date',3,10,0,0,0),
('THIET_BI','GiaMua','decimal',9,15,0,0,0),
('THIET_BI','ViTri','nvarchar',200,0,0,0,0),
('THIET_BI','TinhTrang','nvarchar',60,0,0,0,0),
('THIET_BI','HinhAnh','varbinary',-1,0,0,1,0),
('THIET_BI','GhiChu','nvarchar',1000,0,0,0,0),
('THIET_BI','PhienBan','timestamp',8,0,0,0,0),
('THONG_BAO_DA_DOC','ID_TK','int',4,10,0,0,0),
('THONG_BAO_DA_DOC','MaThongBao','varchar',120,0,0,0,0),
('THONG_BAO_DA_DOC','NgayDoc','datetime2',6,19,0,0,0);
-- N7_SPEC_END

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @lock int;
    EXEC @lock=sys.sp_getapplock @Resource=N'N7.Admin.Update',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
    IF @lock<0 THROW 51001,N'Đang có phiên cập nhật khác. Thử lại sau.',1;

    -- 1. Chỉ tạo cấu trúc nền khi trống. Không nạp mẫu hoặc thông tin cá nhân.
    DECLARE @firstInstall bit=0, @initialCode varchar(32);
    IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
    BEGIN
        SET @firstInstall=1;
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
    END;

    -- 2. Bổ sung các thành phần nền còn thiếu ở những bản N7 cũ.
    IF OBJECT_ID(N'dbo.HuanLuyenVien',N'U') IS NULL
        CREATE TABLE [dbo].[HuanLuyenVien](
            [ID_MNV] [int] NOT NULL,
            [GiaBieuDay] [decimal](12, 2) NOT NULL,
            [HeSoHoaHong] [decimal](5, 2) NOT NULL,
            CONSTRAINT [PK_HuanLuyenVien] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
        );

    IF OBJECT_ID(N'dbo.PT_ChuyenGia',N'U') IS NULL
    BEGIN
        CREATE TABLE [dbo].[PT_ChuyenGia](
            [ID_MNV] [int] NOT NULL,
            [PhuCapVIP] [decimal](12, 2) NOT NULL,
            [HeSoKinhNghiem] [decimal](5, 2) NOT NULL,
            CONSTRAINT [PK_PT_ChuyenGia] PRIMARY KEY CLUSTERED ([ID_MNV] ASC)
        );
        ALTER TABLE [dbo].[PT_ChuyenGia]  WITH CHECK ADD  CONSTRAINT [FK_PT_ChuyenGia_HuanLuyenVien] FOREIGN KEY([ID_MNV])
        REFERENCES [dbo].[HuanLuyenVien] ([ID_MNV])
        ALTER TABLE [dbo].[PT_ChuyenGia] CHECK CONSTRAINT [FK_PT_ChuyenGia_HuanLuyenVien]
    END;

    -- N7 cũ dùng varchar(64) và chưa liên kết tài khoản hội viên.
    IF COL_LENGTH('dbo.TAI_KHOAN','MatKhau')=64
        AND EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.TAI_KHOAN','U')
            AND name='MatKhau' AND user_type_id=TYPE_ID('varchar') AND is_nullable=0)
        ALTER TABLE dbo.TAI_KHOAN ALTER COLUMN MatKhau nvarchar(128) NOT NULL;
    IF OBJECT_ID('dbo.TAI_KHOAN','U') IS NOT NULL AND COL_LENGTH('dbo.TAI_KHOAN','ID_MHV') IS NULL
        ALTER TABLE dbo.TAI_KHOAN ADD ID_MHV int NULL;

    DECLARE @createGym bit=IIF(OBJECT_ID(N'dbo.CAI_DAT_GYM',N'U') IS NULL,1,0);
    IF @createGym=1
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

    -- Kiểm tra cấu trúc bảng nền trước khi thêm các thành phần Admin.
    DECLARE @added TABLE (tbl sysname PRIMARY KEY);
    INSERT @added SELECT DISTINCT tbl FROM @spec
        WHERE tbl IN ('HO_SO_ADMIN','NHAT_KY_ADMIN','THIET_BI','BAO_TRI_THIET_BI','THONG_BAO_DA_DOC')
        AND OBJECT_ID('dbo.'+tbl,'U') IS NULL;
    DECLARE @description bit=IIF(COL_LENGTH('dbo.CAI_DAT_GYM','MoTa') IS NULL,1,0);
    DECLARE @problem nvarchar(2048);
    SELECT TOP(1) @problem=CONCAT(N'Thiếu hoặc khác kiểu, kích thước, NULL hoặc IDENTITY tại dbo.',e.tbl,'.',e.col,
        N'. Cần ',e.typ,N'. Đối chiếu cấu trúc N7 trước khi tiếp tục.')
    FROM @spec e LEFT JOIN sys.columns c ON c.object_id=OBJECT_ID('dbo.'+e.tbl,'U') AND c.name=e.col
    WHERE e.tbl NOT IN (SELECT tbl FROM @added)
        AND NOT (e.tbl='CAI_DAT_GYM' AND e.col='MoTa' AND @description=1)
        AND (c.column_id IS NULL OR c.user_type_id<>TYPE_ID(e.typ) OR c.max_length<>e.bytes
        OR c.precision<>e.p OR c.scale<>e.s OR c.is_nullable<>e.nullable OR c.is_identity<>e.ident OR c.is_computed=1)
    ORDER BY e.tbl,e.col;
    IF @problem IS NOT NULL THROW 51002,@problem,1;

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

    -- Chuyển cấu hình cũ một lần khi tạo bảng mới, giữ nguyên các bảng gốc.
    IF @createGym=1 AND OBJECT_ID('dbo.CAI_DAT_HE_THONG','U') IS NOT NULL
    BEGIN
        DECLARE @legacyDays nvarchar(max)=N'[]';
        IF OBJECT_ID('dbo.NGAY_NGHI','U') IS NOT NULL
        BEGIN
            DECLARE @days TABLE (NgayNghi date, LyDo nvarchar(max));
            INSERT @days EXEC(N'SELECT NgayNghi,LyDo FROM dbo.NGAY_NGHI;');
            UPDATE @days SET LyDo=REPLACE(REPLACE(COALESCE(LyDo,N''),N'\',N'\\'),N'"',N'\"');
            -- SQL Server 2012 chưa có STRING_ESCAPE. Collation Windows không hỗ trợ NUL với REPLACE.
            DECLARE @control int=1;
            WHILE @control<32
            BEGIN
                UPDATE @days SET LyDo=REPLACE(LyDo,NCHAR(@control),
                    N'\u00'+CONVERT(nvarchar(2),CONVERT(binary(1),@control),2));
                SET @control+=1;
            END;
            SELECT @legacyDays=N'['+COALESCE(STUFF((
                SELECT N',{"Date":"'+CONVERT(nvarchar(10),NgayNghi,23)+N'","Reason":"'+LyDo+N'"}'
                FROM @days ORDER BY NgayNghi FOR XML PATH(''),TYPE
            ).value('.','nvarchar(max)'),1,1,N''),N'')+N']';
        END;
        EXEC sys.sp_executesql N'
            INSERT dbo.CAI_DAT_GYM
                (ID,TenGym,DienThoai,Email,DiaChi,GioMo,GioDong,SoNgayNhac,NgayNghi,NganHang,SoTaiKhoan,ChuTaiKhoan)
            SELECT 1,LEFT(TenGym,100),LEFT(Hotline,25),Email,DiaChi,
                COALESCE(TRY_CONVERT(time(0),LEFT(LTRIM(GioMoCua),5)),CONVERT(time(0),''05:30'')),
                COALESCE(TRY_CONVERT(time(0),RIGHT(RTRIM(GioMoCua),5)),CONVERT(time(0),''21:30'')),
                CASE WHEN NgayTruoc BETWEEN 1 AND 60 THEN NgayTruoc ELSE 7 END,
                @days,BankCode,AccountNumber,LEFT(AccountName,100)
            FROM dbo.CAI_DAT_HE_THONG WHERE ID=1;',N'@days nvarchar(max)',@days=@legacyDays;
    END;

    -- Thành phần mới. Ghi dấu riêng để không nhận nhầm bảng do người khác tạo.
    IF COL_LENGTH('dbo.CAI_DAT_GYM','MoTa') IS NULL
        ALTER TABLE dbo.CAI_DAT_GYM ADD MoTa nvarchar(500) NULL;

    IF OBJECT_ID('dbo.HO_SO_ADMIN','U') IS NULL
        CREATE TABLE dbo.HO_SO_ADMIN(
            ID_TK int PRIMARY KEY REFERENCES dbo.TAI_KHOAN(ID_TK),
            HoTen nvarchar(100) NOT NULL, Email nvarchar(150) NOT NULL,
            DienThoai nvarchar(25) NOT NULL, AnhDaiDien varbinary(max) NULL,
            PhienBan rowversion
        );

    IF OBJECT_ID('dbo.NHAT_KY_ADMIN','U') IS NULL
    BEGIN
        CREATE TABLE dbo.NHAT_KY_ADMIN(
            ID bigint IDENTITY PRIMARY KEY, ID_TK int NOT NULL,
            TenDangNhap nvarchar(50) NOT NULL, VaiTro nvarchar(20) NOT NULL,
            HanhDong nvarchar(80) NOT NULL, NoiDung nvarchar(300) NOT NULL,
            ThoiGian datetime2(0) NOT NULL DEFAULT SYSDATETIME(), ThanhCong bit NOT NULL
        );

    END;

    IF OBJECT_ID('dbo.THIET_BI','U') IS NULL
    BEGIN
        CREATE TABLE dbo.THIET_BI(
            ID_TB int IDENTITY PRIMARY KEY, MaTB nvarchar(30) NOT NULL UNIQUE,
            TenTB nvarchar(100) NOT NULL, LoaiTB nvarchar(80) NOT NULL, SoSeri nvarchar(80) NULL,
            NgayMua date NOT NULL, GiaMua decimal(15,0) NOT NULL CHECK(GiaMua>=0),
            ViTri nvarchar(100) NOT NULL, TinhTrang nvarchar(30) NOT NULL
                CHECK(TinhTrang IN(N'Đang hoạt động',N'Đang bảo trì',N'Bị hỏng',N'Ngừng sử dụng')),
            HinhAnh varbinary(max) NULL, GhiChu nvarchar(500) NOT NULL, PhienBan rowversion
        );

    END;

    IF OBJECT_ID('dbo.BAO_TRI_THIET_BI','U') IS NULL
        CREATE TABLE dbo.BAO_TRI_THIET_BI(
            ID_BT int IDENTITY PRIMARY KEY, ID_TB int NOT NULL REFERENCES dbo.THIET_BI(ID_TB),
            NgayBaoTri date NOT NULL, NoiDung nvarchar(500) NOT NULL,
            ChiPhi decimal(15,0) NOT NULL CHECK(ChiPhi>=0), NgayTiepTheo date NULL,
            ID_TK int NOT NULL REFERENCES dbo.TAI_KHOAN(ID_TK), MaYeuCau uniqueidentifier NOT NULL UNIQUE,
            CHECK(NgayTiepTheo>NgayBaoTri)
        );

    IF OBJECT_ID('dbo.THONG_BAO_DA_DOC','U') IS NULL
        CREATE TABLE dbo.THONG_BAO_DA_DOC(
            ID_TK int NOT NULL REFERENCES dbo.TAI_KHOAN(ID_TK),
            MaThongBao varchar(120) NOT NULL, NgayDoc datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
            PRIMARY KEY(ID_TK,MaThongBao)
        );
    DECLARE @tbl sysname, @key nvarchar(150), @sql nvarchar(max), @id int, @ref sysname;
    DECLARE created CURSOR LOCAL FAST_FORWARD FOR SELECT tbl FROM @added;
    OPEN created;
    FETCH NEXT FROM created INTO @tbl;
    WHILE @@FETCH_STATUS=0
    BEGIN
        EXEC sys.sp_addextendedproperty N'N7.Admin.Created',N'v1','SCHEMA','dbo','TABLE',@tbl;
        FETCH NEXT FROM created INTO @tbl;
    END;
    CLOSE created;
    DEALLOCATE created;
    IF @description=1
        EXEC sys.sp_addextendedproperty N'N7.Admin.Created',N'v1','SCHEMA','dbo','TABLE','CAI_DAT_GYM','COLUMN','MoTa';

    -- Đối chiếu cả khóa đã có tên tự sinh của bản thử cũ.
    DECLARE pk CURSOR LOCAL FAST_FORWARD FOR SELECT * FROM (VALUES
      ('HO_SO_ADMIN','ID_TK'),('NHAT_KY_ADMIN','ID'),('THIET_BI','ID_TB'),
      ('BAO_TRI_THIET_BI','ID_BT'),('THONG_BAO_DA_DOC','ID_TK,MaThongBao')) x(tbl,keyspec);
    OPEN pk;
    FETCH NEXT FROM pk INTO @tbl,@key;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @id=OBJECT_ID('dbo.'+@tbl);
        IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=@id AND is_primary_key=1)
        BEGIN
            SET @sql=N'ALTER TABLE dbo.'+QUOTENAME(@tbl)+N' ADD PRIMARY KEY ('+@key+N');';
            EXEC sys.sp_executesql @sql;
        END;
        IF NOT EXISTS(SELECT 1 FROM sys.indexes i WHERE i.object_id=@id AND i.is_primary_key=1 AND i.is_disabled=0
            AND INDEX_COL('dbo.'+@tbl,i.index_id,1)+COALESCE(','+INDEX_COL('dbo.'+@tbl,i.index_id,2),'')=@key
            AND INDEX_COL('dbo.'+@tbl,i.index_id,3) IS NULL)
        BEGIN
            SET @problem=N'Khóa chính không tương thích tại '+@tbl;
            THROW 51003,@problem,1;
        END;
        FETCH NEXT FROM pk INTO @tbl,@key;
    END;
    CLOSE pk;
    DEALLOCATE pk;

    DECLARE fk CURSOR LOCAL FAST_FORWARD FOR SELECT * FROM (VALUES
        ('HO_SO_ADMIN','ID_TK','TAI_KHOAN'),('BAO_TRI_THIET_BI','ID_TB','THIET_BI'),
        ('BAO_TRI_THIET_BI','ID_TK','TAI_KHOAN'),('THONG_BAO_DA_DOC','ID_TK','TAI_KHOAN')) x(tbl,col,ref);
    OPEN fk;
    FETCH NEXT FROM fk INTO @tbl,@key,@ref;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @id=OBJECT_ID('dbo.'+@tbl);
        IF EXISTS (SELECT 1 FROM sys.foreign_key_columns c JOIN sys.foreign_keys f ON f.object_id=c.constraint_object_id
            WHERE c.parent_object_id=@id AND COL_NAME(@id,c.parent_column_id)=@key
            AND (c.referenced_object_id<>OBJECT_ID('dbo.'+@ref) OR COL_NAME(c.referenced_object_id,c.referenced_column_id)<>@key
              OR f.is_disabled=1 OR f.is_not_trusted=1 OR f.delete_referential_action<>0 OR f.update_referential_action<>0
              OR EXISTS(SELECT 1 FROM sys.foreign_key_columns x WHERE x.constraint_object_id=f.object_id AND x.constraint_column_id>1)))
            THROW 51004,N'Khóa ngoại Admin sai đích, bị tắt hoặc có hành vi xóa dây chuyền.',1;
        IF NOT EXISTS(SELECT 1 FROM sys.foreign_key_columns WHERE parent_object_id=@id AND COL_NAME(@id,parent_column_id)=@key)
        BEGIN
            SET @sql=N'ALTER TABLE dbo.'+QUOTENAME(@tbl)+' WITH CHECK ADD FOREIGN KEY ('+QUOTENAME(@key)
                +') REFERENCES dbo.'+QUOTENAME(@ref)+'('+QUOTENAME(@key)+');';
            EXEC sys.sp_executesql @sql;
        END;
        FETCH NEXT FROM fk INTO @tbl,@key,@ref;
    END;
    CLOSE fk;
    DEALLOCATE fk;

    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.THIET_BI') AND is_unique=1
        AND is_disabled=0 AND has_filter=0 AND INDEX_COL('dbo.THIET_BI',index_id,1)='MaTB' AND INDEX_COL('dbo.THIET_BI',index_id,2) IS NULL)
        CREATE UNIQUE INDEX UX_ThietBi_Ma ON dbo.THIET_BI(MaTB);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.BAO_TRI_THIET_BI') AND is_unique=1
        AND is_disabled=0 AND has_filter=0 AND INDEX_COL('dbo.BAO_TRI_THIET_BI',index_id,1)='MaYeuCau' AND INDEX_COL('dbo.BAO_TRI_THIET_BI',index_id,2) IS NULL)
        CREATE UNIQUE INDEX UX_BaoTri_YeuCau ON dbo.BAO_TRI_THIET_BI(MaYeuCau);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.NHAT_KY_ADMIN') AND name='IX_NhatKy_ThoiGian')
        CREATE INDEX IX_NhatKy_ThoiGian ON dbo.NHAT_KY_ADMIN(ThoiGian DESC,ID DESC);
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.THIET_BI') AND name='UX_ThietBi_Seri')
        CREATE UNIQUE INDEX UX_ThietBi_Seri ON dbo.THIET_BI(SoSeri) WHERE SoSeri IS NOT NULL;
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.THIET_BI') AND name='UX_ThietBi_Seri'
        AND is_unique=1 AND is_disabled=0 AND INDEX_COL('dbo.THIET_BI',index_id,1)='SoSeri'
        AND INDEX_COL('dbo.THIET_BI',index_id,2) IS NULL AND filter_definition=N'([SoSeri] IS NOT NULL)')
        THROW 51005,N'Chỉ mục số sê-ri không tương thích.',1;
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.NHAT_KY_ADMIN') AND name='IX_NhatKy_ThoiGian'
        AND is_disabled=0 AND INDEX_COL('dbo.NHAT_KY_ADMIN',index_id,1)='ThoiGian'
        AND INDEX_COL('dbo.NHAT_KY_ADMIN',index_id,2)='ID' AND has_filter=0)
        THROW 51006,N'Chỉ mục thời gian nhật ký không tương thích.',1;

    IF EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id IN
        (OBJECT_ID('dbo.THIET_BI'),OBJECT_ID('dbo.BAO_TRI_THIET_BI')) AND (is_disabled=1 OR is_not_trusted=1))
        THROW 51008,N'Có ràng buộc thiết bị bị tắt hoặc chưa kiểm tra. Vui lòng đối chiếu thủ công.',1;
    IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.THIET_BI') AND definition LIKE '%GiaMua%')
        ALTER TABLE dbo.THIET_BI WITH CHECK ADD CHECK(GiaMua>=0);
    IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.THIET_BI') AND definition LIKE '%TinhTrang%')
        ALTER TABLE dbo.THIET_BI WITH CHECK ADD CHECK(TinhTrang IN(N'Đang hoạt động',N'Đang bảo trì',N'Bị hỏng',N'Ngừng sử dụng'));
    IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.BAO_TRI_THIET_BI') AND definition LIKE '%ChiPhi%')
        ALTER TABLE dbo.BAO_TRI_THIET_BI WITH CHECK ADD CHECK(ChiPhi>=0);
    IF NOT EXISTS(SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.BAO_TRI_THIET_BI') AND definition LIKE '%NgayTiepTheo%')
        ALTER TABLE dbo.BAO_TRI_THIET_BI WITH CHECK ADD CHECK(NgayTiepTheo>NgayBaoTri);
    IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.NHAT_KY_ADMIN') AND name='ThoiGian' AND default_object_id=0)
        ALTER TABLE dbo.NHAT_KY_ADMIN ADD DEFAULT SYSDATETIME() FOR ThoiGian;
    IF EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.THONG_BAO_DA_DOC') AND name='NgayDoc' AND default_object_id=0)
        ALTER TABLE dbo.THONG_BAO_DA_DOC ADD DEFAULT SYSDATETIME() FOR NgayDoc;

    IF EXISTS(SELECT 1 FROM dbo.CAI_DAT_GYM WHERE ID<>1)
        THROW 51007,N'Cấu hình phải dành cho một phòng gym duy nhất.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.CAI_DAT_GYM WITH(UPDLOCK,HOLDLOCK) WHERE ID=1)
        INSERT dbo.CAI_DAT_GYM(ID,TenGym) VALUES (1,N'N7 Fitness');

    -- 3. Chỉ cấp tài khoản cho bản cài trống. Chỉ lưu dấu băm của mã ngẫu nhiên 128 bit.
    IF @firstInstall=1
    BEGIN
        SET @initialCode=CONVERT(varchar(32),CRYPT_GEN_RANDOM(16),2);
        IF LEN(@initialCode)<>32 OR @initialCode IS NULL
            THROW 51012,N'Không tạo được mã đăng nhập ban đầu.',1;
        INSERT dbo.TAI_KHOAN(TenDangNhap,MatKhau,VaiTro,TrangThai)
        VALUES(N'admin',N'N7$INIT$'+CONVERT(varchar(64),HASHBYTES('SHA2_256',@initialCode),2),N'Admin',1);
    END;
    COMMIT TRANSACTION;
    IF @firstInstall=1
        SELECT N'admin' AS [Tên đăng nhập], @initialCode AS [Mã ban đầu chỉ hiển thị lần này],
            N'Lưu mã và đổi mật khẩu trong Hồ sơ Admin sau khi đăng nhập.' AS [Hướng dẫn];
    SET @initialCode=NULL;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;

-- 4. Đối chiếu cấu trúc và dữ liệu sau khi hoàn tất. Phần này chỉ đọc.
-- N7_CHECK_BEGIN
SELECT @@SERVERNAME AS [Máy chủ],DB_NAME() AS [Cơ sở dữ liệu],SERVERPROPERTY('ProductVersion') AS [Phiên bản];
DECLARE @issues TABLE (loi nvarchar(500));
INSERT @issues SELECT DISTINCT N'Thiếu bảng dbo.'+tbl FROM @spec WHERE OBJECT_ID('dbo.'+tbl,'U') IS NULL;
INSERT @issues SELECT CONCAT(N'Cột thiếu hoặc sai cấu trúc ',e.tbl,'.',e.col,N' (cần ',e.typ,N')')
FROM @spec e JOIN sys.tables t ON t.object_id=OBJECT_ID('dbo.'+e.tbl)
LEFT JOIN sys.columns c ON c.object_id=t.object_id AND c.name=e.col
WHERE c.column_id IS NULL OR c.user_type_id<>TYPE_ID(e.typ) OR c.max_length<>e.bytes OR c.precision<>e.p
   OR c.scale<>e.s OR c.is_nullable<>e.nullable OR c.is_identity<>e.ident OR c.is_computed=1;

DECLARE @col sysname,@n bigint;
DECLARE @counts TABLE (ten nvarchar(260),soDong bigint);
DECLARE rows_n7 CURSOR LOCAL FAST_FORWARD FOR
    SELECT QUOTENAME(SCHEMA_NAME(schema_id))+'.'+QUOTENAME(name) FROM sys.tables WHERE is_ms_shipped=0;
OPEN rows_n7;
DECLARE @full nvarchar(260);
FETCH NEXT FROM rows_n7 INTO @full;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @sql='SELECT @n=COUNT_BIG(*) FROM '+@full;
    EXEC sys.sp_executesql @sql,N'@n bigint OUTPUT',@n OUTPUT;
    INSERT @counts VALUES(@full,@n);
    FETCH NEXT FROM rows_n7 INTO @full;
END;
CLOSE rows_n7;
DEALLOCATE rows_n7;
SELECT ten AS [Bảng],soDong AS [Số dòng] FROM @counts ORDER BY ten;
SELECT OBJECT_NAME(parent_object_id) AS [Bảng con],name AS [Khóa ngoại],OBJECT_NAME(referenced_object_id) AS [Bảng cha],
    is_disabled AS [Đã tắt],is_not_trusted AS [Chưa kiểm tra] FROM sys.foreign_keys ORDER BY 1,2;

INSERT @issues SELECT DISTINCT N'Thiếu khóa chính '+tbl FROM @spec
WHERE NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.'+tbl) AND is_primary_key=1 AND is_disabled=0);
DECLARE links CURSOR LOCAL FAST_FORWARD FOR SELECT * FROM (VALUES
('CHI_TIET_DANG_KI','ID_MGT','GOI_TAP'),
('HUAN_LUYEN_VIEN','ID_MNV','NHAN_VIEN'),
('HuanLuyenVien','ID_MNV','NHAN_VIEN'),
('LK_DANG_KY','ID_MHV','HOI_VIEN'),
('LK_DANG_KY','ID_CTG','CHI_TIET_DANG_KI'),
('LK_LICH_TAP','ID_CTG','CHI_TIET_DANG_KI'),
('LK_LICH_TAP','ID_MNV','NHAN_VIEN'),
('PT_CHUYEN_GIA','ID_MNV','HUAN_LUYEN_VIEN'),
('PT_ChuyenGia','ID_MNV','HuanLuyenVien'),
('TAI_KHOAN','ID_MNV','NHAN_VIEN'),
('TAI_KHOAN','ID_MHV','HOI_VIEN'),
('PHIEU_THU_GOI','ID_TK','TAI_KHOAN'),
('PHIEU_THU_GOI','ID_MHV','LK_DANG_KY'),
('HO_SO_ADMIN','ID_TK','TAI_KHOAN'),
('BAO_TRI_THIET_BI','ID_TK','TAI_KHOAN'),
('BAO_TRI_THIET_BI','ID_TB','THIET_BI'),
('THONG_BAO_DA_DOC','ID_TK','TAI_KHOAN')) k(child,col,parent);
OPEN links;
FETCH NEXT FROM links INTO @tbl,@col,@ref;
WHILE @@FETCH_STATUS=0
BEGIN
    -- Bảng HuanLuyenVien cũ không khai báo FK này trong DDL nền. Vẫn kiểm tra dòng mồ côi bên dưới.
    IF @tbl<>'HuanLuyenVien' AND NOT EXISTS(SELECT 1 FROM sys.foreign_key_columns c JOIN sys.foreign_keys f ON c.constraint_object_id=f.object_id
        WHERE c.parent_object_id=OBJECT_ID('dbo.'+@tbl) AND c.referenced_object_id=OBJECT_ID('dbo.'+@ref)
        AND COL_NAME(c.parent_object_id,c.parent_column_id)=@col AND COL_NAME(c.referenced_object_id,c.referenced_column_id)=@col
        AND f.is_disabled=0 AND f.is_not_trusted=0 AND (@tbl<>'PHIEU_THU_GOI' OR @ref<>'LK_DANG_KY' OR EXISTS(
        SELECT 1 FROM sys.foreign_key_columns p WHERE p.constraint_object_id=f.object_id AND COL_NAME(p.parent_object_id,p.parent_column_id)='ID_CTG'
        AND COL_NAME(p.referenced_object_id,p.referenced_column_id)='ID_CTG')))
        INSERT @issues VALUES(CONCAT(N'Khóa ngoại cần kiểm tra ',@tbl,'.',@col,N' → ',@ref));
    IF NOT EXISTS(SELECT 1 FROM @issues WHERE loi LIKE N'Cột thiếu%' OR loi LIKE N'Thiếu bảng%')
    BEGIN
        SET @sql='SELECT @n=COUNT_BIG(*) FROM dbo.'+QUOTENAME(@tbl)+' a WHERE a.'+QUOTENAME(@col)+' IS NOT NULL
          AND NOT EXISTS(SELECT 1 FROM dbo.'+QUOTENAME(@ref)+' b WHERE b.'+QUOTENAME(@col)+'=a.'+QUOTENAME(@col)
          +CASE WHEN @ref='LK_DANG_KY' THEN ' AND a.ID_CTG=b.ID_CTG' ELSE '' END+')';
        EXEC sys.sp_executesql @sql,N'@n bigint OUTPUT',@n OUTPUT;
        IF @n>0 INSERT @issues VALUES(CONCAT(@n,N' dòng mất liên kết ',@tbl,'.',@col));
    END;
    FETCH NEXT FROM links INTO @tbl,@col,@ref;
END;
CLOSE links;
DEALLOCATE links;
IF NOT EXISTS(SELECT 1 FROM @issues WHERE loi LIKE N'Cột thiếu%' OR loi LIKE N'Thiếu bảng%')
BEGIN
    DECLARE @dups bigint,@config bigint,@admin bigint;
    EXEC sys.sp_executesql N'
    SELECT @dups=COUNT_BIG(*) FROM (
        SELECT 1 x FROM dbo.TAI_KHOAN GROUP BY TenDangNhap HAVING COUNT(*)>1
        UNION ALL SELECT 1 FROM dbo.TAI_KHOAN WHERE ID_MHV IS NOT NULL GROUP BY ID_MHV HAVING COUNT(*)>1
        UNION ALL SELECT 1 FROM dbo.THIET_BI GROUP BY MaTB HAVING COUNT(*)>1
        UNION ALL SELECT 1 FROM dbo.THIET_BI WHERE SoSeri IS NOT NULL GROUP BY SoSeri HAVING COUNT(*)>1
        UNION ALL SELECT 1 FROM dbo.PHIEU_THU_GOI GROUP BY MaYeuCau HAVING COUNT(*)>1
        UNION ALL SELECT 1 FROM dbo.BAO_TRI_THIET_BI GROUP BY MaYeuCau HAVING COUNT(*)>1
    ) x;
    SELECT @config=COUNT_BIG(*) FROM dbo.CAI_DAT_GYM WHERE ID=1;
    SELECT @admin=COUNT_BIG(*) FROM dbo.TAI_KHOAN WHERE VaiTro=N''Admin'' AND TrangThai=1;',
    N'@dups bigint OUTPUT,@config bigint OUTPUT,@admin bigint OUTPUT',@dups OUTPUT,@config OUTPUT,@admin OUTPUT;
    IF @dups>0 INSERT @issues VALUES(CONCAT(@dups,N' nhóm dữ liệu trùng khóa nghiệp vụ.'));
    IF @config<>1 INSERT @issues VALUES(N'Thiếu cấu hình phòng gym ID=1.');
    IF @admin=0 INSERT @issues VALUES(N'Chưa có tài khoản Admin hoạt động.');
    IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.THIET_BI') AND name='UX_ThietBi_Seri' AND is_unique=1 AND is_disabled=0)
        OR NOT EXISTS(SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.NHAT_KY_ADMIN') AND name='IX_NhatKy_ThoiGian' AND is_disabled=0)
        INSERT @issues VALUES(N'Thiếu hoặc tắt chỉ mục Admin.');
END;
SELECT loi AS [Cần xử lý] FROM @issues;
SELECT IIF(EXISTS(SELECT 1 FROM @issues),N'CHƯA SẴN SÀNG',N'SẴN SÀNG theo các kiểm tra trên') AS [Kết quả];
-- N7_CHECK_END
GO
