using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.SessionState;

namespace n7_phonggym
{
    internal static class AdminLog
    {
        public static void Add(HttpSessionState session,string action,string description,bool ok=true)
        {
            if(AccountSession.IsAdmin(session)) Record((int)session["ID_TK"],action,description,ok);
        }

        public static void Record(int id,string action,string description,bool ok)
        {
            // Chỉ ghi thông điệp cố định, không ghi biểu mẫu hoặc nội dung ngoại lệ.
            const string sql=@"INSERT dbo.NHAT_KY_ADMIN(ID_TK,TenDangNhap,VaiTro,HanhDong,NoiDung,ThanhCong)
                SELECT ID_TK,TenDangNhap,VaiTro,@action,@note,@ok FROM dbo.TAI_KHOAN WHERE ID_TK=@id AND VaiTro='Admin'";
            try
            {
                using(var db=new SqlConnection(ConfigurationManager.ConnectionStrings["GymConnectionString"].ConnectionString))
                using(var cmd=new SqlCommand(sql,db))
                {
                    cmd.Parameters.AddWithValue("@id",id);
                    cmd.Parameters.AddWithValue("@action",action);
                    cmd.Parameters.AddWithValue("@note",description);
                    cmd.Parameters.AddWithValue("@ok",ok);
                    db.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch(SqlException ex)
            {
                System.Diagnostics.Trace.TraceWarning("Không ghi được nhật ký Admin. SQL {0}",ex.Number);
            }
        }
    }

    public partial class NhatKy : AdminPage
    {
        protected DataTable EventsList, ActionsList;
        protected string FromDay, ToDay, ActionName, Keyword;
        protected override void LoadAdmin()
        {
            FromDay=Filter("from",10);
            ToDay=Filter("to",10);
            ActionName=Filter("event",80);
            Keyword=Filter("q");
            DateTime from=FromDay=="" ? DateTime.MinValue : AdminStats.ParseDate(FromDay);
            DateTime to=ToDay=="" ? DateTime.MaxValue.Date : AdminStats.ParseDate(ToDay);
            if(from>to) throw new ArgumentException("Khoảng ngày không hợp lệ.");
            ActionsList=Rows("SELECT DISTINCT HanhDong FROM dbo.NHAT_KY_ADMIN ORDER BY HanhDong");
            EventsList=Rows(@"SELECT * FROM dbo.NHAT_KY_ADMIN WHERE CAST(ThoiGian AS date) BETWEEN @from AND @to
                AND (@action=N'' OR HanhDong=@action)
                AND (@q=N'' OR CHARINDEX(@q,CONCAT(ID,' ',TenDangNhap,' ',HanhDong,' ',NoiDung))>0)
                ORDER BY ThoiGian DESC,ID DESC",
                new SqlParameter("@from",SqlDbType.Date){Value=from},new SqlParameter("@to",SqlDbType.Date){Value=to},
                P("@action",ActionName),P("@q",Keyword));
        }
    }
}
