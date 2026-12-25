-- Thao tác thủ công trong SSMS khi chưa sử dụng phần Admin. Không nằm trong menu cài đặt.
-- Sao lưu và dừng website trước. Điền đúng tên ở @xacNhan để xác nhận.
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @xacNhan sysname=N'';
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR @xacNhan<>DB_NAME()
    THROW 51050,N'Chưa xác nhận CSDL. Không hoàn tác.',1;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @lock int;
    EXEC @lock=sys.sp_getapplock @Resource=N'N7.Admin.Update',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
    IF @lock<0 THROW 51051,N'Có cập nhật đang chạy.',1;

    -- Chỉ nhận diện bản đã tạo mới trọn bộ. Không nhận bảng từ bản cũ hoặc thành viên khác.
    IF (SELECT COUNT(*) FROM sys.extended_properties e JOIN sys.tables t ON t.object_id=e.major_id
        WHERE e.class=1 AND e.minor_id=0 AND e.name='N7.Admin.Created' AND CONVERT(nvarchar(20),e.value)='v1'
        AND t.schema_id=SCHEMA_ID('dbo') AND t.name IN
        ('HO_SO_ADMIN','NHAT_KY_ADMIN','THIET_BI','BAO_TRI_THIET_BI','THONG_BAO_DA_DOC'))<>5
        OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=1 AND name='N7.Admin.Created'
            AND major_id=OBJECT_ID('dbo.CAI_DAT_GYM') AND COL_NAME(major_id,minor_id)='MoTa' AND CONVERT(nvarchar(20),value)='v1')
        THROW 51052,N'Không xác minh được nguồn gốc toàn bộ thay đổi. Giữ nguyên và đối chiếu bản sao lưu riêng.',1;

    EXEC sys.sp_executesql N'
    IF EXISTS(SELECT 1 FROM dbo.HO_SO_ADMIN WITH(TABLOCKX,HOLDLOCK))
        OR EXISTS(SELECT 1 FROM dbo.NHAT_KY_ADMIN WITH(TABLOCKX,HOLDLOCK))
        OR EXISTS(SELECT 1 FROM dbo.THIET_BI WITH(TABLOCKX,HOLDLOCK))
        OR EXISTS(SELECT 1 FROM dbo.BAO_TRI_THIET_BI WITH(TABLOCKX,HOLDLOCK))
        OR EXISTS(SELECT 1 FROM dbo.THONG_BAO_DA_DOC WITH(TABLOCKX,HOLDLOCK))
        OR EXISTS(SELECT 1 FROM dbo.CAI_DAT_GYM WITH(TABLOCKX,HOLDLOCK) WHERE MoTa IS NOT NULL)
        THROW 51053,N''Đã có dữ liệu Admin. Không xóa. Hãy phục hồi bản sao vào CSDL khác để đối chiếu.'',1;';
    IF EXISTS (SELECT 1 FROM sys.sql_expression_dependencies
        WHERE referenced_id IN(OBJECT_ID('dbo.HO_SO_ADMIN'),OBJECT_ID('dbo.NHAT_KY_ADMIN'),OBJECT_ID('dbo.THIET_BI'),
        OBJECT_ID('dbo.BAO_TRI_THIET_BI'),OBJECT_ID('dbo.THONG_BAO_DA_DOC')) AND OBJECTPROPERTY(referencing_id,'IsMSShipped')=0
        AND OBJECT_NAME(referencing_id) IN (SELECT name FROM sys.objects WHERE type IN ('V','P','FN','TF','IF','TR')))
        THROW 51054,N'Có đối tượng đang dùng phần Admin. Hãy giữ nguyên cấu trúc.',1;
    DROP TABLE dbo.THONG_BAO_DA_DOC;
    DROP TABLE dbo.BAO_TRI_THIET_BI;
    DROP TABLE dbo.THIET_BI;
    DROP TABLE dbo.NHAT_KY_ADMIN;
    DROP TABLE dbo.HO_SO_ADMIN;
    ALTER TABLE dbo.CAI_DAT_GYM DROP COLUMN MoTa;
    COMMIT;
    PRINT N'Đã hoàn tác cấu trúc Admin trống. Giữ cấu hình phòng gym và tài khoản.';
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
