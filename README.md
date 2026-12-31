# 🏋️‍♂️ N7 Fitness · Hệ thống quản lý phòng gym

Ứng dụng web dành cho một phòng gym, xây dựng bằng **ASP.NET Web Forms**, **C#** và **SQL Server**. Nhân viên có thể quản lý quá trình từ lúc tạo hồ sơ hội viên, thu tiền và kích hoạt gói đến khi xếp lịch với huấn luyện viên cá nhân (PT) và chốt điểm danh. Hội viên có cổng riêng để xem gói tập, lịch hẹn và sổ tập.

**Chạy nhanh trên Windows** · Sau khi [cài công cụ](#2-cài-đặt-và-chạy-trên-windows), mở [`Chay-N7.cmd`](Chay-N7.cmd) trong thư mục gốc. Kiểm tra máy chủ và tên cơ sở dữ liệu (CSDL) trước khi gõ `Y`. Giữ cửa sổ lệnh mở trong lúc sử dụng.

## 1. Phân công nhóm

| STT | Thành viên | Chức năng phụ trách |
| ---: | :--- | :--- |
| 1 | **Nguyễn Tấn Đạt** | Tổng quan, Cài đặt hệ thống, Nhật ký hoạt động |
| 2 | **Dương Thanh Toàn** | Quản lý hội viên, Gói tập & Dịch vụ, Quản lý thiết bị |
| 3 | **Lê Thanh Huy** | Lịch tập & PT, Nhân viên, Thống kê & Báo cáo |

## 2. Cài đặt và chạy trên Windows

### Công cụ cần có

| Thành phần | Yêu cầu |
| --- | --- |
| Môi trường phát triển | Visual Studio 2022 với **ASP.NET and web development**, IIS Express và .NET Framework 4.7.2 Developer Pack |
| Cơ sở dữ liệu | SQL Server Express hoặc LocalDB. Trình khởi chạy dùng Windows Authentication trên máy cục bộ. |
| Khởi chạy và biên dịch | Windows PowerShell 5.1, MSBuild và NuGet. Lần đầu cần kết nối mạng để tải các [gói phụ thuộc](n7_phonggym/packages.config). |
| Công cụ tùy chọn | SQL Server Management Studio (SSMS) để kiểm tra dữ liệu hoặc cài bằng SQL. Git để tải mã nguồn và chạy bộ kiểm thử. |

Tải nhánh **master** từ GitHub bằng **Code → Download ZIP** rồi giải nén, hoặc chạy trong PowerShell.

```powershell
git clone --branch master https://github.com/DTT3703/n7_phonggym.git
Set-Location n7_phonggym
```

Các đường dẫn và lệnh bên dưới tính từ thư mục chứa [`n7_phonggym.sln`](n7_phonggym.sln).

### Cách 1 · Dùng trình khởi chạy

1. Dừng phiên IIS Express của dự án nếu đang chạy. Mở **`Chay-N7.cmd`**. [Trình khởi chạy](Tools/Start-N7.ps1) khôi phục gói NuGet, biên dịch dự án rồi kiểm tra kết nối SQL.
2. Kiểm tra máy chủ và CSDL hiển thị. Mặc định là `.\SQLEXPRESS` và `n7_phongGym`. Nếu không kết nối được bằng cấu hình mẫu, chương trình có thể đề nghị dùng `.` hoặc `(localdb)\MSSQLLocalDB`.
3. Làm theo dòng phù hợp trong bảng dưới đây. Sau khi hoàn tất, trình duyệt mở **`DangNhap.aspx`** trên một cổng `localhost` do chương trình chọn.
4. Đăng nhập bằng tài khoản của bạn. Để tắt website, nhấn **Enter** khi cửa sổ lệnh hiện hướng dẫn dừng N7.

| Tình trạng máy | Thao tác |
| --- | --- |
| Cài mới | Xác nhận đúng máy chủ rồi gõ `Y` để tạo CSDL. Khi được hỏi, đặt mật khẩu dài 8–128 ký tự cho tài khoản `admin` rồi nhập lại để xác nhận. |
| Đã có CSDL N7 | Kiểm tra đích kết nối. Nếu thiếu cấu trúc, gõ `Y` để [cập nhật](Tools/Update-N7Schema.ps1). Công cụ giữ mật khẩu đã đặt, thực hiện thay đổi trong một giao dịch và mặc định không tạo tệp sao lưu. |
| Đã có dữ liệu nhưng chương trình hỏi tạo mới | **Dừng tại đây.** Kiểm tra tên máy chủ, tên CSDL và quyền truy cập trước khi chạy lại. Đặc biệt lưu ý khi máy có cả Express và LocalDB. |

Tài khoản Windows cần quyền tạo CSDL khi cài mới hoặc quyền sửa cấu trúc khi nâng cấp. Trình chạy chỉ cho đặt mật khẩu `admin` lần đầu khi tài khoản SQL thuộc nhóm `db_owner` và `admin` vẫn dùng mã khởi tạo.

### Cách 2 · Dùng SSMS và Visual Studio

1. **Chuẩn bị CSDL.** Khi cài mới, kết nối đúng máy chủ trong SSMS, mở [`n7_phonggym.sql`](n7_phonggym.sql) ở thư mục gốc và chạy toàn bộ tệp. Kiểm tra dòng **SẴN SÀNG theo các kiểm tra trên**. Tệp sử dụng thư mục dữ liệu mặc định của SQL Server. Mã đăng nhập ban đầu gồm 32 ký tự, chỉ hiện trong kết quả lần cài đầu. Với cấu hình cục bộ mặc định, dùng `Chay-N7.cmd` để đặt mật khẩu riêng.
2. **Nếu đã có dữ liệu**, dùng trình khởi chạy ở cách 1 để nâng cấp CSDL N7 cục bộ. Khi phát hiện bảng có sẵn, tệp SQL cài mới bỏ qua khởi tạo và chỉ kiểm tra cấu trúc.
3. **Biên dịch.** Mở solution trong Visual Studio, nhấp phải solution → **Restore NuGet Packages**, sau đó chọn **Build → Rebuild Solution**. Nếu máy chưa có cấu hình riêng, lần build đầu tạo `n7_phonggym/Database.local.config` từ [tệp mẫu](n7_phonggym/Connections.example.config).
4. **Kiểm tra kết nối** trong `Database.local.config` cạnh `Web.config`. Đặt `Data Source` trùng tên máy chủ trong SSMS và `Initial Catalog` trùng tên CSDL. Với cấu hình SQL riêng, chạy website bằng Visual Studio.
5. **Mở website.** Chọn dự án web làm **Startup Project**, đặt [`DangNhap.aspx`](n7_phonggym/DangNhap.aspx) làm **Start Page**, chọn **IIS Express** và nhấn **Ctrl+F5**.

Cấu hình mặc định dùng Windows Authentication.

```xml
<appSettings>
  <clear />
  <add key="GymDatabase" value="Data Source=.\SQLEXPRESS;Initial Catalog=n7_phongGym;Integrated Security=True" />
</appSettings>
```

[GymDatabase.cs](n7_phonggym/GymDatabase.cs) ưu tiên `GymDatabase`. Máy dùng cấu hình cũ có thể tiếp tục dùng `GymConnectionString` trong `Connections.local.config` khi chưa có giá trị mới. Giữ các tệp cấu hình riêng và thông tin đăng nhập ngoài Git.

### Sau khi nâng cấp từ bản cũ

- Vào **Nhân viên** để kiểm tra tài khoản chưa được gán phân hệ.
- Vào **Gói tập & Dịch vụ → Quản lý ca tập → Đăng ký cũ cần đối soát**. Đối chiếu hồ sơ thực tế trước khi nhập lượt PT còn lại. Một số buổi cũ mang nhãn **Lịch cũ** và có thể thiếu danh sách người tham gia.
- Bản cài mới có sẵn **16 thiết bị kèm ảnh**. Với CSDL cũ trên SQL Server cục bộ dùng Windows Authentication, có thể chạy `.\Tools\Import-N7Equipment.ps1` nếu cần dữ liệu mẫu. [Công cụ nhập](Tools/Import-N7Equipment.ps1) đọc `Database.local.config` và bỏ qua mã thiết bị đã có. Xem [nguồn ảnh thiết bị](n7_phonggym/anh/nguon-anh-thiet-bi.md).

### Tổng quan và Cài đặt hệ thống

1. Đăng nhập bằng Admin để truy cập cả **Tổng quan** và **Cài đặt hệ thống**.
2. Vào **Cài đặt hệ thống** để lưu thông tin, giờ hoạt động, ngày nghỉ, số ngày cảnh báo và ảnh QR của ngân hàng. Quét thử ảnh và đối chiếu thông tin người nhận trước khi dùng.
3. Vào **Tổng quan → Đăng ký gói tập**. Chọn hội viên và ca tập đã có trong `CHI_TIET_DANG_KI`. Nếu là khách mới, tạo hồ sơ trong **Quản lý hội viên** trước. Chọn tiền mặt hoặc chuyển khoản QR. Khi chưa có ảnh, hệ thống chỉ cho chọn tiền mặt.
4. Kiểm tra tiền mặt hoặc báo có của ngân hàng rồi xác nhận đã nhận đủ tiền. Hệ thống ghi phiếu thu và kích hoạt gói trong cùng một giao dịch. QR là ảnh tĩnh, không có kết nối xác nhận tự động với ngân hàng.

Gói bắt đầu vào ngày thu, hết hạn vào ngày tương ứng sau số tháng của gói. Số lượt ban đầu bằng lượt PT cộng lượt tự do. Khi đăng ký lại cùng ca sau khi hết hạn hoặc hủy, bản ghi đăng ký được cập nhật theo khóa hội viên và ca tập. Các phiếu thu trước đó vẫn được giữ. Biểu đồ gói tập tính lần kích hoạt gần nhất trên mỗi bản ghi. Doanh thu chỉ tính phiếu thu đã xác nhận, không suy ra từ giá các gói cũ.

### Tài khoản hội viên

- Đăng nhập bằng Admin, mở **Hội viên**, chọn **Tài khoản** trên dòng hội viên rồi cấp tên đăng nhập và mật khẩu ban đầu.
- Hội viên đăng nhập tại `DangNhap.aspx` để xem hồ sơ, gói đã đăng ký, lượt còn lại và lịch tập theo gói.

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
