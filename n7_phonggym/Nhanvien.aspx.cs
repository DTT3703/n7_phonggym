using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace n7_phonggym
{
    public partial class NhanVien : StaffPage
    {
        private const string ROLE_NV = "NV";
        private const string ROLE_HLV = "HLV";
        private const string ROLE_PT = "PT";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDataNhanVien();
                LoadThongKe();
            }
        }

        // =====================================================================
        //  TIỆN ÍCH
        // =====================================================================
        private void ShowMessage(string text, bool ok)
        {
            lblMessage.Visible = true;
            lblMessage.CssClass = "alert " + (ok ? "alert-success" : "alert-danger") + " d-block";
            lblMessage.Text = HttpUtility.HtmlEncode(text);
        }

        // Lỗi trong modal: giữ modal mở để người dùng sửa
        private void ShowModalError(string text)
        {
            lblModalError.Visible = true;
            lblModalError.Text = HttpUtility.HtmlEncode(text);
            OpenModal();
        }

        // Mở modal sau khi trang tải xong (script này chạy trước khối <script> cuối trang,
        // nên phải đợi sự kiện load rồi mới gọi showNhanVienModal)
        private void OpenModal()
        {
            ClientScript.RegisterStartupScript(GetType(), "openModal",
                "window.addEventListener('load', function () { try { showNhanVienModal(); } catch (e) { console.error(e); } });", true);
        }

        private static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        private static void Exec(SqlConnection con, SqlTransaction tx, string sql, params SqlParameter[] ps)
        {
            using (var cmd = new SqlCommand(sql, con, tx))
            {
                cmd.Parameters.AddRange(ps);
                cmd.ExecuteNonQuery();
            }
        }

        private static bool TryDecimal(string s, out decimal v)
        {
            return decimal.TryParse((s ?? "").Trim(), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out v) && decimal.Round(v,2)==v;
        }

        private static string DecToText(object o)
        {
            return (o == null || o == DBNull.Value) ? "" : Convert.ToDecimal(o).ToString("0.##", CultureInfo.InvariantCulture);
        }

        private static string ErrorText(SqlException ex)
        {
            switch (ex.Number)
            {
                case 51000: return ex.Message;
                case 2627:
                case 2601: return "Dữ liệu bị trùng khoá chính.";
                case 547: return "Dữ liệu vi phạm ràng buộc (khoá ngoại hoặc điều kiện kiểm tra).";
                case 4060:
                case 18456:
                case -1: case 53: return "Không thể kết nối cơ sở dữ liệu.";
                default: return "Không lưu được dữ liệu. Kiểm tra kết nối và phiên bản CSDL.";
            }
        }

        // Dùng trong aspx để tô màu nhãn vai trò
        protected string BadgeClass(object vaiTro)
        {
            switch (Convert.ToString(vaiTro))
            {
                case "PT chuyên gia": return "bg-warning text-dark";
                case "Huấn luyện viên": return "bg-primary";
                default: return "bg-secondary";
            }
        }

        // =====================================================================
        //  XEM DANH SÁCH / TÌM KIẾM / LỌC / PHÂN TRANG
        // =====================================================================
        private string BuildListSql(bool boDau)
        {
            // boDau = true: tìm không phân biệt hoa/thường và dấu (gõ "dang quoc huy" vẫn ra "Đặng Quốc Huy")
            string collate = boDau ? " COLLATE Latin1_General_100_CI_AI" : "";

            var sql = new StringBuilder(@"
SELECT nv.ID_MNV, nv.DangLam, nv.PhienBan, tk.TrangThaiTK,
       CASE WHEN h.ID_MNV IS NOT NULL OR EXISTS(SELECT 1 FROM LK_LICH_TAP l WHERE l.ID_MNV=nv.ID_MNV)
            THEN 1 ELSE 0 END AS CoLichDay, nv.HoTen, nv.NgaySinh, nv.GioiTinh, nv.TrinhDo, nv.ChuyenMon,
       h.GiaBieuDay, h.HeSoHoaHong, p.PhuCapVIP, p.HeSoKinhNghiem,
       CASE WHEN p.ID_MNV IS NOT NULL THEN N'PT chuyên gia'
            WHEN h.ID_MNV IS NOT NULL THEN N'Huấn luyện viên'
            ELSE N'Nhân viên' END AS VaiTro
FROM NHAN_VIEN nv
LEFT JOIN HUAN_LUYEN_VIEN h ON h.ID_MNV = nv.ID_MNV
LEFT JOIN PT_CHUYEN_GIA  p ON p.ID_MNV = nv.ID_MNV
OUTER APPLY (
    SELECT MAX(CONVERT(int,t.TrangThai)) TrangThaiTK FROM TAI_KHOAN t
    WHERE t.ID_MNV=nv.ID_MNV AND t.VaiTro=N'Nhân viên'
) tk
WHERE (nv.ID_MNV=@id OR REPLACE(REPLACE(nv.HoTen,N'Đ',N'D'),N'đ',N'd')" + collate + @" LIKE @K
    OR REPLACE(REPLACE(nv.ChuyenMon,N'Đ',N'D'),N'đ',N'd')" + collate + @" LIKE @K
    OR REPLACE(REPLACE(nv.TrinhDo,N'Đ',N'D'),N'đ',N'd')" + collate + @" LIKE @K)");

            switch (ddlLocVaiTro.SelectedValue)
            {
                case ROLE_NV: sql.Append(" AND h.ID_MNV IS NULL"); break;
                case ROLE_HLV: sql.Append(" AND h.ID_MNV IS NOT NULL AND p.ID_MNV IS NULL"); break;
                case ROLE_PT: sql.Append(" AND p.ID_MNV IS NOT NULL"); break;
            }
            if (ddlCongViec.SelectedValue!="ALL")
                sql.Append(ddlCongViec.SelectedValue=="OFF" ? " AND nv.DangLam=0" : " AND nv.DangLam=1");
            switch(ddlTaiKhoan.SelectedValue)
            {
                case "NONE": sql.Append(" AND tk.TrangThaiTK IS NULL"); break;
                case "0": sql.Append(" AND tk.TrangThaiTK=0"); break;
                case "1": sql.Append(" AND tk.TrangThaiTK=1"); break;
            }
            sql.Append(" ORDER BY nv.ID_MNV");
            return sql.ToString();
        }

        private DataTable QueryList(bool boDau)
        {
            var dt = new DataTable();
            using (var con = GymDatabase.CreateConnection())
            using (var da = new SqlDataAdapter(BuildListSql(boDau), con))
            {
                string term=txtSearch.Text.Trim();
                if(term.StartsWith("NV",StringComparison.OrdinalIgnoreCase)) term=term.Substring(2);
                int code;
                da.SelectCommand.Parameters.Add("@id",SqlDbType.Int).Value=int.TryParse(term,out code) ? code : -1;
                da.SelectCommand.Parameters.Add("@K", SqlDbType.NVarChar, 200).Value = "%" + txtSearch.Text.Trim().Replace('đ','d').Replace('Đ','D').Replace("[","[[]").Replace("%","[%]").Replace("_","[_]") + "%";
                da.Fill(dt);
            }
            return dt;
        }

        private void LoadDataNhanVien()
        {
            DataTable dt;
            try
            {
                try
                {
                    dt = QueryList(true);   // thử tìm không dấu trước
                }
                catch (SqlException)
                {
                    dt = QueryList(false);  // collation không hỗ trợ -> tìm thường
                }
                gvNhanVien.DataSource = dt;
                gvNhanVien.DataBind();
            }
            catch (SqlException ex)
            {
                ShowMessage(ErrorText(ex), false);
            }
        }

        private void LoadThongKe()
        {
            const string sql = @"
SELECT (SELECT COUNT(*) FROM NHAN_VIEN WHERE DangLam=1),
       (SELECT COUNT(*) FROM HUAN_LUYEN_VIEN h JOIN NHAN_VIEN n ON n.ID_MNV=h.ID_MNV WHERE n.DangLam=1 AND NOT EXISTS (SELECT 1 FROM PT_CHUYEN_GIA p WHERE p.ID_MNV = h.ID_MNV)),
       (SELECT COUNT(*) FROM PT_CHUYEN_GIA p JOIN NHAN_VIEN n ON n.ID_MNV=p.ID_MNV WHERE n.DangLam=1)";
            try
            {
                using (var con = GymDatabase.CreateConnection())
                using (var cmd = new SqlCommand(sql, con))
                {
                    con.Open();
                    using (var r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            int tong = r.GetInt32(0), hlv = r.GetInt32(1), pt = r.GetInt32(2);
                            lblTong.Text = tong.ToString();
                            lblHLV.Text = hlv.ToString();
                            lblPT.Text = pt.ToString();
                            lblKhac.Text = (tong - hlv - pt).ToString();
                        }
                    }
                }
            }
            catch (SqlException) { /* lỗi kết nối đã được báo ở LoadDataNhanVien */ }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            gvNhanVien.PageIndex = 0;
            LoadDataNhanVien();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlLocVaiTro.SelectedIndex = ddlCongViec.SelectedIndex = ddlTaiKhoan.SelectedIndex = 0;
            gvNhanVien.PageIndex = 0;
            LoadDataNhanVien();
        }

        protected void ddlLocVaiTro_SelectedIndexChanged(object sender, EventArgs e)
        {
            gvNhanVien.PageIndex = 0;
            LoadDataNhanVien();
        }

        protected void gvNhanVien_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvNhanVien.PageIndex = e.NewPageIndex;
            LoadDataNhanVien();
        }

        protected void gvNhanVien_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;

            if (e.CommandName == "Sua") LoadForm(id);
            else if (e.CommandName == "TrangThai")
            {
                var row = (GridViewRow)((Control)e.CommandSource).NamingContainer;
                var key = gvNhanVien.DataKeys[row.RowIndex];
                DoiTrangThai(id, (byte[])key["PhienBan"], !(bool)key["DangLam"]);
            }
        }

        // =====================================================================
        //  MỞ FORM THÊM / SỬA
        // =====================================================================
        private void ClearForm()
        {
            ViewState.Remove("nvId");
            ViewState.Remove("nvVersion");
            txtHoTen.Text = txtNgaySinh.Text = txtTrinhDo.Text = txtChuyenMon.Text = "";
            txtGiaBieuDay.Text = txtHeSoHoaHong.Text = txtPhuCapVIP.Text = txtHeSoKinhNghiem.Text = "";
            ddlGioiTinh.SelectedIndex = 0;
            ddlVaiTro.SelectedValue = ROLE_NV;
            lblModalError.Visible = false;
            lblModalTitle.Text = "Thêm Nhân Viên / Huấn Luyện Viên Mới";
            btnSaveNhanVien.Text = "Lưu Nhân Viên";
        }

        // Nút "Thêm Nhân Viên Mới"
        protected void btnMoThem_Click(object sender, EventArgs e)
        {
            ClearForm();
            OpenModal();
        }

        // Nút "Sửa" trong bảng
        private void LoadForm(int id)
        {
            const string sql = @"
SELECT nv.PhienBan, nv.HoTen, nv.NgaySinh, nv.GioiTinh, nv.TrinhDo, nv.ChuyenMon,
       h.ID_MNV AS IsHLV, h.GiaBieuDay, h.HeSoHoaHong,
       p.ID_MNV AS IsPT, p.PhuCapVIP, p.HeSoKinhNghiem
FROM NHAN_VIEN nv
LEFT JOIN HUAN_LUYEN_VIEN h ON h.ID_MNV = nv.ID_MNV
LEFT JOIN PT_CHUYEN_GIA  p ON p.ID_MNV = nv.ID_MNV
WHERE nv.ID_MNV = @ID AND nv.DangLam=1";
            try
            {
                var dt = new DataTable();
                using (var con = GymDatabase.CreateConnection())
                using (var da = new SqlDataAdapter(sql, con))
                {
                    da.SelectCommand.Parameters.AddWithValue("@ID", id);
                    da.Fill(dt);
                }

                if (dt.Rows.Count == 0) { ShowMessage("Không tìm thấy nhân viên.", false); return; }
                DataRow r = dt.Rows[0];

                ClearForm();
                ViewState["nvId"] = id;
                ViewState["nvVersion"] = r["PhienBan"];
                txtHoTen.Text = Convert.ToString(r["HoTen"]);
                txtNgaySinh.Text = r["NgaySinh"] == DBNull.Value
                    ? "" : Convert.ToDateTime(r["NgaySinh"]).ToString("yyyy-MM-dd");

                string gt = Convert.ToString(r["GioiTinh"]);
                ddlGioiTinh.SelectedValue = ddlGioiTinh.Items.FindByValue(gt) != null ? gt : "Khác";
                txtTrinhDo.Text = Convert.ToString(r["TrinhDo"]);
                txtChuyenMon.Text = Convert.ToString(r["ChuyenMon"]);

                bool isPT = r["IsPT"] != DBNull.Value;
                bool isHLV = r["IsHLV"] != DBNull.Value;
                ddlVaiTro.SelectedValue = isPT ? ROLE_PT : (isHLV ? ROLE_HLV : ROLE_NV);
                txtGiaBieuDay.Text = DecToText(r["GiaBieuDay"]);
                txtHeSoHoaHong.Text = DecToText(r["HeSoHoaHong"]);
                txtPhuCapVIP.Text = DecToText(r["PhuCapVIP"]);
                txtHeSoKinhNghiem.Text = DecToText(r["HeSoKinhNghiem"]);

                lblModalTitle.Text = "Sửa Nhân Viên mã " + id;
                btnSaveNhanVien.Text = "Lưu Thay Đổi";
                OpenModal();
            }
            catch (SqlException ex)
            {
                ShowMessage(ErrorText(ex), false);
            }
            catch (Exception)
            {
                ShowMessage("Không mở được hồ sơ. Vui lòng tải lại trang.", false);
            }
        }

        // =====================================================================
        //  LƯU (THÊM MỚI HOẶC CẬP NHẬT)
        // =====================================================================
        protected void btnSaveNhanVien_Click(object sender, EventArgs e)
        {
            string hoTen = txtHoTen.Text.Trim();
            string trinhDo = txtTrinhDo.Text.Trim();
            string chuyenMon = txtChuyenMon.Text.Trim();
            string role = ddlVaiTro.SelectedValue;

            // ---- Kiểm tra dữ liệu ----
            if (hoTen.Length>100 || chuyenMon.Length>100 || trinhDo.Length>100) { ShowModalError("Mỗi trường tối đa 100 ký tự."); return; }
            if (hoTen.Length == 0) { ShowModalError("Vui lòng nhập họ tên."); return; }
            if (trinhDo.Length == 0) { ShowModalError("Vui lòng nhập trình độ."); return; }
            if (chuyenMon.Length == 0) { ShowModalError("Vui lòng nhập chuyên môn."); return; }

            DateTime ngaySinh;
            if (!DateTime.TryParseExact(txtNgaySinh.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out ngaySinh))
            { ShowModalError("Ngày sinh không hợp lệ."); return; }
            if (ngaySinh.Year < 1753) { ShowModalError("Hãy kiểm tra lại năm sinh."); return; }
            if (ngaySinh > DateTime.Today) { ShowModalError("Ngày sinh không được ở tương lai."); return; }

            decimal giaBD = 0, heSoHH = 0, phuCap = 0, heSoKN = 0;
            if (role == ROLE_HLV || role == ROLE_PT)
            {
                if (!TryDecimal(txtGiaBieuDay.Text, out giaBD) || giaBD < 0 || giaBD>9999999999.99m) { ShowModalError("Giá biểu dạy phải từ 0 đến 9.999.999.999,99."); return; }
                if (!TryDecimal(txtHeSoHoaHong.Text, out heSoHH) || heSoHH < 0 || heSoHH > 999.99m) { ShowModalError("Hệ số hoa hồng phải trong khoảng 0 – 999,99."); return; }
            }
            if (role == ROLE_PT)
            {
                if (!TryDecimal(txtPhuCapVIP.Text, out phuCap) || phuCap < 0 || phuCap>9999999999.99m) { ShowModalError("Phụ cấp VIP phải từ 0 đến 9.999.999.999,99."); return; }
                if (!TryDecimal(txtHeSoKinhNghiem.Text, out heSoKN) || heSoKN < 0 || heSoKN > 999.99m) { ShowModalError("Hệ số kinh nghiệm phải trong khoảng 0 – 999,99."); return; }
            }

            bool isNew = ViewState["nvId"] == null;

            // ---- Ghi CSDL trong một transaction ----
            try
            {
                using (var con = GymDatabase.CreateConnection())
                {
                    con.Open();
                    using (var tx = con.BeginTransaction())
                    {
                        try
                        {
                            var work = new N7Work(tx);
                            int id;
                            if (isNew)
                            {
                                // ID_MNV không phải IDENTITY nên tự cấp mã kế tiếp
                                using (var c = new SqlCommand("SELECT ISNULL(MAX(ID_MNV), 0) + 1 FROM NHAN_VIEN WITH (UPDLOCK, HOLDLOCK)", con, tx))
                                    id = Convert.ToInt32(c.ExecuteScalar());

                                Exec(con, tx,
                                    @"INSERT INTO NHAN_VIEN (ID_MNV, HoTen, NgaySinh, GioiTinh, TrinhDo, ChuyenMon)
                                      VALUES (@ID, @HoTen, @NgaySinh, @GioiTinh, @TrinhDo, @ChuyenMon)",
                                    P("@ID", id), P("@HoTen", hoTen), P("@NgaySinh", ngaySinh),
                                    P("@GioiTinh", ddlGioiTinh.SelectedValue), P("@TrinhDo", trinhDo), P("@ChuyenMon", chuyenMon));
                            }
                            else
                            {
                                id = (int)ViewState["nvId"];
                                Exec(con, tx,
                                    @"UPDATE NHAN_VIEN SET HoTen=@HoTen, NgaySinh=@NgaySinh, GioiTinh=@GioiTinh,
                                             TrinhDo=@TrinhDo, ChuyenMon=@ChuyenMon WHERE ID_MNV=@ID AND DangLam=1 AND PhienBan=@v;
                                      IF @@ROWCOUNT<>1 THROW 51000,N'Hồ sơ đã thay đổi. Hãy tải lại danh sách.',1;",
                                    P("@v",ViewState["nvVersion"]),
                                    P("@ID", id), P("@HoTen", hoTen), P("@NgaySinh", ngaySinh),
                                    P("@GioiTinh", ddlGioiTinh.SelectedValue), P("@TrinhDo", trinhDo), P("@ChuyenMon", chuyenMon));
                            }

                            // Vai trò: NV -> HLV -> PT chuyên gia
                            if (role == ROLE_NV)
                            {
                                CheckSchedule(work,id);
                                work.Execute("UPDATE TAI_KHOAN SET TrangThai=0 WHERE ID_MNV=@p0 AND VaiTro=N'Nhân viên' AND PhanHe='PT'",id);
                                Exec(con, tx, "DELETE FROM PT_CHUYEN_GIA WHERE ID_MNV=@ID", P("@ID", id));
                                Exec(con, tx, "DELETE FROM HUAN_LUYEN_VIEN WHERE ID_MNV=@ID", P("@ID", id));
                            }
                            else
                            {
                                Exec(con, tx,
                                    @"IF EXISTS (SELECT 1 FROM HUAN_LUYEN_VIEN WHERE ID_MNV=@ID)
                                          UPDATE HUAN_LUYEN_VIEN SET GiaBieuDay=@G, HeSoHoaHong=@H WHERE ID_MNV=@ID
                                      ELSE
                                          INSERT INTO HUAN_LUYEN_VIEN (ID_MNV, GiaBieuDay, HeSoHoaHong) VALUES (@ID, @G, @H)",
                                    P("@ID", id), P("@G", giaBD), P("@H", heSoHH));

                                if (role == ROLE_PT)
                                {
                                    Exec(con, tx,
                                        @"IF EXISTS (SELECT 1 FROM PT_CHUYEN_GIA WHERE ID_MNV=@ID)
                                              UPDATE PT_CHUYEN_GIA SET PhuCapVIP=@P, HeSoKinhNghiem=@K WHERE ID_MNV=@ID
                                          ELSE
                                              INSERT INTO PT_CHUYEN_GIA (ID_MNV, PhuCapVIP, HeSoKinhNghiem) VALUES (@ID, @P, @K)",
                                        P("@ID", id), P("@P", phuCap), P("@K", heSoKN));
                                }
                                else
                                {
                                    Exec(con, tx, "DELETE FROM PT_CHUYEN_GIA WHERE ID_MNV=@ID", P("@ID", id));
                                }
                            }

                            work.Detail="Nhân viên #"+id+" · "+role;
                            work.Log(Session,isNew?"Thêm nhân viên":"Sửa nhân viên");
                            tx.Commit();
                            ShowMessage(isNew ? "Đã thêm nhân viên mã " + id + "." : "Đã cập nhật nhân viên mã " + id + ".", true);
                        }
                        catch
                        {
                            if(tx.Connection!=null) tx.Rollback();
                            throw;
                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                ShowModalError(ErrorText(ex));
                return;
            }
            catch (Exception ex)
            {
                ShowModalError(ex is ArgumentException ? ex.Message : "Không lưu được hồ sơ. Hãy tải lại.");
                return;
            }

            ClearForm();
            LoadDataNhanVien();
            LoadThongKe();
        }

        private static void CheckSchedule(N7Work work,int id)
        {
            N7Work.Check(work.Query(@"SELECT TOP(1) ID_Buoi FROM LK_LICH_TAP WHERE ID_MNV=@p0
                AND TinhTrang=N'Đã đặt'",id).Rows.Count==0,
                "Hãy chuyển, hủy hoặc kết thúc các buổi còn mở của PT trước.");
        }

        private void DoiTrangThai(int id,byte[] version,bool active)
        {
            string action=active?"Tiếp nhận lại nhân viên":"Cho nhân viên nghỉ việc";
            try
            {
                N7Work.Run(Session,action,work=>
                {
                    work.Detail="Nhân viên #"+id;
                    N7Work.Check(!Equals(Session["ID_MNV"],id),"Không thể thay đổi trạng thái của chính mình.");
                    if(!active)
                    {
                        CheckSchedule(work,id);
                        N7Work.Check(work.Query(@"SELECT TOP(1) ID FROM CA_LAM WHERE ID_MNV=@p0 AND Huy=0
                            AND GioRa IS NULL AND (GioVao IS NOT NULL OR KetThuc>GETDATE())",id).Rows.Count==0,
                            "Hãy kết thúc hoặc hủy ca làm còn mở trước.");
                        work.Execute("UPDATE TAI_KHOAN SET TrangThai=0 WHERE VaiTro=N'Nhân viên' AND ID_MNV=@p0",id);
                    }
                    N7Work.Check(work.Execute("UPDATE NHAN_VIEN SET DangLam=@p0 WHERE ID_MNV=@p1 AND PhienBan=@p2",
                        active,id,version)==1,"Hồ sơ đã thay đổi. Hãy tải lại danh sách.");
                });
                ShowMessage(action+" thành công. Lịch sử được giữ nguyên.",true);
            }
            catch(ArgumentException ex) { ShowMessage(ex.Message,false); }
            catch(SqlException ex) { ShowMessage(ErrorText(ex),false); }
            LoadDataNhanVien();
            LoadThongKe();
        }
    }
}
