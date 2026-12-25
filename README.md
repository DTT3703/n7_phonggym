# 🏋️‍♂️ HỆ THỐNG QUẢN LÝ PHÒNG GYM 

> **Dự án số hóa quy trình vận hành phòng Gym:** Giúp tối ưu hóa nguồn lực, quản lý hội viên, lịch tập PT, bảo trì thiết bị và theo dõi doanh thu theo thời gian thực.

---

## 👥 1. Phân Công Nhân Sự Dự Án

| Thành viên | Trách nhiệm & Phụ trách |
| :--- | :--- |
| **Nguyễn Tấn Đạt** | Tổng quan , Cài Đặt Hệ thống (Admin/Chủ sở hữu) |
| **Lê Thanh Huy** | Quản lý Nhân viên, Lịch tập, Huấn luyện viên (PT) |
| **Dương Thanh Toàn** | Quản lý Hội viên, Gói tập & Dịch vụ |

---

## 🎯 2. Mục Đích Dự Án

Trong bối cảnh ngành thể hình phát triển mạnh mẽ, việc vận hành phòng gym bằng sổ sách hay Excel bộc lưu nhiều hạn chế (thất thoát doanh thu, khó kiểm soát hội viên, trùng lịch PT, thiếu báo cáo). Hệ thống này được xây dựng nhằm:
- **Số hóa toàn bộ quy trình vận hành** từ check-in đến báo cáo doanh thu.
- **Tối ưu hóa nguồn lực** và nâng cao trải nghiệm của hội viên.

---

## 🔐 3. Phân Quyền Hệ Thống (Access Levels)

1. **Chủ sở hữu / Admin hệ thống** quản lý một phòng gym, nhân sự và cài đặt hệ thống, bao gồm ảnh QR nhận tiền.
2. **Quản lý phòng gym** theo dõi nhân viên, hội viên, doanh thu và thiết bị.
3. **Nhân viên Lễ tân (Receptionist):** Check-in/out khách hàng, đăng ký gói tập, quản lý tủ đồ (Locker), bán lẻ dịch vụ/sản phẩm bổ sung.
4. **Huấn luyện viên cá nhân (PT):** Quản lý lịch tập 1-on-1, theo dõi chỉ số cơ thể (InBody), xây dựng giáo án, check-in ca dạy.
5. **Nhân viên Kỹ thuật & Bảo trì:** Quản lý máy móc, cơ sở vật chất, lên lịch bảo dưỡng và cập nhật trạng thái thiết bị.
6. **Kế toán / Tạp vụ:** Quản lý thu chi, hóa đơn, lương thưởng, vật tư vệ sinh và báo cáo tài chính.

---

## ⚙️ 4. Các Phân Hệ Chức Năng Chính

* **Phân hệ Quản lý Hội viên:** Hồ sơ hội viên, thẻ/gói tập, điểm danh (QR code/Thẻ từ/FaceID), quản lý tủ đồ (Locker).
* **Phân hệ Quản lý PT & Lịch tập:** Đặt lịch tập 1-on-1 (cảnh báo trùng lịch), theo dõi chỉ số InBody, xây dựng giáo án & dinh dưỡng, chấm công ca dạy.
* **Phân hệ Bán hàng & Dịch vụ:** Thanh toán hóa đơn, bán lẻ thực phẩm bổ sung (Whey, BCAA), nước uống, quản lý Voucher/Referral.
* **Phân hệ Quản lý Cơ sở vật chất:** Danh mục thiết bị (Series, hạn bảo hành), theo dõi trạng thái thiết bị, lịch bảo trì định kỳ.
* **Phân hệ Báo cáo & Thống kê:** Doanh thu (ngày/tháng/gói tập), KPI nhân viên & ca dạy PT, báo cáo hội viên (mới, gia hạn, churn rate).

---

## 🗄️ 5. Đặc Tả Cơ Sở Dữ Liệu (Database Schema)

### 📌 Danh Sách Các Bảng Chức Năng

#### 1. Bảng `HỘI_VIÊN`
* `ID_MHV` (INT, PK): Mã hội viên
* `HoTen` (NVARCHAR(100)): Họ tên hội viên
* `NgaySinh` (DATE): Ngày sinh
* `GioiTinh` (NVARCHAR(10)): Giới tính
* `DiaChi` (NVARCHAR(255)): Địa chỉ

#### 2. Bảng `GÓI_TẬP`
* `ID_MGT` (INT, PK): Mã gói tập
* `TenGoiTap` (NVARCHAR(100)): Tên gói tập
* `SoThang` (INT): Thời hạn gói (tháng)
* `SoLuotPT` (INT): Số lượt tập cùng PT
* `SoLuotTuDo` (INT): Số lượt tập tự do
* `MucGia` (DECIMAL(12,2)): Giá gói tập

#### 3. Bảng `CHI_TIẾT_GÓI`
* `ID_CTG` (INT, PK): Mã chi tiết gói
* `ID_MGT` (INT, FK): Mã gói tập
* `TenChiTietGoi` (NVARCHAR(100)): Tên chi tiết gói
* `SoLuongHVTốiDa` (INT): Số lượng hội viên tối đa

