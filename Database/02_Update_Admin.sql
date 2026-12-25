-- Chọn CSDL N7 đã sao lưu trong SSMS. Chạy trọn tệp, không bôi đen từng đoạn.
-- Yêu cầu bản nền có 13 bảng N7. Không chuyển CSDL và không ghi dữ liệu mẫu.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_ID()<=4 OR @@TRANCOUNT<>0
    THROW 51000, N'Chọn CSDL N7, mở cửa sổ không có giao dịch đang chạy.',1;

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @lock int;
    EXEC @lock=sys.sp_getapplock @Resource=N'N7.Admin.Update',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
    IF @lock<0 THROW 51001,N'Đang có phiên cập nhật khác. Thử lại sau.',1;

    -- Độ dài tính bằng byte theo sys.columns. Chỉ đối chiếu các cột ứng dụng dùng.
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
    COMMIT;
    SELECT DB_NAME() AS [CSDL], N'Đã cập nhật Admin. Dữ liệu cũ được giữ nguyên.' AS [Kết quả];
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
