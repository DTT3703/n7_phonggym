using System;
using System.Data;
using System.Data.SqlClient;

namespace n7_phonggym
{
    public partial class HoSoAdmin : AdminPage
    {
        protected override void LoadAdmin()
        {
            if(!IsPostBack && !AdminProfile.IsNull("ID_TK")) ViewState["adminProfileVersion"]=AdminProfile["PhienBan"];
            if(!IsPostBack || Request.Form["action"]==null) return;
            try
            {
                if(Request.Form["action"]=="profile")
                {
                    var stamp=ViewState["adminProfileVersion"] as byte[];
                    Write(stamp==null ? @"INSERT dbo.HO_SO_ADMIN(ID_TK,HoTen,Email,DienThoai,AnhDaiDien)
                        VALUES(@id,@name,@email,@phone,@image)" :
                        @"UPDATE dbo.HO_SO_ADMIN SET HoTen=@name,Email=@email,DienThoai=@phone,AnhDaiDien=@image
                        WHERE ID_TK=@id AND PhienBan=@version",
                        P("@id",UserId),P("@name",FormText("HoTen",100)),
                        P("@email",AdminInput.Email(FormText("Email",150,false))),
                        P("@phone",AdminInput.Phone(FormText("DienThoai",25,false))),
                        ImageParameter(AdminInput.ImageFile(Request,"Avatar",AdminProfile["AnhDaiDien"])),
                        new SqlParameter("@version",SqlDbType.Timestamp){ Value=(object)stamp??DBNull.Value });
                    AdminLog.Add(Session,"Cập nhật hồ sơ","Đã lưu thông tin cá nhân.");
                    Saved("Đã cập nhật hồ sơ Admin.");
                }
                if(Request.Form["action"]=="password")
                {
                    string current=Request.Form["current"]??"", next=Request.Form["newPassword"]??"";
                    if(current.Length==0 || current.Length>128 || next.Length<8 || next.Length>128 ||
                        string.IsNullOrWhiteSpace(next) || current==next)
                        throw new ArgumentException("Nhập mật khẩu hiện tại và mật khẩu mới khác mật khẩu cũ, từ 8 đến 128 ký tự.");
                    if(next!=Request.Form["repeat"]) throw new ArgumentException("Xác nhận mật khẩu chưa khớp.");
                    var account=Rows("SELECT MatKhau FROM dbo.TAI_KHOAN WHERE ID_TK=@id AND VaiTro='Admin' AND TrangThai=1",P("@id",UserId));
                    if(account.Rows.Count!=1 || !AdminPassword.Matches(current,(string)account.Rows[0][0]))
                        throw new ArgumentException("Mật khẩu hiện tại không đúng.");
                    string hash=AdminPassword.Hash(next);
                    Write(@"UPDATE dbo.TAI_KHOAN SET MatKhau=@hash WHERE ID_TK=@id AND VaiTro='Admin' AND TrangThai=1
                        AND CONVERT(varbinary(256),MatKhau)=CONVERT(varbinary(256),@previous)",
                        P("@hash",hash),P("@id",UserId),P("@previous",account.Rows[0][0]));
                    Session["AdminStamp"]=AdminPassword.Stamp(hash);
                    AdminLog.Add(Session,"Đổi mật khẩu","Đã cập nhật thông tin xác thực.");
                    Saved("Đã đổi mật khẩu Admin.");
                }
            }
            catch(ArgumentException ex)
            {
                AdminLog.Add(Session,Request.Form["action"]=="profile"?"Cập nhật hồ sơ":"Đổi mật khẩu","Từ chối thay đổi.",false);
                ErrorMessage=ex.Message;
            }
        }
    }
}
