using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;

namespace n7_phonggym
{
    public abstract class MemberPage : Page
    {
        protected enum MemberSection { Overview, Packages, Schedule, Profile }

        protected abstract MemberSection Section { get; }
        internal bool DataLoaded { get; private set; }
        protected int MemberId { get; private set; }
        protected string MemberName { get; private set; }
        protected DateTime BirthDate { get; private set; }
        protected string Gender { get; private set; }
        protected string Address { get; private set; }
        protected List<Package> Packages { get; } = new List<Package>();
        protected List<Training> Upcoming { get; } = new List<Training>();
        protected DataTable Journal { get; } = new DataTable();
        protected int ActivePackages { get { return Packages.Count(package => package.IsActive); } }
        protected long RemainingSessions { get { return Packages.Where(package => package.IsActive).Sum(package => (long)package.Remaining); } }

        protected override void OnPreInit(EventArgs e)
        {
            Response.Cache.SetNoStore();
            if (AccountSession.IsStaff(Session))
                Response.Redirect(ResolveUrl(AccountSession.StaffHome));
            if (!AccountSession.IsMember(Session))
                Response.Redirect(ResolveUrl(AccountSession.LoginPage));

            ViewStateUserKey = Session.SessionID;
            base.OnPreInit(e);
        }

        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            if (!IsPostBack)
                LoadMemberData((int)Session["ID_TK"]);
        }

        private void LoadMemberData(int accountId)
        {
            const string memberSql = @"
DECLARE @today date = CAST(GETDATE() AS date);
DECLARE @memberId int = (SELECT ID_MHV FROM dbo.TAI_KHOAN
                        WHERE ID_TK = @accountId AND VaiTro = @role AND TrangThai = 1);

SELECT ID_MHV, HoTen, NgaySinh, GioiTinh, DiaChi FROM dbo.HOI_VIEN WHERE ID_MHV = @memberId;";

            const string packageSql = @"
SELECT g.TenGoiTap, c.TenChiTietGoi, d.NgayKichHoat, d.NgayHetHan, d.SoLuotConLai,
       CASE WHEN d.TrangThai = N'Đã hủy' THEN N'Đã hủy'
            WHEN d.TrangThai = N'Hết hạn' OR d.NgayHetHan < @today THEN N'Hết hạn'
            WHEN d.NgayKichHoat > @today THEN N'Sắp bắt đầu'
            ELSE d.TrangThai END AS TinhTrang, d.LuotPTCon
FROM dbo.LK_DANG_KY d
JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG = d.ID_CTG
JOIN dbo.GOI_TAP g ON c.ID_MGT = g.ID_MGT
WHERE d.ID_MHV = @memberId
ORDER BY d.NgayKichHoat DESC, d.ID_CTG;";

            const string scheduleSql = @"
SELECT l.NgayTap, l.KhungGio, g.TenGoiTap, n.HoTen
FROM dbo.LK_LICH_TAP l
JOIN dbo.CHI_TIET_DANG_KI c ON c.ID_CTG = l.ID_CTG
JOIN dbo.GOI_TAP g ON g.ID_MGT = c.ID_MGT
JOIN dbo.NHAN_VIEN n ON n.ID_MNV = l.ID_MNV
WHERE l.NgayTap >= @today AND l.TinhTrang=N'Đã đặt'
  AND (EXISTS(SELECT 1 FROM dbo.DIEM_DANH_PT a WHERE a.ID_Buoi=l.ID_Buoi AND a.ID_MHV=@memberId)
       OR NOT EXISTS(SELECT 1 FROM dbo.DIEM_DANH_PT a WHERE a.ID_Buoi=l.ID_Buoi))
  AND EXISTS (
    SELECT 1 FROM dbo.LK_DANG_KY d
    WHERE d.ID_MHV = @memberId AND d.ID_CTG = l.ID_CTG AND d.TrangThai = N'Đang hiệu lực'
      AND l.NgayTap BETWEEN d.NgayKichHoat AND d.NgayHetHan
)
ORDER BY l.NgayTap, l.KhungGio, l.ID_CTG, l.ID_MNV;";

            const string journalSql = @"
SELECT TOP(30) s.NgayGhi,s.CanNang,s.KhoiCo,s.TyLeMo,s.GiaoAn,s.DinhDuong,n.HoTen
FROM dbo.SO_TAP_PT s JOIN dbo.NHAN_VIEN n ON n.ID_MNV=s.ID_MNV
WHERE s.ID_MHV=@memberId ORDER BY s.ID DESC;";

            bool includePackages = Section == MemberSection.Overview || Section == MemberSection.Packages;
            bool includeSchedule = Section == MemberSection.Overview || Section == MemberSection.Schedule;
            string sql = memberSql + (includePackages ? packageSql : "") + (includeSchedule ? scheduleSql : "") +
                (Section==MemberSection.Schedule ? journalSql : "");

            try
            {
                using (var connection = GymDatabase.CreateConnection())
                using (var command = new SqlCommand(sql, connection))
                {
                    command.Parameters.Add("@accountId", SqlDbType.Int).Value = accountId;
                    command.Parameters.Add("@role", SqlDbType.NVarChar, 20).Value = AccountSession.MemberRole;
                    connection.Open();
                    using (SqlDataReader rows = command.ExecuteReader())
                    {
                        if (!rows.Read())
                        {
                            AccountSession.SignOut(Session);
                            Response.Redirect(ResolveUrl(AccountSession.LoginPage));
                            return;
                        }

                        MemberId = rows.GetInt32(0);
                        MemberName = rows.GetString(1);
                        BirthDate = rows.GetDateTime(2);
                        Gender = rows.GetString(3);
                        Address = rows.GetString(4);

                        if (includePackages && rows.NextResult())
                            ReadPackages(rows);
                        if (includeSchedule && rows.NextResult())
                            ReadSchedule(rows);

                        if(Section==MemberSection.Schedule && rows.NextResult()) Journal.Load(rows);
                        DataLoaded = true;
                    }
                }
            }
            catch (SqlException)
            {
                DataLoaded = false;
            }
        }

        private void ReadPackages(SqlDataReader rows)
        {
            while (rows.Read())
            {
                Packages.Add(new Package
                {
                    Name = rows.GetString(0),
                    Detail = rows.GetString(1),
                    Starts = rows.GetDateTime(2),
                    Ends = rows.GetDateTime(3),
                    Remaining = rows.GetInt32(4),
                    Status = rows.GetString(5),
                    RemainingPT = rows.IsDBNull(6) ? "Chờ đối soát" : rows.GetInt32(6)+" lượt"
                });
            }
        }

        private void ReadSchedule(SqlDataReader rows)
        {
            while (rows.Read())
            {
                Upcoming.Add(new Training
                {
                    Day = rows.GetDateTime(0),
                    Time = rows.GetString(1),
                    PackageName = rows.GetString(2),
                    Coach = rows.GetString(3)
                });
            }
        }

        protected sealed class Package
        {
            public string Name { get; set; }
            public string Detail { get; set; }
            public DateTime Starts { get; set; }
            public DateTime Ends { get; set; }
            public string RemainingPT { get; set; }
            public int Remaining { get; set; }
            public string Status { get; set; }
            public bool IsActive { get { return Status == "Đang hiệu lực"; } }
        }

        protected sealed class Training
        {
            public DateTime Day { get; set; }
            public string Time { get; set; }
            public string PackageName { get; set; }
            public string Coach { get; set; }
        }
    }
}
