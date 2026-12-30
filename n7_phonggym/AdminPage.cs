using System;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Web;

namespace n7_phonggym
{
    public abstract class AdminPage : GymAdminPage
    {
        protected override bool RequiresAdmin { get { return true; } }
        protected int UserId { get { return (int)Session["ID_TK"]; } }
        protected string FormText(string key,int limit,bool required=true)
        {
            return AdminInput.Text(Request.Form[key],limit,required);
        }
        protected string Filter(string key,int limit=100)
        {
            return AdminInput.Text(Request.QueryString[key],limit,false);
        }
        protected static DataTable Rows(string sql,params SqlParameter[] parameters)
        {
            using(var db=Connection())
            using(var cmd=new SqlCommand(sql,db))
            using(var adapter=new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddRange(parameters);
                var table=new DataTable();
                adapter.Fill(table);
                return table;
            }
        }
        protected static SqlParameter P(string key,object value)
        {
            return new SqlParameter(key,value??DBNull.Value);
        }
        protected static SqlParameter ImageParameter(object value)
        {
            return new SqlParameter("@image",SqlDbType.VarBinary,-1){ Value=value??DBNull.Value };
        }
        protected static void Write(string sql,params SqlParameter[] parameters)
        {
            using(var db=Connection())
            using(var cmd=new SqlCommand(sql,db))
            {
                cmd.Parameters.AddRange(parameters);
                db.Open();
                try
                {
                    if(cmd.ExecuteNonQuery()==0) throw new ArgumentException("Dữ liệu đã thay đổi. Hãy tải lại trước khi lưu.");
                }
                catch(SqlException ex) when(ex.Number==2627 || ex.Number==2601)
                { throw new ArgumentException("Dữ liệu đã tồn tại hoặc yêu cầu đã được ghi nhận."); }
            }
        }
        protected override void LoadContent()
        {
            if (!Gym.Table.Columns.Contains("MoTa"))
                throw new ArgumentException("Cần chạy database/upgrade.sql trên CSDL đã chọn trước khi sử dụng.");
            if(!IsPostBack) ViewState["request"]=Guid.NewGuid();
            LoadAdmin();
        }
        protected abstract void LoadAdmin();
    }

    internal static class AdminPassword
    {
        private const string Prefix="N7$PBKDF2-SHA256$600000$";
        public static string Stamp(string stored)
        {
            using(var sha=SHA256.Create())
                return Convert.ToBase64String(sha.ComputeHash(System.Text.Encoding.UTF8.GetBytes(stored)));
        }
        public static string Hash(string password)
        {
            using(var kdf=new Rfc2898DeriveBytes(password,16,600000,HashAlgorithmName.SHA256))
                return Prefix+Convert.ToBase64String(kdf.Salt)+"$"+Convert.ToBase64String(kdf.GetBytes(32));
        }
        public static bool Matches(string password,string stored)
        {
            // Mã ngẫu nhiên của bộ cài SQL. Mật khẩu người dùng tự đặt vẫn dùng PBKDF2.
            const string initial = "N7$INIT$";
            if (stored.StartsWith(initial,StringComparison.Ordinal))
            {
                if (stored.Length != initial.Length+64 || password==null || password.Length!=32)
                    return false;
                foreach (char ch in password)
                    if (!(ch>='0' && ch<='9') && !(ch>='A' && ch<='F')) return false;
                using (var sha=SHA256.Create())
                {
                    var hash=sha.ComputeHash(System.Text.Encoding.ASCII.GetBytes(password));
                    const string hex="0123456789ABCDEF";
                    int diff=0;
                    for (int i=0;i<hash.Length;i++)
                    {
                        diff|=stored[initial.Length+2*i]^hex[hash[i]>>4];
                        diff|=stored[initial.Length+2*i+1]^hex[hash[i]&15];
                    }
                    return diff==0;
                }
            }
            if (!stored.StartsWith(Prefix,StringComparison.Ordinal))
                return !stored.StartsWith("N7$PBKDF2-",StringComparison.Ordinal) &&
                    string.Equals(password,stored,StringComparison.Ordinal);
            var parts=stored.Substring(Prefix.Length).Split('$');
            if(parts.Length!=2) return false;
            try
            {
                var salt=Convert.FromBase64String(parts[0]);
                var expected=Convert.FromBase64String(parts[1]);
                if(salt.Length!=16 || expected.Length!=32) return false;
                using(var kdf=new Rfc2898DeriveBytes(password,salt,600000,HashAlgorithmName.SHA256))
                {
                    var actual=kdf.GetBytes(32);
                    int difference=0;
                    for(int i=0;i<32;i++) difference|=actual[i]^expected[i];
                    return difference==0;
                }
            }
            catch(FormatException) { return false; }
        }
    }
}
