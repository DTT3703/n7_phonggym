using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.SessionState;

namespace n7_phonggym
{
    // Một khóa giao dịch chung cho xếp lịch, điểm danh, ca làm và thay đổi vai trò.
    // Kiểm tra xung đột và ghi dữ liệu phải dùng cùng kết nối.
    internal sealed class N7Work
    {
        private readonly SqlTransaction tx;
        internal N7Work(SqlTransaction transaction)
        {
            tx = transaction;
            Execute(@"DECLARE @result int;
                EXEC @result=sys.sp_getapplock @Resource=N'N7.Staff.Schedule',@LockMode='Exclusive',
                    @LockOwner='Transaction',@LockTimeout=8000;
                IF @result<0 THROW 51000,N'Đang có người khác cập nhật. Vui lòng thử lại.',1;");
        }

        internal static void Run(HttpSessionState session, string action, Action<N7Work> change)
        {
            using(var db=GymDatabase.CreateConnection())
            {
                db.Open();
                using(var transaction=db.BeginTransaction(IsolationLevel.Serializable))
                {
                    var work=new N7Work(transaction);
                    change(work);
                    work.Log(session,action);
                    transaction.Commit();
                }
            }
        }

        internal void Log(HttpSessionState session, string action)
        {
            Execute(@"INSERT dbo.NHAT_KY_ADMIN(ID_TK,TenDangNhap,VaiTro,HanhDong,NoiDung,ThanhCong)
                SELECT ID_TK,TenDangNhap,VaiTro,@p0,@p1,1 FROM dbo.TAI_KHOAN WHERE ID_TK=@p2",
                action,Detail ?? action,session["ID_TK"]);
        }

        internal string Detail { get; set; }

        private SqlCommand Command(string sql,object[] values)
        {
            var cmd=new SqlCommand(sql,tx.Connection,tx);
            for(int i=0;i<values.Length;i++)
                cmd.Parameters.AddWithValue("@p"+i,values[i]??DBNull.Value);
            return cmd;
        }

        internal int Execute(string sql,params object[] values)
        {
            using(var cmd=Command(sql,values)) return cmd.ExecuteNonQuery();
        }

        internal DataTable Query(string sql,params object[] values)
        {
            using(var cmd=Command(sql,values))
            using(var da=new SqlDataAdapter(cmd))
            {
                var t=new DataTable();
                da.Fill(t);
                return t;
            }
        }

        internal DataRow One(string sql,params object[] values)
        {
            var t=Query(sql,values);
            if(t.Rows.Count!=1) throw new ArgumentException("Dữ liệu đã thay đổi hoặc không còn khả dụng. Hãy tải lại.");
            return t.Rows[0];
        }

        internal static void Check(bool valid,string message)
        {
            if(!valid) throw new ArgumentException(message);
        }
    }

    public abstract class WorkPage : AdminPage
    {
        // StaffPage kiểm tra quyền của từng trang bằng AccountSession.Can.
        protected override bool RequiresAdmin { get { return false; } }
        protected bool Manager { get { return AdminMode || (string)Session["PhanHe"]=="QuanLy"; } }
        protected bool Trainer { get { return !AdminMode && (string)Session["PhanHe"]=="PT"; } }
        protected int StaffId { get { return Convert.ToInt32(Session["ID_MNV"]); } }
        protected string ActionName { get { return IsPostBack ? Request.Form["action"] : null; } }
        protected int Key { get { return Number(Request.QueryString["id"]); } }
        protected static int Number(string text)
        {
            int value;
            return int.TryParse(text,out value) && value>0 ? value : 0;
        }
        protected int RequiredId(string key)
        {
            int id=Number(Request.Form[key]);
            if(id==0) throw new ArgumentException("Vui lòng chọn đầy đủ dữ liệu.");
            return id;
        }
        protected static string VersionOf(DataRow row)
        {
            return Convert.ToBase64String((byte[])row["PhienBan"]);
        }
        // Dùng phiên bản khi mở biểu mẫu, lưu trong ViewState đã ký.
        protected string OriginalVersion(DataRow current)
        {
            if(!IsPostBack) ViewState["originalVersion"]=current==null ? "" : VersionOf(current);
            return ViewState["originalVersion"] as string;
        }

        protected static void CheckVersion(DataRow row,string version)
        {
            N7Work.Check(VersionOf(row)==version,"Dữ liệu đã được cập nhật ở phiên khác. Hãy tải lại.");
        }
        protected string Value(string name,object fallback=null)
        {
            return Request.Form[name] ?? Convert.ToString(fallback,CultureInfo.InvariantCulture);
        }
        protected decimal DecimalValue(string name,decimal max)
        {
            decimal value;
            if(!decimal.TryParse(Request.Form[name],NumberStyles.AllowDecimalPoint,CultureInfo.InvariantCulture,out value)
                || value<0 || value>max || Math.Round(value,2)!=value)
                throw new ArgumentException("Kiểm tra giá trị số, tối đa hai chữ số thập phân.");
            return value;
        }
        internal void Change(string action,Action<N7Work> update,string redirect=null)
        {
            try
            {
                N7Work.Run(Session,action,update);
                Session["GymNotice"]=action+" thành công.";
                Response.Redirect(redirect ?? Request.Path);
            }
            catch(ArgumentException ex) { ErrorMessage=ex.Message; }
            catch(SqlException ex)
            {
                if(ex.Number==51000) ErrorMessage=ex.Message;
                else if(ex.Number==2601 || ex.Number==2627) ErrorMessage="Dữ liệu bị trùng. Hãy kiểm tra lại.";
                else ReportDatabaseError(ex);
            }
            if(ErrorMessage!=null) AdminLog.Add(Session,action,"Không lưu thay đổi.",false);
        }
    }
}
