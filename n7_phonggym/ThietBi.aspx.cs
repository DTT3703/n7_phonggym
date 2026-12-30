using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

namespace n7_phonggym
{
    public partial class ThietBi : AdminPage
    {
        protected override bool RequiresAdmin { get { return false; } }
        protected readonly string[] States={"Đang hoạt động","Đang bảo trì","Bị hỏng","Ngừng sử dụng"};
        protected DataTable Devices, History, Totals;
        protected DataRow Device;
        protected string Mode, Keyword, Status;
        protected int DeviceId;
        protected override void OnPreInit(EventArgs e)
        {
            base.OnPreInit(e);
            // Dùng cùng kiểm tra quyền với trang thiết bị, chỉ tải ảnh cho hàng đang xem.
            if (Request.HttpMethod != "GET" || Request.QueryString["mode"] != "photo") return;
            int id;
            byte[] photo = null;
            if (int.TryParse(Request.QueryString["id"], out id) && id > 0)
            {
                var rows = Rows("SELECT HinhAnh FROM dbo.THIET_BI WHERE ID_TB=@id", P("@id", id));
                if (rows.Rows.Count == 1) photo = rows.Rows[0][0] as byte[];
            }
            if (photo == null)
                Response.StatusCode = 404;
            else
            {
                Response.ContentType = "image/png";
                Response.BinaryWrite(photo);
            }
            Response.End();
        }