#### 4. Bảng `LK_ĐĂNG_KÝ`
* `ID_MHV` (INT, PK, FK): Mã hội viên
* `ID_CTG` (INT, PK, FK): Mã chi tiết gói
* `NgayKichHoat` (DATE): Ngày bắt đầu
* `NgayHetHan` (DATE): Ngày kết thúc
* `SoLuotConLai` (INT): Số lượt tập còn lại
* `TrangThai` (NVARCHAR(30)): Trạng thái đăng ký

#### 5. Bảng `NHÂN_VIÊN`
* `ID_MNV` (INT, PK): Mã nhân viên
* `HoTen` (NVARCHAR(100)): Họ tên nhân viên
* `NgaySinh` (DATE): Ngày sinh
* `GioiTinh` (NVARCHAR(10)): Giới tính
* `TrinhDo` (NVARCHAR(100)): Trình độ chuyên môn
* `ChuyenMon` (NVARCHAR(100)): Lĩnh vực chuyên môn

#### 6. Bảng `LK_LỊCH_TẬP`
* `ID_CTG` (INT, PK, FK): Mã chi tiết gói
* `ID_MNV` (INT, PK, FK): Mã nhân viên (PT)
* `NgayTap` (DATE, PK): Ngày tập
* `KhungGio` (NVARCHAR(50), PK): Khung giờ tập
* `SoLuongHV` (INT): Số lượng hội viên
* `DanhGiaBuoi` (NVARCHAR(500)): Đánh giá buổi tập

#### 7. Bảng `HUẤN_LUYỆN_VIÊN`
* `ID_MNV` (INT, PK, FK): Mã nhân viên (Kế thừa từ NHÂN_VIÊN)
* `GiaBieuDay` (DECIMAL(12,2)): Giá biểu dạy
* `HeSoHoaHong` (DECIMAL(5,2)): Hệ số hoa hồng

#### 8. Bảng `PT_CHUYÊN_GIA`
* `ID_MNV` (INT, PK, FK): Mã nhân viên (Kế thừa từ HUẤN_LUYỆN_VIÊN)
* `PhuCapVIP` (DECIMAL(12,2)): Phụ cấp VIP
* `HeSoKinhNghiem` (DECIMAL(5,2)): Hệ số kinh nghiệm

---

## 🛠️ Hướng Dẫn Cài Đặt & Chạy Dự Án

### 1. Chuẩn bị trên Windows

Cài Git, Visual Studio 2022 với workload **ASP.NET and web development**, IIS Express, .NET Framework **4.7.2 Developer Pack** và NuGet Package Manager. Cài SQL Server Express, SQL Server Management Studio (SSMS) và sqlcmd để dùng menu. Dự án dùng ASP.NET Web Forms. Ưu tiên Windows Authentication.

### 2. Tải đúng nhánh Admin

~~~powershell
git clone --branch feature/tandat-admin https://github.com/DTT3703/n7_phonggym.git
Set-Location n7_phonggym
git branch --show-current
~~~

Nếu đã có bản làm việc, kiểm tra `git status` và bảo toàn thay đổi cùng cấu hình của mình trước. Có thể clone sang thư mục khác. Với bản sạch, chạy `git fetch origin` và `git switch --track origin/feature/tandat-admin` nếu chưa có nhánh local. Nếu đã có nhánh, dùng `git switch feature/tandat-admin` và đối chiếu với remote trước khi cập nhật. Không cần ghép vào master để chạy thử.

### 3. Chọn cách cài SQL

Mở [hướng dẫn SQL](Database/README_SQL.md) trước khi dùng [Setup_Database.cmd](Setup_Database.cmd) ở thư mục chứa solution.

- **A. Đã có dữ liệu riêng**. Sao lưu Full trong SSMS, khôi phục thử sang tên khác. Chọn mục 3 để chạy [02_Update_Admin.sql](Database/02_Update_Admin.sql) trên bản sao. Sau khi kiểm tra bằng mục 4 và đối chiếu dữ liệu, cập nhật CSDL cá nhân đã sao lưu. Giữ tài khoản đang dùng.
- **B. Máy mới**. Chọn mục 2 để chạy [01_Install_New.sql](Database/01_Install_New.sql) với tên chưa tồn tại. Tệp này gọi luôn 02. Tạo Admin đầu tiên khi được hỏi và chọn mục 4. Muốn trình diễn, cài mới với tên `N7_Demo`, tạo Admin rồi chọn mục 5. Dùng chính tài khoản vừa tạo để đăng nhập.
- Dự án chỉ dùng một phòng gym. Không nạp mẫu vào CSDL cá nhân. Không chạy lại script gốc ở thư mục gốc khi làm theo hướng dẫn này.

### 4. Kết nối web trên máy cá nhân

Xác nhận tạo tệp cục bộ ở cuối mục 1, 2 hoặc 3. Hoặc chạy Windows PowerShell tại thư mục chứa solution và thay đích đúng với SSMS.

~~~powershell
.\Database\Set-Connection.ps1 -Server '.\SQLEXPRESS' -Database 'n7_phongGym'
~~~

