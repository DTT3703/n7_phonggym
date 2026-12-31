# 🏋️‍♂️ N7 Fitness · Hệ thống quản lý phòng gym

Ứng dụng web dành cho một phòng gym, xây dựng bằng **ASP.NET Web Forms**, **C#** và **SQL Server**. Nhân viên có thể quản lý quá trình từ lúc tạo hồ sơ hội viên, thu tiền và kích hoạt gói đến khi xếp lịch với huấn luyện viên cá nhân (PT) và chốt điểm danh. Hội viên có cổng riêng để xem gói tập, lịch hẹn và sổ tập.

**Chạy trên Windows** · [Cài công cụ và kiểm tra kết nối](#cài-đặt-và-chạy-n7-trên-windows) trước khi mở website.

- **Đã có n7_phongGym** · Dừng IIS Express và mở **`Chay-N7.cmd`**. Kiểm tra máy chủ và tên CSDL trước khi gõ `Y` để sao lưu và cập nhật nhân sự, lịch PT. Nếu ứng dụng đề nghị tạo CSDL mới dù bạn đã có dữ liệu, hãy dừng và kiểm tra `Database.local.config`.
- **Máy mới** · Nhập [bản xuất n7_phonggym.sql](n7_phonggym.sql) một lần bằng SSMS theo bước 2 rồi chạy **`Chay-N7.cmd`** để bổ sung cấu trúc cần thiết trước khi đăng nhập.
- **Khi trình duyệt mở** · Giữ cửa sổ lệnh trong lúc dùng, nhấn Enter tại dòng yêu cầu dừng để tắt website. Các lần sau có thể chạy bằng Visual Studio. Việc cập nhật giữ nguyên mật khẩu hiện có.

> **Dự án số hóa quy trình vận hành phòng Gym:** Giúp tối ưu hóa nguồn lực, quản lý hội viên, lịch tập PT, bảo trì thiết bị và theo dõi doanh thu theo thời gian thực.

## 1. Phân công nhóm

| STT | Thành viên | Chức năng phụ trách |
| ---: | :--- | :--- |
| 1 | **Nguyễn Tấn Đạt** | Tổng quan, Cài đặt hệ thống, Nhật ký hoạt động |
| 2 | **Dương Thanh Toàn** | Quản lý hội viên, Gói tập & Dịch vụ, Quản lý thiết bị |
| 3 | **Lê Thanh Huy** | Lịch tập & PT, Nhân viên, Thống kê & Báo cáo |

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

## Cài đặt và chạy N7 trên Windows

**Không chạy lại [n7_phonggym.sql](n7_phonggym.sql) trên CSDL đã có dữ liệu.** Đây là bản xuất SSMS chứa lệnh tạo CSDL, tạo 23 bảng và chèn dữ liệu, bao gồm 16 thiết bị kèm ảnh.

[Bản xuất cấu trúc từ SSMS](database/n7_phonggym-export.sql) dùng để đối chiếu các bảng và ràng buộc. Bản xuất chứa cấu trúc SQL, bỏ dữ liệu của máy và đường dẫn lưu tệp CSDL.

### 1. Tải dự án

Cài Visual Studio 2022 với workload **ASP.NET and web development**, IIS Express, .NET Framework 4.7.2 Developer Pack và SQL Server Express hoặc LocalDB. Cần kết nối NuGet khi tải thư viện lần đầu. SSMS dùng để sao lưu, nâng cấp hoặc cài thủ công. Trên GitHub chọn nhánh **master → Code → Download ZIP** rồi giải nén. Nếu dùng Git, có thể chạy lệnh sau.

~~~powershell
git clone --branch master https://github.com/DTT3703/n7_phonggym.git
~~~

Với Windows Authentication và CSDL mặc định `n7_phongGym`, chạy **`Chay-N7.cmd`** như hướng dẫn đầu trang. Nếu Windows chặn tệp tải từ Internet, kiểm tra nguồn rồi dùng Git clone hoặc các bước thủ công bên dưới. Trình khởi chạy dùng IIS Express trên localhost cho máy phát triển. Khi không mở được cấu hình mẫu `.\SQLEXPRESS`, chương trình có thể đề nghị chuyển sang `.` hoặc `(localdb)\MSSQLLocalDB`. Chỉ đồng ý nếu đó là nơi bạn muốn lưu dữ liệu.

### 2. Chuẩn bị cơ sở dữ liệu

**Máy mới chưa có n7_phongGym** · Trong SSMS, kết nối đúng máy chủ bằng Windows Authentication, thường là `.\SQLEXPRESS`. Kiểm tra chưa có CSDL cùng tên. Mở `n7_phonggym.sql` ở thư mục gốc. Hai đường dẫn `FILENAME` trong phần `CREATE DATABASE` thuộc máy xuất dữ liệu. Nếu đường dẫn khác máy hiện tại, chỉnh chúng trong cửa sổ truy vấn theo thư mục dữ liệu và nhật ký của SQL Server trước khi chạy toàn bộ tệp. Giữ nguyên tệp gốc trong Git. Kiểm tra kết quả trong SSMS, dừng nếu có lỗi.

**Cập nhật sau khi nhập hoặc khi đã có CSDL** · Kiểm tra cấu hình ở bước 3, dừng website rồi chạy `Chay-N7.cmd` với tài khoản Windows có quyền sao lưu, kiểm tra bản sao và sửa cấu trúc. [Công cụ cập nhật](Tools/Update-N7Schema.ps1) kiểm tra những bảng và cột còn thiếu. Khi bạn đồng ý, công cụ tạo bản sao `.bak` trong thư mục Backup mặc định của SQL Server, kiểm tra bằng `RESTORE VERIFYONLY`, rồi áp dụng các thay đổi trong cùng một giao dịch. Nếu cập nhật thất bại, giao dịch được hoàn tác. Các lần khởi chạy tiếp theo bỏ qua bước này khi cấu trúc đã đủ.

Lịch trước ngày cập nhật được đánh dấu **Lịch cũ**. Kiểm tra số lượt PT còn lại của các đăng ký cũ trong **Ca tập**. Nếu có tài khoản nhân viên chưa được phân quyền, quản trị viên cần cấp quyền trong **Nhân viên**.

### 3. Kết nối website

Mở `n7_phonggym.sln` trong Visual Studio 2022, nhấp phải solution → **Restore NuGet Packages**, sau đó chọn **Build → Rebuild Solution**. Lần build đầu tạo `n7_phonggym/Database.local.config` từ [tệp mẫu](n7_phonggym/Connections.example.config) nếu máy chưa có cấu hình SQL. Build lại giữ nguyên tệp riêng của bạn. Tệp này nằm ngoài Git.

- Nếu SSMS kết nối bằng Windows Authentication tới `.\SQLEXPRESS` và CSDL là `n7_phongGym`, có thể dùng ngay cấu hình mặc định.
- Nếu khác, mở **Database.local.config** cạnh `Web.config` và sửa mục `GymDatabase`. Dùng `Data Source` giống tên máy chủ đã kết nối trong SSMS và đặt `Initial Catalog` theo tên CSDL đã cài. Giữ tệp cấu hình có mật khẩu ngoài Git.
- Máy đã có **Connections.local.config** tiếp tục dùng giá trị của `GymConnectionString` khi chưa có tệp mới. Khi chuyển sang tệp mới, sao chép tệp mẫu thành `Database.local.config` rồi điền giá trị cũ vào mục `GymDatabase`. Website đọc các thiết lập này khi chạy.
- Để kiểm tra đích trong SSMS, chọn đúng CSDL và chạy `SELECT @@SERVERNAME AS MayChu, DB_NAME() AS CSDL, OBJECT_ID(N'dbo.TAI_KHOAN', N'U') AS BangTaiKhoan;`. Nếu cột cuối là NULL, kiểm tra lại tên CSDL, quyền truy cập và kết quả chạy tệp SQL. Không xóa hay tạo lại CSDL đang có dữ liệu.

#### Nhập thiết bị tập mẫu (tùy chọn)

Nếu đã nhập `n7_phonggym.sql`, bạn đã có đủ 16 thiết bị. Với CSDL cũ đã cấu hình trong `Database.local.config` trên SQL Server cục bộ, mở PowerShell ở thư mục gốc dự án và chạy `.\Tools\Import-N7Equipment.ps1`. Công cụ thêm 16 thiết bị kèm ảnh từ [thư mục anh](n7_phonggym/anh/nguon-anh-thiet-bi.md) và bỏ qua các mã đã có. Ngày mua, giá mua, vị trí và trạng thái là dữ liệu mẫu. Số sê-ri để trống. Mở **Quản lý thiết bị** để kiểm tra hai trang danh sách.

### 4. Chạy bằng Visual Studio

Chọn dự án web làm Startup Project, đặt `DangNhap.aspx` làm Start Page, chọn IIS Express và nhấn **Ctrl+F5**. Nếu thiếu thư viện, kiểm tra nguồn NuGet hoặc dùng Developer PowerShell với `MSBuild.exe n7_phonggym.sln /t:Restore /p:RestorePackagesConfig=true`.

Khi thử thu phí, cần có hội viên, gói và ca tập tương ứng. Chỉ có hai hình thức thanh toán là tiền mặt và chuyển khoản qua QR của phòng gym.

Nhóm còn chờ thống nhất ngày tạo hội viên cho Tổng quan và Báo cáo, cách phân biệt đăng ký mới với gia hạn và trạng thái lịch tập. Những lỗi cũ về phiên nhân viên, ca tập, trùng lịch PT, kiểm tra biểu mẫu và lưu đồng thời vẫn cần chủ phân hệ xử lý.

### Tổng quan và Cài đặt hệ thống

1. Đăng nhập bằng Admin để truy cập cả **Tổng quan** và **Cài đặt hệ thống**.
2. Vào **Cài đặt hệ thống** để lưu thông tin, giờ hoạt động, ngày nghỉ, số ngày cảnh báo và ảnh QR của ngân hàng. Quét thử ảnh và đối chiếu thông tin người nhận trước khi dùng.
3. Vào **Tổng quan → Đăng ký gói tập**. Chọn hội viên và ca tập đã có trong `CHI_TIET_DANG_KI`. Nếu là khách mới, tạo hồ sơ trong **Quản lý hội viên** trước. Chọn tiền mặt hoặc chuyển khoản QR. Khi chưa có ảnh, hệ thống chỉ cho chọn tiền mặt.
4. Kiểm tra tiền mặt hoặc báo có của ngân hàng rồi xác nhận đã nhận đủ tiền. Hệ thống ghi phiếu thu và kích hoạt gói trong cùng một giao dịch. QR là ảnh tĩnh, không có kết nối xác nhận tự động với ngân hàng.

Gói bắt đầu vào ngày thu, hết hạn vào ngày tương ứng sau số tháng của gói. Số lượt ban đầu bằng lượt PT cộng lượt tự do. Khi đăng ký lại cùng ca sau khi hết hạn hoặc hủy, bản ghi đăng ký được cập nhật theo khóa hội viên và ca tập. Các phiếu thu trước đó vẫn được giữ. Biểu đồ gói tập tính lần kích hoạt gần nhất trên mỗi bản ghi. Doanh thu chỉ tính phiếu thu đã xác nhận, không suy ra từ giá các gói cũ.

### Tài khoản hội viên

- Đăng nhập bằng Admin, mở **Hội viên**, chọn **Tài khoản** trên dòng hội viên rồi cấp tên đăng nhập và mật khẩu ban đầu.
- Hội viên đăng nhập tại `DangNhap.aspx` để xem hồ sơ, gói đã đăng ký, lượt còn lại và lịch tập theo gói.
