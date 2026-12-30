using System;
using System.Data;
using System.Globalization;

namespace n7_phonggym
{
    public partial class CaLam : WorkPage
    {
        protected DataTable Staff, Shifts, Pay;
        protected DateTime Start;
        protected int Employee;
        protected bool All { get { return Manager || (string)Session["PhanHe"]=="KeToan"; } }
        protected override void LoadAdmin()
        {
            if(!DateTime.TryParseExact(Filter("month")+"-01","yyyy-MM-dd",CultureInfo.InvariantCulture,
                DateTimeStyles.None,out Start) || Start.Year<1753 || Start.Year>9998)
                Start=new DateTime(Today.Year,Today.Month,1);
            Employee=All ? Number(Filter("nv")) : StaffId;
            Staff=Rows("SELECT ID_MNV,HoTen,DangLam FROM NHAN_VIEN WHERE @id=0 OR ID_MNV=@id ORDER BY HoTen",P("@id",All?0:StaffId));
            Shifts=Rows(@"SELECT c.*,n.HoTen FROM CA_LAM c JOIN NHAN_VIEN n ON c.ID_MNV=n.ID_MNV
                WHERE (@id=0 OR n.ID_MNV=@id) AND c.BatDau>=@a AND c.BatDau<@b ORDER BY c.BatDau",
                P("@id",Employee),P("@a",Start),P("@b",Start.AddMonths(1)));
            Pay=Rows(@"SELECT n.ID_MNV,n.HoTen,c.SoCa,ISNULL(c.Luong,0) Luong,ISNULL(c.Thuong,0) Thuong,
                l.SoBuoi,ISNULL(l.TienDay,0) TienDay,ISNULL(l.HoaHong,0) HoaHong
                FROM NHAN_VIEN n OUTER APPLY (SELECT COUNT(*) SoCa,SUM(TienCa) Luong,SUM(Thuong) Thuong FROM CA_LAM
                    WHERE ID_MNV=n.ID_MNV AND GioRa IS NOT NULL AND Huy=0 AND BatDau>=@a AND BatDau<@b) c
                OUTER APPLY (SELECT COUNT(*) SoBuoi,SUM(TienDay) TienDay,SUM(HoaHong) HoaHong FROM LK_LICH_TAP
                    WHERE ID_MNV=n.ID_MNV AND TinhTrang=N'Hoàn thành' AND NgayTap>=@a AND NgayTap<@b) l
                WHERE (@id=0 OR n.ID_MNV=@id) AND (n.DangLam=1 OR c.SoCa+l.SoBuoi>0) ORDER BY n.HoTen",
                P("@id",Employee),P("@a",Start),P("@b",Start.AddMonths(1)));
            if(ActionName==null) return;
            string[] parts=ActionName.Split(':');
            string action=parts[0];
            DateTime month=Start;
            DateTime requested;
            if(action=="new" && DateTime.TryParseExact(Request.Form["begin"],"yyyy-MM-ddTHH:mm",CultureInfo.InvariantCulture,DateTimeStyles.None,out requested))
                month=requested;
            Change(action=="new"?"Phân ca":action=="in"?"Vào ca":action=="out"?"Ra ca":"Hủy ca",work=>
            {
                if(action=="new" && Manager)
                {
                    int employee=RequiredId("employee");
                    DateTime from=When("begin"),to=When("end");
                    N7Work.Check(from>=Today && to>from && to>Convert.ToDateTime(Gym["BayGio"]) &&
                        to-from<=TimeSpan.FromHours(24),"Ca làm phải còn hiệu lực, dài tối đa 24 giờ.");
                    work.One("SELECT ID_MNV FROM NHAN_VIEN WHERE DangLam=1 AND ID_MNV=@p0",employee);
                    N7Work.Check(work.Query(@"SELECT ID FROM CA_LAM WHERE ID_MNV=@p0 AND Huy=0 AND BatDau<@p1 AND KetThuc>@p2",
                        employee,to,from).Rows.Count==0,"Trùng giờ với ca làm khác của nhân viên.");
                    work.Execute(@"INSERT CA_LAM(ID_MNV,BatDau,KetThuc,TienCa,Thuong) VALUES(@p0,@p1,@p2,@p3,@p4)",
                        employee,from,to,DecimalValue("wage",9999999999.99m),DecimalValue("bonus",9999999999.99m));
                    work.Detail="NV #"+employee+" · "+from.ToString("dd/MM/yyyy HH:mm");
                    return;
                }
                N7Work.Check(parts.Length==3,"Chọn ca làm.");
                int id=Number(parts[1]);
                var r=work.One("SELECT * FROM CA_LAM WHERE ID=@p0 AND Huy=0 AND GioRa IS NULL",id);
                CheckVersion(r,parts[2]);
                N7Work.Check(Manager || StaffId==(int)r["ID_MNV"],"Không thể chấm công thay người khác.");
                work.Detail="Ca làm #"+id;
                int changed=0;
                if(action=="cancel" && Manager)
                    changed=work.Execute("UPDATE CA_LAM SET Huy=1 WHERE ID=@p0 AND GioVao IS NULL",id);
                if(action=="in")
                    changed=work.Execute(@"UPDATE CA_LAM SET GioVao=SYSDATETIME() WHERE ID=@p0 AND GioVao IS NULL
                        AND GETDATE()>=BatDau AND GETDATE()<KetThuc",id);
                if(action=="out")
                    changed=work.Execute("UPDATE CA_LAM SET GioRa=SYSDATETIME() WHERE ID=@p0 AND GioVao IS NOT NULL",id);
                N7Work.Check(changed==1,"Kiểm tra trạng thái ca. Chỉ được vào ca trong giờ làm việc.");
            },"CaLam.aspx?month="+month.ToString("yyyy-MM")+"&nv="+(ActionName=="new"?0:Employee));
        }

        private DateTime When(string name)
        {
            DateTime value;
            if(!DateTime.TryParseExact(FormText(name,16),"yyyy-MM-ddTHH:mm",CultureInfo.InvariantCulture,
                DateTimeStyles.None,out value) || value.Year<1753 || value.Year>9998)
                throw new ArgumentException("Ngày giờ không hợp lệ.");
            return value;
        }
        protected static string Clock(object date)
        {
            return date==DBNull.Value?"—":((DateTime)date).ToString("dd/MM HH:mm");
        }
    }
}