`n7_phonggym/Web.config` đọc **n7_phonggym/Connections.local.config**. Tệp này cần có trên từng máy, được Git bỏ qua. Nếu đã có tệp khác đích, sao lưu bên ngoài Git và đổi tên tệp cũ trước khi tạo lại. Cách thủ công là sao chép [Connections.example.config](n7_phonggym/Connections.example.config) thành Connections.local.config trong cùng thư mục. Giữ bốn tên kết nối, cho cả bốn dùng cùng Data Source và Initial Catalog. Không đưa thông tin đăng nhập hoặc tệp cục bộ lên Git.

### 5. Mở và chạy

1. Mở `n7_phonggym.sln` trong Visual Studio 2022. Nhấp phải solution → **Restore NuGet Packages**. Có thể dùng Developer PowerShell và chạy `MSBuild.exe n7_phonggym.sln /t:Restore /p:RestorePackagesConfig=true`.
2. Chọn dự án web `n7_phonggym` → **Set as Startup Project**, chọn `DangNhap.aspx` → **Set As Start Page**. Chọn **Build → Rebuild Solution**.
3. Chọn IIS Express, nhấn Ctrl+F5. Đăng nhập bằng Admin. Kiểm tra Tổng quan, Cài đặt hệ thống, Hồ sơ, Báo cáo, Nhật ký, Thiết bị, Bảo trì và Thông báo. Dùng giao diện máy tính.

### 6. Xử lý sự cố và giới hạn

- Thiếu Connections.local.config hoặc lỗi đọc cấu hình khi mở trang đầu tiên thì làm lại bước 4. Nếu SQL báo không kết nối được, kiểm tra dịch vụ SQL Server đang chạy, tên instance, tên CSDL và quyền tài khoản Windows bằng SSMS. Không tự đổi sang CSDL khác.
- Thiếu bảng hoặc cột thì kiểm tra đúng đích bằng mục 4 của menu SQL. Với nền tương thích đã sao lưu, chạy 02. Nếu khác cấu trúc, giữ nguyên và trao đổi với nhóm.
- Thiếu Roslyn, thư mục packages hoặc thư viện khi build thì kiểm tra nguồn NuGet và khôi phục lại. Thiếu targeting pack thì cài bộ phát triển đúng phiên bản.
- Khi ghép, giữ đồng bộ Web.config, mẫu kết nối, tệp dự án, menu, xử lý phiên và đăng nhập hỗ trợ mật khẩu băm. Thử lại trên bản sao trước khi đổi cấu hình đang dùng.
- Nhóm còn chờ thống nhất ngày tạo hội viên cho Tổng quan và Báo cáo, cách phân biệt đăng ký mới với gia hạn, và trạng thái lịch tập. Chưa có căn cứ để tính chính xác bốn mục này. Các vấn đề cũ về phiên nhân viên, ca tập, trùng lịch PT, kiểm tra biểu mẫu và lưu đồng thời vẫn cần chủ phân hệ xử lý.

### Tổng quan và Cài đặt hệ thống

1. Đăng nhập bằng Admin để truy cập cả **Tổng quan** và **Cài đặt hệ thống**.
2. Vào **Cài đặt hệ thống** để lưu thông tin, giờ hoạt động, ngày nghỉ, số ngày cảnh báo và ảnh QR của ngân hàng. Quét thử ảnh và đối chiếu thông tin người nhận trước khi dùng.
3. Vào **Tổng quan → Đăng ký gói tập**. Chọn hội viên và ca tập đã có trong `CHI_TIET_DANG_KI`. Nếu là khách mới, tạo hồ sơ trong **Quản lý hội viên** trước. Chọn tiền mặt hoặc chuyển khoản QR. Khi chưa có ảnh, hệ thống chỉ cho chọn tiền mặt.
4. Kiểm tra tiền mặt hoặc báo có của ngân hàng rồi xác nhận đã nhận đủ tiền. Hệ thống ghi phiếu thu và kích hoạt gói trong cùng một giao dịch. QR là ảnh tĩnh, không có kết nối xác nhận tự động với ngân hàng.

Gói bắt đầu vào ngày thu, hết hạn vào ngày tương ứng sau số tháng của gói. Số lượt ban đầu bằng lượt PT cộng lượt tự do. Khi đăng ký lại cùng ca sau khi hết hạn hoặc hủy, bản ghi đăng ký được cập nhật theo khóa hội viên và ca tập. Các phiếu thu trước đó vẫn được giữ. Biểu đồ gói tập tính lần kích hoạt gần nhất trên mỗi bản ghi. Doanh thu chỉ tính phiếu thu đã xác nhận, không suy ra từ giá các gói cũ.

### Tài khoản hội viên

- Đăng nhập bằng Admin, mở **Hội viên**, chọn **Tài khoản** trên dòng hội viên rồi cấp tên đăng nhập và mật khẩu ban đầu.
- Hội viên đăng nhập tại `DangNhap.aspx` để xem hồ sơ, gói đã đăng ký, lượt còn lại và lịch tập theo gói.