        protected string Value(string key)
        {
            if(IsPostBack && Request.Form[key]!=null) return Request.Form[key];
            if(Device==null || !Device.Table.Columns.Contains(key)) return "";
            return Device[key] is DateTime ? AdminStats.Iso((DateTime)Device[key]) : Convert.ToString(Device[key]);
        }
        protected override void LoadAdmin()
        {
            Mode=Filter("mode");
            Keyword=Filter("q");
            Status=Filter("state");
            int.TryParse(Filter("id"),out DeviceId);
            if(!IsPostBack) ViewState["device"]=DeviceId;
            if(DeviceId>0)
            {
                var data=Rows("SELECT * FROM dbo.THIET_BI WHERE ID_TB=@id",P("@id",DeviceId));
                if(data.Rows.Count!=1) throw new ArgumentException("Không tìm thấy thiết bị.");
                Device=data.Rows[0];
                if(!IsPostBack) ViewState["deviceVersion"]=Device["PhienBan"];
                History=Rows(@"SELECT b.*,t.TenDangNhap FROM dbo.BAO_TRI_THIET_BI b JOIN dbo.TAI_KHOAN t ON b.ID_TK=t.ID_TK
                    WHERE ID_TB=@id ORDER BY NgayBaoTri DESC,ID_BT DESC",P("@id",DeviceId));
            }
            else if(Mode!="new")
            {
                Totals=Rows("SELECT TinhTrang,COUNT(*) AS N FROM dbo.THIET_BI GROUP BY TinhTrang");
                Devices=Rows(@"SELECT ID_TB,MaTB,TenTB,LoaiTB,ViTri,TinhTrang,SoSeri,
                    CAST(CASE WHEN HinhAnh IS NULL THEN 0 ELSE 1 END AS bit) AS CoAnh FROM dbo.THIET_BI
                    WHERE (@state=N'' OR TinhTrang=@state) AND (@q=N'' OR CHARINDEX(@q,CONCAT(MaTB,' ',TenTB,' ',LoaiTB,' ',SoSeri,' ',ViTri))>0)
                    ORDER BY ID_TB DESC",P("@state",Status),P("@q",Keyword));
                return;
            }
            if(!IsPostBack || Request.Form["action"]==null) return;
            string action=Request.Form["action"];
            string description=action=="maintain"?"Bảo trì thiết bị":action=="stop"?"Ngừng sử dụng":Device==null?"Thêm thiết bị":"Sửa thiết bị";
            try
            {
                if(!Equals(ViewState["device"],DeviceId)) throw new ArgumentException("Hãy mở đúng thiết bị.");
                if(action=="save") SaveDevice();
                else if(Device!=null && action=="stop")
                    Write("UPDATE dbo.THIET_BI SET TinhTrang=N'Ngừng sử dụng' WHERE ID_TB=@id AND PhienBan=@stamp",
                        P("@id",DeviceId),Stamp());
                else if(Device!=null && action=="maintain") Maintain();
                else throw new ArgumentException("Thao tác không hợp lệ.");
                AdminLog.Add(Session,description,Device==null?"Đã thêm thiết bị.":"Thiết bị #"+DeviceId);
                Session["GymNotice"]="Đã lưu thay đổi thiết bị.";
                Response.Redirect("ThietBi.aspx"+(DeviceId>0?"?id="+DeviceId:""));
            }
            catch(ArgumentException ex)
            {
                AdminLog.Add(Session,description,"Không lưu thay đổi.",false);
                ErrorMessage=ex.Message;
            }
        }
        private SqlParameter Stamp()
        {
            return new SqlParameter("@stamp",SqlDbType.Timestamp){Value=ViewState["deviceVersion"]??DBNull.Value};
        }
        private decimal Amount(string key)
        {
            decimal value;
            if(!decimal.TryParse(FormText(key,15),NumberStyles.None,CultureInfo.InvariantCulture,out value))
                throw new ArgumentException("Số tiền phải là số nguyên không âm, tối đa 15 chữ số.");
            return value;
        }
        private void SaveDevice()
        {
            DateTime date=AdminStats.ParseDate(FormText("NgayMua",10));
            if(date>Today || (Device!=null && History.AsEnumerable().Any(r=>(DateTime)r["NgayBaoTri"]<date)))
                throw new ArgumentException("Ngày mua không được sau hôm nay hoặc sau ngày bảo trì.");
            string state=FormText("TinhTrang",30);
            if(!States.Contains(state)) throw new ArgumentException("Tình trạng không hợp lệ.");
            Write(Device==null ? @"INSERT dbo.THIET_BI(MaTB,TenTB,LoaiTB,SoSeri,NgayMua,GiaMua,ViTri,TinhTrang,GhiChu,HinhAnh)
                VALUES(@code,@name,@type,NULLIF(@serial,''),@date,@price,@place,@state,@note,@image)" :
                @"UPDATE dbo.THIET_BI SET MaTB=@code,TenTB=@name,LoaiTB=@type,SoSeri=NULLIF(@serial,''),
                NgayMua=@date,GiaMua=@price,ViTri=@place,TinhTrang=@state,GhiChu=@note,HinhAnh=@image
                WHERE ID_TB=@id AND PhienBan=@stamp",
                P("@code",FormText("MaTB",30)),P("@name",FormText("TenTB",100)),P("@type",FormText("LoaiTB",80)),
                P("@serial",FormText("SoSeri",80,false)),new SqlParameter("@date",SqlDbType.Date){Value=date},
                P("@price",Amount("GiaMua")),P("@place",FormText("ViTri",100)),P("@state",state),
                P("@note",FormText("GhiChu",500,false)),ImageParameter(AdminInput.ImageFile(Request,"HinhAnh",Device==null?null:Device["HinhAnh"])),
                P("@id",DeviceId),Stamp());
        }
        private void Maintain()
        {
            DateTime day=AdminStats.ParseDate(FormText("NgayBaoTri",10));
            string next=FormText("NgayTiepTheo",10,false);
            DateTime? due=next==""?(DateTime?)null:AdminStats.ParseDate(next);
            if(day>Today || day<(DateTime)Device["NgayMua"] || due<=day)
                throw new ArgumentException("Ngày bảo trì phải từ ngày mua đến hôm nay. Lần tiếp theo phải sau lần này.");
            Write(@"INSERT dbo.BAO_TRI_THIET_BI(ID_TB,NgayBaoTri,NoiDung,ChiPhi,NgayTiepTheo,ID_TK,MaYeuCau)
                SELECT ID_TB,@day,@note,@cost,@next,@user,@request FROM dbo.THIET_BI
                WHERE ID_TB=@id AND PhienBan=@stamp AND TinhTrang<>N'Ngừng sử dụng'",
                P("@id",DeviceId),Stamp(),new SqlParameter("@day",SqlDbType.Date){Value=day},P("@note",FormText("NoiDung",500)),
                P("@cost",Amount("ChiPhi")),new SqlParameter("@next",SqlDbType.Date){Value=(object)due??DBNull.Value},
                P("@user",UserId),P("@request",ViewState["request"]));
        }
    }
}
