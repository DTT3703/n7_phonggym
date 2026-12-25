-- Chỉ dành cho N7_Demo hoặc N7_Demo_<hậu tố> đã cài mới, đã tạo Admin.
-- Không tạo tài khoản, không nhập thông tin ngân hàng, không lấy dữ liệu từ máy khác.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME()<>N'N7_Demo' AND DB_NAME() NOT LIKE N'N7[_]Demo[_]_%'
    THROW 51020,N'Sai CSDL. Chỉ cho phép N7_Demo hoặc N7_Demo_... riêng.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @lock int, @today date=CONVERT(date,GETDATE()), @admin int;
    EXEC @lock=sys.sp_getapplock @Resource='N7.Demo',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
    IF @lock<0 THROW 51021,N'Đang nạp dữ liệu mẫu ở phiên khác.',1;
    IF EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name='N7.Demo.Seeded')
    BEGIN
        ROLLBACK;
        PRINT N'Đã nạp dữ liệu demo trước đó. Không thêm bản ghi.';
        RETURN;
    END;
    SELECT @admin=MIN(ID_TK) FROM dbo.TAI_KHOAN WHERE VaiTro='Admin' AND TrangThai=1;
    IF @admin IS NULL THROW 51022,N'Hãy tạo Admin cho CSDL demo trước.',1;
    IF EXISTS(SELECT 1 FROM dbo.HOI_VIEN) OR EXISTS(SELECT 1 FROM dbo.GOI_TAP)
        OR EXISTS(SELECT 1 FROM dbo.NHAN_VIEN) OR EXISTS(SELECT 1 FROM dbo.THIET_BI)
        OR EXISTS(SELECT 1 FROM dbo.PHIEU_THU_GOI)
        THROW 51023,N'CSDL đã có dữ liệu. Dừng để giữ nguyên dữ liệu hiện tại.',1;

    INSERT dbo.GOI_TAP(ID_MGT,TenGoiTap,SoThang,SoLuotPT,SoLuotTuDo,MucGia)
    VALUES(1,N'Gói tháng mẫu',1,0,12,300000),(2,N'Gói quý mẫu',3,6,36,1200000);
    INSERT dbo.CHI_TIET_DANG_KI(ID_CTG,ID_MGT,TenChiTietGoi,SoLuongHVToiDa)
    VALUES(101,1,N'Ca sáng mẫu',20),(102,2,N'Ca chiều mẫu',12);
    INSERT dbo.NHAN_VIEN(ID_MNV,HoTen,NgaySinh,GioiTinh,TrinhDo,ChuyenMon)
    VALUES(1,N'HLV mẫu 01','19900101',N'Khác',N'Mẫu',N'Thể lực');
    INSERT dbo.HUAN_LUYEN_VIEN(ID_MNV,GiaBieuDay,HeSoHoaHong) VALUES(1,50000,0.1);
    INSERT dbo.LK_LICH_TAP(ID_CTG,ID_MNV,NgayTap,KhungGio,SoLuongHV,DanhGiaBuoi)
    VALUES(101,1,@today,N'06:00 - 07:30',2,N'Buổi tập mẫu'),
          (102,1,DATEADD(day,1,@today),N'14:00 - 15:30',1,N'Buổi tập mẫu');
    DECLARE @sample TABLE (id int, ca int, ngay date, method varchar(4));
    INSERT @sample VALUES (1001,101,@today,'CASH'),(1002,102,@today,'QR'),
        (1003,101,DATEADD(month,-1,DATEADD(day,4,@today)),'CASH'),(1004,101,DATEADD(month,-2,@today),'QR');
    INSERT dbo.HOI_VIEN(ID_MHV,HoTen,NgaySinh,GioiTinh,DiaChi)
        SELECT id,CONCAT(N'Hội viên mẫu ',id),'20000101',N'Khác',N'Dữ liệu demo' FROM @sample;
    INSERT dbo.LK_DANG_KY(ID_MHV,ID_CTG,NgayKichHoat,NgayHetHan,SoLuotConLai,TrangThai)
        SELECT s.id,s.ca,s.ngay,DATEADD(month,g.SoThang,s.ngay),g.SoLuotPT+g.SoLuotTuDo,
            IIF(DATEADD(month,g.SoThang,s.ngay)<@today,N'Hết hạn',N'Đang hiệu lực')
        FROM @sample s JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG=s.ca JOIN dbo.GOI_TAP g ON g.ID_MGT=c.ID_MGT;
    INSERT dbo.PHIEU_THU_GOI(MaYeuCau,ID_MHV,ID_CTG,ID_TK,TenGoi,NgayKichHoat,NgayHetHan,NgayThu,SoTien,HinhThuc)
        SELECT NEWID(),s.id,s.ca,@admin,g.TenGoiTap,s.ngay,d.NgayHetHan,s.ngay,g.MucGia,s.method
        FROM @sample s JOIN dbo.LK_DANG_KY d ON d.ID_MHV=s.id AND d.ID_CTG=s.ca
        JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG=s.ca JOIN dbo.GOI_TAP g ON g.ID_MGT=c.ID_MGT;
    INSERT dbo.THIET_BI(MaTB,TenTB,LoaiTB,NgayMua,GiaMua,ViTri,TinhTrang,GhiChu)
    VALUES('M01',N'Máy chạy bộ',N'Cardio',DATEADD(month,-3,@today),15000000,N'Khu A',N'Đang hoạt động',N'Mẫu'),
          ('M02',N'Xe đạp tập',N'Cardio',DATEADD(month,-2,@today),6000000,N'Khu B',N'Bị hỏng',N'Mẫu');
    INSERT dbo.BAO_TRI_THIET_BI(ID_TB,NgayBaoTri,NoiDung,ChiPhi,NgayTiepTheo,ID_TK,MaYeuCau)
        SELECT ID_TB,DATEADD(day,-14,@today),N'Bảo dưỡng mẫu',150000,DATEADD(day,3,@today),@admin,NEWID()
        FROM dbo.THIET_BI WHERE MaTB='M01';
    EXEC sys.sp_addextendedproperty N'N7.Demo.Seeded',N'v1';
    COMMIT;
    PRINT N'Đã nạp dữ liệu trình diễn. Không có giao dịch ngân hàng thật.';
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
