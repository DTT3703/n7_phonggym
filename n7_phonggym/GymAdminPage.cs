using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web.Script.Serialization;

namespace n7_phonggym
{
    public sealed class Holiday
    {
        public string Date { get; set; }
        public string Reason { get; set; }
    }

    public abstract class GymAdminPage : StaffPage
    {
        public DataTable Alerts { get; private set; }
        public int Unread { get { return Alerts==null?0:Alerts.AsEnumerable().Count(r=>r.IsNull("NgayDoc")); } }
        public DataRow AdminProfile { get; private set; }
        public AdminStats Stats { get; protected set; }
        public bool AdminMode { get { return IsAdminAccount; } }
        public DataRow Gym { get; private set; }
        public List<Holiday> Holidays { get; protected set; }
        public string ErrorMessage { get; protected set; }
        public string Notice { get; private set; }
        public DateTime Today { get; private set; }
        protected byte[] Version { get { return (byte[])ViewState["version"]; } }

        protected static SqlConnection Connection()
        {
            return new SqlConnection(ConfigurationManager.ConnectionStrings["GymConnectionString"].ConnectionString);
        }

        protected override void OnPreInit(EventArgs e)
        {
            base.OnPreInit(e);
            if (!AdminMode) return;
            var key=Session["AdminForm"] as string;
            if (string.IsNullOrEmpty(key) || (Request.HttpMethod=="POST" && Request.Form["adminFormKey"]!=key))
            {
                Response.StatusCode=403;
                Response.TrySkipIisCustomErrors=true;
                Response.Write("Biểu mẫu đã hết hạn. Hãy tải lại trang.");
                Response.End();
            }
            ViewStateUserKey=key;
        }

        protected override void OnLoad(EventArgs e)
        {
            try
            {
                using (var db = Connection())
                using (var query = new SqlDataAdapter("SELECT *, GETDATE() AS BayGio FROM dbo.CAI_DAT_GYM WHERE ID=1", db))
                {
                    var table = new DataTable();
                    query.Fill(table);
                    if (table.Rows.Count==0) throw new ArgumentException("Chưa có cấu hình phòng gym. Vui lòng kiểm tra CSDL.");
                    Gym = table.Rows[0];
                }
                Today = ((DateTime)Gym["BayGio"]).Date;
                Holidays = new JavaScriptSerializer().Deserialize<List<Holiday>>(Field("NgayNghi"));
                if (!IsPostBack)
                {
                    ViewState["version"] = Gym["PhienBan"];
                    Notice = Session["GymNotice"] as string;
                    Session.Remove("GymNotice");
                }
                if (AdminMode && Gym.Table.Columns.Contains("MoTa"))
                {
                    using (var db = Connection())
                    using (var adapter = new SqlDataAdapter(@"SELECT COALESCE(p.HoTen,n.HoTen,t.TenDangNhap) HoTen,
                        p.Email,p.DienThoai,p.AnhDaiDien,p.ID_TK,CAST(p.PhienBan AS binary(8)) PhienBan FROM dbo.TAI_KHOAN t
                        LEFT JOIN dbo.NHAN_VIEN n ON n.ID_MNV=t.ID_MNV
                        LEFT JOIN dbo.HO_SO_ADMIN p ON p.ID_TK=t.ID_TK WHERE t.ID_TK=@id",db))
                    {
                        adapter.SelectCommand.Parameters.AddWithValue("@id",Session["ID_TK"]);
                        var profile = new DataTable();
                        adapter.Fill(profile);
                        if (profile.Rows.Count==0) throw new ArgumentException("Tài khoản không còn tồn tại.");
                        Alerts=ThongBao.ListAlerts((int)Session["ID_TK"],Today);
                        AdminProfile=profile.Rows[0];
                    }
                }
                LoadContent();
            }
            catch (ArgumentException ex)
            {
                ErrorMessage = ex.Message;
                Gym = null;
            }
            catch (SqlException ex)
            {
                ReportDatabaseError(ex);
                Gym = null;
            }
            base.OnLoad(e);
        }

        protected virtual void LoadContent() { }

        protected void ReportDatabaseError(SqlException ex)
        {
            System.Diagnostics.Trace.TraceError("Lỗi SQL {0}",ex.Number);
            ErrorMessage = ex.Number == 208
                ? "Thiếu bảng dữ liệu. Hãy kiểm tra CSDL và hướng dẫn cập nhật Database/02_Update_Admin.sql."
                : "Không thể xử lý dữ liệu. Hãy kiểm tra kết nối SQL Server và thử lại.";
        }

        protected void Saved(string message)
        {
            Session["GymNotice"] = message;
            Response.Redirect(Request.Path);
        }

        public string Field(string name) { return Convert.ToString(Gym[name], CultureInfo.InvariantCulture); }

        public string ImageUrl(string name)
        {
            return Gym.IsNull(name) ? "" : "data:image/png;base64," + Convert.ToBase64String((byte[])Gym[name]);
        }

        public string OpeningStatus
        {
            get
            {
                var holiday = Holidays.FirstOrDefault(h => h.Date == Today.ToString("yyyy-MM-dd"));
                if (holiday != null) return "Nghỉ hôm nay · " + holiday.Reason;
                var now = ((DateTime)Gym["BayGio"]).TimeOfDay;
                var start = (TimeSpan)Gym["GioMo"];
                var end = (TimeSpan)Gym["GioDong"];
                if (start == end) return "Mở cửa 24 giờ";
                bool open = start < end ? now >= start && now < end : now >= start || now < end;
                return (open ? "Đang mở cửa" : "Đã đóng cửa") + " · " + start.ToString(@"hh\:mm") + " – " + end.ToString(@"hh\:mm");
            }
        }
    }
}
