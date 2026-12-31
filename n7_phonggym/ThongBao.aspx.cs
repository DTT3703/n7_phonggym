using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace n7_phonggym
{
    public partial class ThongBao : AdminPage
    {
        // Tính lại sự kiện từ nguồn. Chỉ lưu dấu đã đọc cho từng tài khoản.
        internal static DataTable ListAlerts(int id,DateTime today,int reminderDays)
        {
            return Rows(@";WITH hv AS (
                SELECT h.ID_MHV,h.HoTen,
                    MAX(CASE WHEN d.TrangThai=N'Đang hiệu lực' AND @today BETWEEN d.NgayKichHoat AND d.NgayHetHan THEN d.NgayHetHan END) ConDen,
                    MAX(CASE WHEN d.TrangThai=N'Hết hạn' OR d.NgayHetHan<@today THEN d.NgayHetHan END) HetHan
                FROM dbo.HOI_VIEN h JOIN dbo.LK_DANG_KY d ON d.ID_MHV=h.ID_MHV
                WHERE d.TrangThai<>N'Đã hủy' GROUP BY h.ID_MHV,h.HoTen
            ), alerts AS (
                SELECT CONCAT(IIF(ConDen IS NULL,'end','soon'),':',ID_MHV,':',CONVERT(char(8),COALESCE(ConDen,HetHan),112)) Ma,
                    IIF(ConDen IS NULL,N'Hội viên đã hết hạn',N'Hội viên sắp hết hạn') Loai,
                    CONCAT(HoTen,N' · HV',ID_MHV) Ten,CONCAT(N'Ngày hết hạn ',CONVERT(char(10),COALESCE(ConDen,HetHan),103)) ChiTiet,
                    CAST(NULL AS int) ID_TB
                FROM hv WHERE COALESCE(ConDen,HetHan)<=DATEADD(day,@days,@today)
                UNION ALL
                SELECT CONCAT('sync:',d.ID_MHV,':',d.ID_CTG,':',CONVERT(char(8),d.NgayHetHan,112)),
                    N'Cần đối chiếu dữ liệu',CONCAT(h.HoTen,N' · Ca ',d.ID_CTG),
                    CONCAT(N'Đăng ký vẫn ghi đang hiệu lực dù đã hết hạn ngày ',CONVERT(char(10),d.NgayHetHan,103)),NULL
                FROM dbo.LK_DANG_KY d JOIN dbo.HOI_VIEN h ON h.ID_MHV=d.ID_MHV
                WHERE d.TrangThai=N'Đang hiệu lực' AND d.NgayHetHan<@today
                UNION ALL
                SELECT CONCAT('broken:',ID_TB,':',CONVERT(varchar(18),PhienBan,1)),N'Thiết bị bị hỏng',
                    CONCAT(MaTB,N' · ',TenTB),CONCAT(N'Vị trí ',ViTri),ID_TB FROM dbo.THIET_BI WHERE TinhTrang=N'Bị hỏng'
                UNION ALL
                SELECT CONCAT('due:',b.ID_BT),IIF(b.NgayTiepTheo<@today,N'Quá hạn bảo trì',N'Sắp đến hạn bảo trì'),
                    CONCAT(t.MaTB,N' · ',t.TenTB),CONCAT(N'Lịch bảo trì ',CONVERT(char(10),b.NgayTiepTheo,103)),t.ID_TB
                FROM dbo.THIET_BI t CROSS APPLY (SELECT TOP 1 * FROM dbo.BAO_TRI_THIET_BI b
                    WHERE b.ID_TB=t.ID_TB ORDER BY NgayBaoTri DESC,ID_BT DESC) b
                WHERE t.TinhTrang<>N'Ngừng sử dụng' AND b.NgayTiepTheo<=DATEADD(day,7,@today)
            )
            SELECT a.*,d.NgayDoc FROM alerts a LEFT JOIN dbo.THONG_BAO_DA_DOC d ON d.ID_TK=@id AND d.MaThongBao=a.Ma
            ORDER BY d.NgayDoc,a.Loai,a.Ma",P("@id",id),P("@today",today),P("@days",reminderDays));
        }

        protected override void LoadAdmin()
        {
            if(!IsPostBack || Request.Form["read"]==null) return;
            string key=FormText("read",120);
            var unread=Alerts.AsEnumerable().Where(r=>r.IsNull("NgayDoc") && (key=="all" || key==(string)r["Ma"]));
            using(var db=Connection())
            {
                db.Open();
                using(var tx=db.BeginTransaction())
                using(var cmd=new SqlCommand(@"INSERT dbo.THONG_BAO_DA_DOC(ID_TK,MaThongBao)
                    SELECT @id,@key WHERE NOT EXISTS (SELECT 1 FROM dbo.THONG_BAO_DA_DOC WITH (UPDLOCK,HOLDLOCK)
                    WHERE ID_TK=@id AND MaThongBao=@key)",db,tx))
                {
                    cmd.Parameters.AddWithValue("@id",UserId);
                    var code=cmd.Parameters.Add("@key",SqlDbType.VarChar,120);
                    foreach(var row in unread) { code.Value=row["Ma"]; cmd.ExecuteNonQuery(); }
                    tx.Commit();
                }
            }
            Saved("Đã cập nhật trạng thái đọc.");
        }
    }
}
