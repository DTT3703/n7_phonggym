using System;
using System.Data;
using System.Linq;

namespace n7_phonggym
{
    public partial class CaTap : WorkPage
    {
        protected DataTable Plans, Groups, Review;
        protected DataRow Current;

        protected override void LoadAdmin()
        {
            Plans=Rows("SELECT ID_MGT,TenGoiTap,SoLuotPT FROM GOI_TAP ORDER BY TenGoiTap");
            Groups=Rows(@"SELECT c.*,g.TenGoiTap,g.SoLuotPT FROM CHI_TIET_DANG_KI c
                JOIN GOI_TAP g ON g.ID_MGT=c.ID_MGT ORDER BY c.ID_CTG DESC");
            Current=Groups.AsEnumerable().SingleOrDefault(r=>(int)r["ID_CTG"]==Key);
            if(Key!=0 && Current==null) throw new ArgumentException("Không tìm thấy ca tập.");
            string original=OriginalVersion(Current);
            Review=Rows(@"SELECT d.*,h.HoTen,c.TenChiTietGoi,g.SoLuotPT FROM LK_DANG_KY d
                JOIN HOI_VIEN h ON h.ID_MHV=d.ID_MHV JOIN CHI_TIET_DANG_KI c ON c.ID_CTG=d.ID_CTG
                JOIN GOI_TAP g ON c.ID_MGT=g.ID_MGT WHERE d.LuotPTCon IS NULL AND d.TrangThai=N'Đang hiệu lực'
                AND d.NgayHetHan>=CONVERT(date,GETDATE())");
            if(ActionName=="review")
                Change("Đối soát lượt PT",work=>
                {
                    int n;
                    int member=Number(Filter("hv")),group=Number(Filter("ca"));
                    N7Work.Check(int.TryParse(Request.Form["remaining"],out n) && n>=0 &&
                        work.Execute(@"UPDATE d SET LuotPTCon=@p0 FROM LK_DANG_KY d JOIN CHI_TIET_DANG_KI c ON c.ID_CTG=d.ID_CTG
                            JOIN GOI_TAP g ON c.ID_MGT=g.ID_MGT WHERE d.ID_CTG=@p1 AND d.ID_MHV=@p2 AND d.LuotPTCon IS NULL
                            AND @p0<=d.SoLuotConLai AND @p0<=g.SoLuotPT",n,group,member)==1,"Số lượt vượt giới hạn hoặc đã đối soát.");
                    work.Detail="HV #"+member+" · ca #"+group+" · "+n+" lượt PT";
                });
            if(ActionName=="save")
                Change(Key==0?"Tạo ca tập":"Sửa ca tập",work=>
                {
                    string name=FormText("name",100);
                    int capacity=RequiredId("capacity"),group=Key;
                    int plan=Current==null ? RequiredId("plan") : (int)Current["ID_MGT"];
                    work.One("SELECT ID_MGT FROM GOI_TAP WHERE ID_MGT=@p0",plan);
                    N7Work.Check(work.Query(@"SELECT ID_CTG FROM CHI_TIET_DANG_KI WHERE ID_MGT=@p0
                        AND TenChiTietGoi=@p1 AND ID_CTG<>@p2",plan,name,group).Rows.Count==0,"Tên ca đã có trong gói này.");
                    if(group==0)
                    {
                        group=(int)work.One("SELECT ISNULL(MAX(ID_CTG),0)+1 FROM CHI_TIET_DANG_KI WITH(UPDLOCK,HOLDLOCK)")[0];
                        work.Execute(@"INSERT CHI_TIET_DANG_KI(ID_CTG,ID_MGT,TenChiTietGoi,SoLuongHVToiDa)
                            VALUES(@p0,@p1,@p2,@p3)",group,plan,name,capacity);
                    }
                    else
                    {
                        CheckVersion(work.One("SELECT PhienBan FROM CHI_TIET_DANG_KI WHERE ID_CTG=@p0",group),original);
                        N7Work.Check((int)work.One(@"SELECT COUNT(*) FROM LK_DANG_KY WHERE ID_CTG=@p0 AND
                            TrangThai=N'Đang hiệu lực' AND NgayHetHan>=CONVERT(date,GETDATE())",group)[0]<=capacity &&
                            work.Query("SELECT TOP 1 ID_Buoi FROM LK_LICH_TAP WHERE ID_CTG=@p0 AND TinhTrang=N'Đã đặt' AND SoLuongHV>@p1",
                            group,capacity).Rows.Count==0,"Sức chứa thấp hơn số hội viên đã đăng ký hoặc đã đặt lịch.");
                        work.Execute(@"UPDATE CHI_TIET_DANG_KI SET TenChiTietGoi=@p0,SoLuongHVToiDa=@p1,MoDangKy=@p2 WHERE ID_CTG=@p3",
                            name,capacity,Request.Form["open"]=="yes",group);
                    }
                    work.Detail="Ca #"+group+" · gói #"+plan;
                });
        }
    }
}
