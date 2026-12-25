-- Kiểm tra chỉ đọc. Các biến bảng chỉ tồn tại trong phiên hiện tại.
SET NOCOUNT ON;
SELECT @@SERVERNAME AS [Máy chủ],DB_NAME() AS [Cơ sở dữ liệu],SERVERPROPERTY('ProductVersion') AS [Phiên bản];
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

DECLARE @issues TABLE (loi nvarchar(500));
INSERT @issues SELECT DISTINCT N'Thiếu bảng dbo.'+tbl FROM @spec WHERE OBJECT_ID('dbo.'+tbl,'U') IS NULL;
INSERT @issues SELECT CONCAT(N'Cột thiếu hoặc sai cấu trúc ',e.tbl,'.',e.col,N' (cần ',e.typ,N')')
FROM @spec e JOIN sys.tables t ON t.object_id=OBJECT_ID('dbo.'+e.tbl)
LEFT JOIN sys.columns c ON c.object_id=t.object_id AND c.name=e.col
WHERE c.column_id IS NULL OR c.user_type_id<>TYPE_ID(e.typ) OR c.max_length<>e.bytes OR c.precision<>e.p
   OR c.scale<>e.s OR c.is_nullable<>e.nullable OR c.is_identity<>e.ident OR c.is_computed=1;

DECLARE @tbl sysname,@col sysname,@ref sysname,@sql nvarchar(max),@n bigint;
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
