using System;
using System.Data;
using System.Linq;
using System.Collections.Generic;

namespace n7_phonggym
{
    public partial class TaiKhoanNV : WorkPage
    {
        protected override bool RequiresAdmin { get { return true; } }
        protected DataRow Staff;
        protected DataTable Accounts;
        protected int AccountId;
        protected DataRow Account;
        protected readonly Dictionary<string,string> Roles=new Dictionary<string,string>{
            {"LeTan","Lễ tân"},{"PT","PT"},{"QuanLy","Quản lý"},{"KyThuat","Kỹ thuật"},
            {"KeToan","Kế toán"},{"Ca","Ca làm và tự chấm công"}};

        protected override void LoadAdmin()
        {
            Staff=Rows(@"SELECT n.HoTen,n.DangLam,h.ID_MNV AS HLV FROM NHAN_VIEN n
                LEFT JOIN HUAN_LUYEN_VIEN h ON h.ID_MNV=n.ID_MNV WHERE n.ID_MNV=@id",P("@id",Key)).AsEnumerable().SingleOrDefault();
            if(Staff==null) throw new ArgumentException("Không tìm thấy nhân viên.");
            Accounts=Rows(@"SELECT ID_TK,TenDangNhap,TrangThai,PhanHe,PhienBan FROM TAI_KHOAN
                WHERE ID_MNV=@id AND VaiTro=N'Nhân viên' ORDER BY ID_TK",P("@id",Key));
            AccountId=Number(Filter("tk"));
            if(AccountId==0 && Accounts.Rows.Count>0) AccountId=(int)Accounts.Rows[0][0];
            Account=Accounts.AsEnumerable().SingleOrDefault(r=>(int)r[0]==AccountId);
            if(AccountId>0 && Account==null) throw new ArgumentException("Không tìm thấy tài khoản.");
            string original=OriginalVersion(Account);
            if(ActionName==null) return;
            string action=ActionName=="lock"?"Khóa tài khoản":ActionName=="unlock"?"Mở khóa tài khoản":
                Account==null?"Cấp tài khoản nhân viên":"Cập nhật tài khoản nhân viên";
            Change(action,work=>
            {
                var n=work.One("SELECT DangLam FROM NHAN_VIEN WHERE ID_MNV=@p0",Key);
                N7Work.Check((bool)n[0] || ActionName=="lock","Nhân viên đã nghỉ việc.");
                work.Detail="Nhân viên #"+Key;
                if(AccountId>0)
                    CheckVersion(work.One(@"SELECT PhienBan FROM TAI_KHOAN WHERE ID_TK=@p0 AND ID_MNV=@p1
                        AND VaiTro=N'Nhân viên'",AccountId,Key),original);
                else
                    N7Work.Check(work.Query("SELECT ID_TK FROM TAI_KHOAN WHERE ID_MNV=@p0 AND VaiTro=N'Nhân viên'",Key)
                        .Rows.Count==0,"Nhân viên đã có tài khoản.");
                var role=ActionName=="save" ? FormText("role",15) : Convert.ToString(Account?["PhanHe"]);
                N7Work.Check(Roles.ContainsKey(role),"Chọn quyền truy cập.");
                if(role=="PT" && ActionName!="lock") work.One("SELECT ID_MNV FROM HUAN_LUYEN_VIEN WHERE ID_MNV=@p0",Key);
                if(AccountId>0 && (ActionName=="lock" || ActionName=="unlock"))
                {
                    work.Execute("UPDATE TAI_KHOAN SET TrangThai=@p0 WHERE ID_TK=@p1",ActionName=="unlock",AccountId);
                    return;
                }
                N7Work.Check(ActionName=="save","Yêu cầu không hợp lệ.");
                string password=Request.Form["password"] ?? "";
                N7Work.Check((AccountId>0 && password=="") || (password.Length>=12 && password.Length<=128 &&
                    !string.IsNullOrWhiteSpace(password)),"Mật khẩu cần từ 12 đến 128 ký tự.");
                string hash=password==""?null:AdminPassword.Hash(password);
                if(AccountId==0)
                {
                    string login=FormText("login",50);
                    N7Work.Check(login.Length>=3 && !login.Any(char.IsWhiteSpace),"Tên đăng nhập từ 3 ký tự và không có khoảng trắng.");
                    work.Execute(@"INSERT TAI_KHOAN(TenDangNhap,MatKhau,VaiTro,ID_MNV,PhanHe,TrangThai,NgayTao)
                        VALUES(@p0,@p1,N'Nhân viên',@p2,@p3,1,GETDATE())",login,hash,Key,role);
                }
                else work.Execute("UPDATE TAI_KHOAN SET PhanHe=@p0,MatKhau=COALESCE(@p1,MatKhau) WHERE ID_TK=@p2",role,hash,AccountId);
            },"TaiKhoanNV.aspx?id="+Key+"&tk="+AccountId);
        }
    }
}
