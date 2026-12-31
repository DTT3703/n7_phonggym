# 🏋️‍♂️ N7 Fitness · Hệ thống quản lý phòng gym

Ứng dụng web dành cho một phòng gym, xây dựng bằng **ASP.NET Web Forms**, **C#** và **SQL Server**. Nhân viên có thể quản lý quá trình từ lúc tạo hồ sơ hội viên, thu tiền và kích hoạt gói đến khi xếp lịch với huấn luyện viên cá nhân (PT) và chốt điểm danh. Hội viên có cổng riêng để xem gói tập, lịch hẹn và sổ tập.

**Chạy nhanh trên Windows** · Sau khi [cài công cụ](#2-cài-đặt-và-chạy-trên-windows), mở [`Chay-N7.cmd`](Chay-N7.cmd) trong thư mục gốc. Kiểm tra máy chủ và tên cơ sở dữ liệu (CSDL) trước khi gõ `Y`. Giữ cửa sổ lệnh mở trong lúc sử dụng.

| Bạn muốn làm gì? | Xem hướng dẫn |
| --- | --- |
| Tìm người phụ trách một chức năng | [1. Phân công nhóm](#1-phân-công-nhóm) |
| Chạy lần đầu, nâng cấp hoặc cấu hình Visual Studio | [2. Cài đặt và chạy trên Windows](#2-cài-đặt-và-chạy-trên-windows) |
| Tìm màn hình và xem các chức năng liên kết với nhau thế nào | [3. Các phân hệ](#3-các-phân-hệ) |
| Cấp tài khoản và chọn quyền phù hợp | [4. Phân quyền tài khoản](#4-phân-quyền-tài-khoản) |
| Đăng ký gói, đặt lịch PT và đối chiếu doanh thu | [5. Quy trình nghiệp vụ](#5-quy-trình-nghiệp-vụ) |
| Tra cứu bảng, khóa và quan hệ dữ liệu | [6. Cơ sở dữ liệu](#6-cơ-sở-dữ-liệu) |
| Kiểm tra bản cài hoặc tìm nguyên nhân lỗi | [7. Kiểm thử](#7-kiểm-thử) · [8. Xử lý sự cố](#8-xử-lý-sự-cố) |
| Xem các chức năng còn thiếu | [9. Phạm vi hiện tại](#9-phạm-vi-hiện-tại) |

## 1. Phân công nhóm

| STT | Thành viên | Chức năng phụ trách |
| ---: | :--- | :--- |
| 1 | **Nguyễn Tấn Đạt** | Tổng quan, Cài đặt hệ thống, Nhật ký hoạt động |
| 2 | **Dương Thanh Toàn** | Quản lý hội viên, Gói tập & Dịch vụ, Quản lý thiết bị |
| 3 | **Lê Thanh Huy** | Lịch tập & PT, Nhân viên, Thống kê & Báo cáo |

Bảng trên ghi trách nhiệm phát triển của từng thành viên. Quyền sử dụng website phụ thuộc vào [tài khoản đăng nhập](#4-phân-quyền-tài-khoản).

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
| Cài mới | Xác nhận đúng máy chủ rồi gõ `Y` để tạo CSDL. Sau khi hoàn tất, đăng nhập bằng tài khoản mặc định `admin` / `123456` rồi đổi mật khẩu trong **Hồ sơ Admin**. |
| Đã có CSDL N7 | Kiểm tra đích kết nối. Nếu thiếu cấu trúc, gõ `Y` để [cập nhật](Tools/Update-N7Schema.ps1). Công cụ giữ mật khẩu đã đặt, thực hiện thay đổi trong một giao dịch và mặc định không tạo tệp sao lưu. |
| Đã có dữ liệu nhưng chương trình hỏi tạo mới | **Dừng tại đây.** Kiểm tra tên máy chủ, tên CSDL và quyền truy cập trước khi chạy lại. Đặc biệt lưu ý khi máy có cả Express và LocalDB. |

Tài khoản Windows cần quyền tạo CSDL khi cài mới hoặc quyền sửa cấu trúc khi nâng cấp. Tài khoản mẫu khi cài mới là `admin` / `123456` (lưu trực tiếp để phục vụ demo cục bộ; nên đổi mật khẩu sau khi đăng nhập). Nếu CSDL cũ vẫn dùng mã khởi tạo `N7$INIT$`, trình chạy sẽ cho phép đặt mật khẩu `admin` riêng (8–128 ký tự) khi tài khoản SQL thuộc nhóm `db_owner`.

### Cách 2 · Dùng SSMS và Visual Studio

1. **Chuẩn bị CSDL.** Khi cài mới, kết nối đúng máy chủ trong SSMS, mở [`n7_phonggym.sql`](n7_phonggym.sql) ở thư mục gốc và chạy toàn bộ tệp. Kiểm tra dòng **SẴN SÀNG theo các kiểm tra trên**. Tệp sử dụng thư mục dữ liệu mặc định của SQL Server và tạo sẵn tài khoản demo `admin` / `123456`. Nên đổi mật khẩu ngay sau lần đăng nhập đầu tiên.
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

## 3. Các phân hệ

Mục tiêu của N7 là giúp phòng gym theo dõi được **ai đã đăng ký gói nào, đã thu bao nhiêu, còn bao nhiêu lượt và ai phụ trách từng buổi tập**. Mỗi phân hệ sử dụng lại dữ liệu từ các bước trước.

| Màn hình | Công việc chính | Dữ liệu liên quan |
| --- | --- | --- |
| [Tổng quan](n7_phonggym/WebForm1.aspx) | Theo dõi doanh thu, tình trạng hội viên, đăng ký và thu tiền gói | Phiếu thu, lịch sử kích hoạt, cảnh báo hạn gói |
| [Quản lý hội viên](n7_phonggym/QuanLyHoiVien.aspx) | Tạo, tìm và cập nhật hồ sơ. Admin cấp tài khoản hội viên. | Đăng ký, lịch tập và cổng hội viên |
| [Gói tập & Dịch vụ](n7_phonggym/GoiTap.aspx) | Đặt giá, thời hạn, lượt PT và lượt tự do. Tạo [ca tập](n7_phonggym/CaTap.aspx), đặt sức chứa, mở hoặc đóng đăng ký. | Danh sách gói có thể thu tiền và điều kiện đặt lịch |
| [Lịch tập & PT](n7_phonggym/LichTap.aspx) | Đặt, đổi, hủy buổi cá nhân hoặc nhóm. Điểm danh và ghi sổ tập. | Lượt tập, lịch hội viên, tiền dạy và hoa hồng |
| [Nhân viên](n7_phonggym/Nhanvien.aspx) | Quản lý hồ sơ, trạng thái làm việc, thông tin huấn luyện viên và PT chuyên gia | Tài khoản, phân ca và danh sách PT có thể nhận lịch |
| [Ca làm & thu nhập](n7_phonggym/CaLam.aspx) | Phân ca, vào ca, ra ca và xem thu nhập tạm tính theo tháng | Lương và thưởng ca đã chốt, tiền dạy và hoa hồng buổi PT |
| [Quản lý thiết bị](n7_phonggym/ThietBi.aspx) | Theo dõi mã, số sê-ri, ảnh, vị trí, tình trạng, chi phí và lần bảo trì tiếp theo | Thông báo thiết bị hỏng, sắp đến hạn hoặc quá hạn bảo trì |
| [Thống kê & Báo cáo](n7_phonggym/BaoCao.aspx) | Lọc theo kỳ, tìm kiếm và xuất CSV | Phiếu thu, lịch sử đăng ký, lịch và điểm danh PT |
| [Nhật ký hoạt động](n7_phonggym/NhatKy.aspx) | Tra cứu tài khoản, thao tác, thời điểm và kết quả | Lịch sử thao tác của người dùng trong khu vực quản trị |
| [Cài đặt hệ thống](n7_phonggym/Caidathethong.aspx) | Cấu hình tên, logo, giờ mở cửa, ngày nghỉ, nhắc hạn và ảnh QR ngân hàng | Giao diện, kiểm tra giờ tập, cảnh báo và thanh toán |
| [Thông báo](n7_phonggym/ThongBao.aspx) | Kiểm tra hạn gói và thiết bị, đánh dấu đã đọc | Số ngày nhắc hạn gói theo cài đặt. Nhắc bảo trì trước 7 ngày. |
| [Cổng hội viên](n7_phonggym/HoiVien.aspx) | Xem thông tin cá nhân, gói, lượt còn lại, lịch tập, chỉ số cơ thể, giáo án và dinh dưỡng | Hồ sơ và các buổi tập của hội viên đang đăng nhập |

## 4. Phân quyền tài khoản

Tất cả tài khoản đăng nhập tại cùng một trang. Website chọn trang đầu và kiểm tra quyền theo [vai trò và phân hệ](n7_phonggym/AccountSession.cs).

| Vai trò hoặc phân hệ | Quyền sử dụng |
| --- | --- |
| **Admin** | Toàn bộ khu vực quản trị, gồm cấp tài khoản, cài đặt, thông báo, hồ sơ Admin và nhật ký hoạt động |
| **Quản lý** | Tổng quan, hội viên, gói và ca tập, lịch PT, nhân viên, ca làm và thu nhập, thiết bị, báo cáo |
| **Lễ tân** | Tổng quan, hồ sơ hội viên, gói tập, thu tiền, đặt và điều chỉnh lịch PT, ca làm cá nhân |
| **PT** | Lịch và sổ tập do mình phụ trách, vào dạy, chốt điểm danh và ca làm cá nhân |
| **Kỹ thuật** | Thiết bị, bảo trì và ca làm cá nhân |
| **Kế toán** | Thống kê, xuất báo cáo, xem ca làm và thu nhập của nhân viên |
| **Ca làm và tự chấm công** | Xem ca, vào ca, ra ca và theo dõi thu nhập của mình |
| **Hội viên** | Tổng quan cá nhân, [gói tập](n7_phonggym/GoiTapHoiVien.aspx), [lịch và sổ tập](n7_phonggym/LichTapHoiVien.aspx), [hồ sơ](n7_phonggym/HoSoHoiVien.aspx) |

**Cấp tài khoản nhân viên.** Admin vào **Nhân viên → Tài khoản** trên dòng nhân viên cần cấp, chọn phân hệ và đặt mật khẩu. Muốn cấp quyền PT, hồ sơ nhân viên phải có thông tin huấn luyện viên.

**Cấp tài khoản hội viên.** Admin vào **Quản lý hội viên → Tài khoản** trên dòng hội viên tương ứng. Tên đăng nhập gắn với hồ sơ đã chọn. Mật khẩu khi cấp cho nhân viên hoặc hội viên dài 12–128 ký tự.

## 5. Quy trình nghiệp vụ

### Từ hồ sơ đến phiếu thu

1. Admin thiết lập giờ hoạt động, ngày nghỉ, số ngày nhắc hạn và thông tin nhận tiền tại **Cài đặt hệ thống**.
2. Tạo hồ sơ tại **Quản lý hội viên**. Trong **Gói tập & Dịch vụ**, chọn hoặc tạo gói, sau đó mở **Quản lý ca tập** để tạo ca còn chỗ và cho phép đăng ký.
3. Vào **Tổng quan → Đăng ký gói tập**. Chọn hội viên, đúng gói và ca, kiểm tra giá rồi chọn tiền mặt hoặc chuyển khoản QR.
4. Kiểm đếm tiền mặt hoặc đối chiếu báo có của ngân hàng trước khi xác nhận đã nhận đủ tiền. Hệ thống ghi phiếu thu, cập nhật đăng ký và ghi lịch sử kích hoạt trong cùng một giao dịch.
5. Mở **Thống kê & Báo cáo → Chi tiết giao dịch** để đối chiếu mã phiếu, người thu, phương thức và số tiền.

> **QR thanh toán là ảnh tĩnh.** Phòng gym cần tự kiểm tra giao dịch ngân hàng. Khi chưa cấu hình ảnh QR, màn hình thu tiền chỉ cho chọn tiền mặt.

Gói bắt đầu từ ngày thu tiền. Ngày hết hạn được tính bằng cách cộng số tháng của gói vào ngày kích hoạt. Hệ thống chặn đăng ký trùng cùng ca còn hiệu lực và chặn đăng ký khi ca đã đầy. Đóng đăng ký một ca vẫn cho phép xếp lịch cho người đã mua.

### Từ đặt lịch PT đến chốt điểm danh

**Ca tập** là nhóm đăng ký thuộc một gói, có giới hạn hội viên. **Buổi tập** là một lịch cụ thể có ngày, giờ, PT và danh sách người tham gia. **Ca làm** dùng để chấm công nhân viên.

1. Vào **Lịch tập & PT → Đặt Lịch Mới**. Chọn đúng gói và ca hội viên đã đăng ký, PT đang làm việc, ngày giờ trong tương lai và người tham gia. Nhấn **Lưu lịch tập**.
2. [Hệ thống kiểm tra](n7_phonggym/LichTapService.cs) giờ mở cửa, ngày nghỉ, thời hạn gói tại ngày tập, sức chứa, lượt PT khả dụng và lịch trùng của PT, ca tập hoặc từng hội viên.
3. Trước khi vào dạy, có thể sửa hoặc hủy buổi. Buổi hủy vẫn có trong lịch sử và giải phóng khung giờ để đặt lại.
4. Trong khung giờ của buổi tập, PT phụ trách, Quản lý hoặc Admin chọn **Vào dạy**. Đánh dấu người có mặt rồi **Chốt điểm danh**. Kiểm tra kỹ danh sách vì sau khi chốt sẽ không sửa được.
5. Mở **Sổ tập** để ghi cân nặng, tỷ lệ mỡ, khối cơ, giáo án hoặc dinh dưỡng. Hội viên xem lại ở **Lịch tập → Sổ tập & InBody**.

| Tình huống | Cách hệ thống tính lượt |
| --- | --- |
| Kích hoạt gói | Tổng lượt bằng lượt tự do cộng lượt PT. Lượt PT là một phần của tổng lượt. |
| Đặt buổi | Mỗi buổi đang đặt giữ một lượt PT của từng người tham gia. Số dư chỉ giảm khi chốt có mặt. |
| Chốt có mặt | Mỗi người có mặt giảm 1 lượt trong tổng số và 1 lượt trong số lượt PT. |
| Vắng hoặc hủy | Hội viên không bị trừ lượt. Nếu cả buổi đều vắng, hệ thống ghi trạng thái **Vắng**, tiền dạy và hoa hồng bằng 0. |

**Ví dụ.** Gói có 7 lượt tự do và 3 lượt PT bắt đầu với 10 lượt tổng, trong đó 3 lượt PT. Sau một buổi có mặt, số dư là 9 lượt tổng và 2 lượt PT. Nếu cả hai lượt PT còn lại đã có lịch, hội viên chưa thể đặt thêm buổi mới. Gói có 12 lượt tự do và 0 lượt PT chỉ dùng cho tự tập.

### Đọc báo cáo và thu nhập

- **Doanh thu** cộng số tiền trên phiếu thu đã xác nhận theo ngày thu. Việc sửa giá gói không thay đổi số tiền trên phiếu cũ.
- **Hội viên mới** tính theo lần kích hoạt đầu tiên của mỗi người. Ngày tạo hồ sơ được theo dõi riêng. **Gia hạn** tính từ lần kích hoạt thứ hai của cùng hội viên và cùng ca tập.
- **Thu nhập tạm tính** cộng lương và thưởng của ca đã chốt với tiền dạy và hoa hồng của buổi PT hoàn thành. Phụ cấp VIP và hệ số kinh nghiệm chưa được cộng vào tổng này.
- **Xuất CSV** hỗ trợ 11 báo cáo, gồm chi tiết giao dịch, doanh thu ngày, doanh thu tháng, doanh thu năm, phương thức thanh toán, gói tập và doanh thu, hội viên, lịch theo PT, chi tiết lịch tập, chuyên cần hội viên và so sánh hai kỳ. Kỳ đối chiếu có cùng số ngày và nằm ngay trước kỳ đã chọn.

## 6. Cơ sở dữ liệu

Bản cài mới tạo **24 bảng** trong `n7_phongGym`. [Tệp cài đặt](n7_phonggym.sql) chứa cấu trúc, dữ liệu ban đầu và bước kiểm tra. [Bản xuất cấu trúc](database/n7_phonggym-export.sql) dùng để tra cứu kiểu dữ liệu, khóa và ràng buộc.

### Quan hệ chính

Sơ đồ tập trung vào đăng ký và đặt lịch. Một hội viên có thể đăng ký nhiều ca. Một ca có nhiều buổi, mỗi buổi có danh sách điểm danh riêng.

```mermaid
erDiagram
    GOI_TAP ||--o{ CHI_TIET_DANG_KI : "có ca"
    HOI_VIEN ||--o{ LK_DANG_KY : "đăng ký"
    CHI_TIET_DANG_KI ||--o{ LK_DANG_KY : "nhận đăng ký"
    LK_DANG_KY ||--o{ LICH_SU_DANG_KY : "ghi từng kỳ"
    PHIEU_THU_GOI |o--o| LICH_SU_DANG_KY : "đối chiếu"
    CHI_TIET_DANG_KI ||--o{ LK_LICH_TAP : "có buổi"
    HUAN_LUYEN_VIEN ||--o{ LK_LICH_TAP : "phụ trách"
    LK_LICH_TAP ||--o{ DIEM_DANH_PT : "lập danh sách"
    HOI_VIEN ||--o{ DIEM_DANH_PT : "tham gia"
```

### Danh mục bảng

| Nhóm | Bảng và mục đích |
| --- | --- |
| Hội viên và gói | `HOI_VIEN` lưu hồ sơ, `GOI_TAP` lưu giá và số lượt, `CHI_TIET_DANG_KI` lưu từng ca thuộc gói. |
| Đăng ký và thanh toán | `LK_DANG_KY` lưu kỳ hiện tại, `LICH_SU_DANG_KY` lưu từng kỳ kích hoạt, `PHIEU_THU_GOI` lưu giao dịch thu tiền. |
| Lịch và sổ tập | `LK_LICH_TAP` lưu buổi tập, `DIEM_DANH_PT` lưu từng người tham gia, `SO_TAP_PT` lưu chỉ số cơ thể và hướng dẫn tập luyện. |
| Nhân sự | `NHAN_VIEN`, `HUAN_LUYEN_VIEN` và `PT_CHUYEN_GIA` liên kết qua `ID_MNV`. `CA_LAM` lưu thời gian làm việc, lương và thưởng ca. |
| Thiết bị | `THIET_BI` và `BAO_TRI_THIET_BI` liên kết qua `ID_TB` để tra cứu lịch sử bảo trì từng máy. |
| Tài khoản và vận hành | `TAI_KHOAN`, `HO_SO_ADMIN`, `CAI_DAT_GYM`, `NHAT_KY_ADMIN` và `THONG_BAO_DA_DOC` lưu quyền, hồ sơ quản trị, cấu hình, nhật ký và trạng thái đọc. |
| Bảng từ cấu trúc cũ | `CAI_DAT_HE_THONG`, `NGAY_NGHI`, `HuanLuyenVien` và `PT_ChuyenGia` còn trong tệp SQL. Mã hiện tại đọc ngày nghỉ từ `CAI_DAT_GYM.NgayNghi` và dùng hai bảng PT có dấu gạch dưới. |

### Các khóa và trường cần chú ý

- `LK_DANG_KY` dùng khóa ghép `(ID_MHV, ID_CTG)`. Gia hạn cùng ca cập nhật dòng hiện tại. `SoLuotConLai` là tổng lượt và `LuotPTCon` là phần còn được dùng với PT.
- `LICH_SU_DANG_KY.ID_Phieu` liên kết đến `PHIEU_THU_GOI.ID` khi có phiếu. Khi nâng cấp, hệ thống lấy lại các kỳ từ phiếu thu và đăng ký cũ còn lưu. Kỳ đã bị ghi đè và không còn phiếu tương ứng sẽ thiếu trong lịch sử.
- `LK_LICH_TAP` dùng khóa chính `ID_Buoi`. `DIEM_DANH_PT` dùng khóa ghép `(ID_Buoi, ID_MHV)` để mỗi hội viên chỉ xuất hiện một lần trong một buổi.
- Trường `PhienBan` kiểu `rowversion` giúp phát hiện dữ liệu bị sửa ở phiên khác. Nếu gặp cảnh báo, tải lại bản ghi trước khi tiếp tục.

## 7. Kiểm thử

### Kiểm tra nhanh sau cài đặt

Dùng môi trường thử cho các bước tạo giao dịch. Trên dữ liệu thật, chỉ xác nhận thu tiền hoặc chốt điểm danh khi nghiệp vụ đã diễn ra.

| Thao tác | Kết quả cần thấy |
| --- | --- |
| Đăng nhập bằng Admin, cấp tài khoản và đăng nhập lại theo từng vai trò | Menu và dữ liệu hiển thị đúng phạm vi của tài khoản |
| Đăng ký một gói còn chỗ | Có một phiếu thu, một kỳ kích hoạt, đúng thời hạn và số lượt. Tổng quan và Báo cáo khớp nhau khi chọn cùng kỳ. |
| Đặt lịch PT, thử đặt trùng, hủy rồi đặt lại cùng giờ | Hệ thống chặn lịch trùng, giữ lịch sử hủy và cho phép đặt lại khung giờ đã giải phóng |
| Chốt điểm danh rồi xem cổng hội viên | Người có mặt giảm đúng lượt, người vắng giữ nguyên. Buổi đã chốt rời danh sách sắp tới. |
| Ghi nhận thiết bị hỏng hoặc sắp đến hạn bảo trì | Admin nhận thông báo và mở được đúng thiết bị |
| Mở cùng một hồ sơ ở hai phiên rồi lần lượt lưu | Lần lưu thứ hai bị chặn nếu dữ liệu đã thay đổi |

### Kiểm thử tự động

Dùng **bản Git clone mới**, trước lần build đầu tiên, chưa có `Database.local.config` hoặc `Connections.local.config`. Thư mục `Tests` và `.github` được loại khỏi gói `git archive` theo [`.gitattributes`](.gitattributes).

Chạy trong Windows PowerShell tại thư mục gốc của bản kiểm thử. Chọn một trong hai máy chủ.

```powershell
# SQL Server LocalDB
sqllocaldb start MSSQLLocalDB
.\Tests\Test-Install.ps1
```

```powershell
# SQL Server Express
.\Tests\Test-Install.ps1 -Server '.\SQLEXPRESS'
```

`Tests/Test-Install.ps1` khôi phục gói, biên dịch lại, tạo CSDL tạm có tên bắt đầu bằng `N7_Test_`, chạy tệp SQL hai lần và kiểm tra website qua IIS Express. Bộ thử gọi `Test-Admin.ps1` để kiểm tra nghiệp vụ và `Test-Launcher.ps1` để kiểm tra khởi chạy lại. Các CSDL thử được dọn sau khi chạy. Quy trình GitHub Actions nằm ở `.github/workflows/verify.yml`.

## 8. Xử lý sự cố

| Hiện tượng | Cách kiểm tra |
| --- | --- |
| Không kết nối được SQL Server | Kiểm tra dịch vụ SQL, tên máy chủ trong SSMS và `Data Source`. Chọn đúng CSDL rồi chạy truy vấn bên dưới. |
| Thiếu gói NuGet hoặc lỗi build | Kiểm tra mạng, nguồn NuGet, workload web và Developer Pack 4.7.2. Khôi phục gói rồi build lại solution. |
| Không thấy gói khi thu tiền | Kiểm tra gói đã có ca, ca đang mở đăng ký, còn chỗ và hội viên chưa có đăng ký còn hạn cho cùng ca. |
| Không đặt được lịch dù còn lượt tập | Kiểm tra đúng ca, ngày tập, `LuotPTCon` và các buổi đang đặt. **0 lượt PT** có thể do gói chỉ có lượt tự do hoặc đã dùng hết phần PT. Nếu số lượt còn lại đã được giữ cho các buổi khác, hãy kiểm tra các lịch đó. |
| Cần đối soát lượt PT | `LuotPTCon` của đăng ký cũ đang là `NULL`. Admin hoặc Quản lý kiểm tra số lượt thực tế tại **Quản lý ca tập**. Giá trị `0` đã được xác định và không thuộc nhóm này. |
| Không thấy nút cấp tài khoản hoặc trang trả về 403 | Kiểm tra quyền trong mục 4. Đăng nhập lại nếu Admin vừa đổi quyền hoặc phiên đã hết hạn. |
| Báo cáo có kích hoạt nhưng không có doanh thu tương ứng | Kiểm tra kỳ lọc và phiếu thu. Dữ liệu cũ có thể có kỳ kích hoạt mà không còn phiếu. |

Kiểm tra đích kết nối trong cửa sổ truy vấn SSMS đang chọn CSDL của dự án.

```sql
SELECT @@SERVERNAME AS MayChu,
       DB_NAME() AS CoSoDuLieu,
       OBJECT_ID(N'dbo.TAI_KHOAN', N'U') AS BangTaiKhoan;
```

Nếu `BangTaiKhoan` là `NULL`, kiểm tra lại CSDL đang chọn, quyền truy cập và kết quả cài đặt trước khi tiếp tục.

## 9. Phạm vi hiện tại

Các nghiệp vụ dưới đây chưa được triển khai đầy đủ trong phiên bản này.

- **Ra vào phòng gym** — Chưa có check-in/out bằng QR hội viên, thẻ từ hoặc FaceID, trừ lượt tự tập và quản lý tủ đồ. Điểm danh hiện gắn với buổi PT.
- **Bán lẻ** — Chưa có quy trình quản lý tồn kho, bán sản phẩm, áp dụng voucher hoặc ghi nhận giới thiệu. Phiếu thu hiện gắn với đăng ký gói.
- **Thiết bị** — Đã lưu ngày bảo trì tiếp theo. Việc theo dõi hạn bảo hành và tự lập lịch bảo trì lặp lại còn thiếu.
- **Tài chính và nhân sự** — Chưa có sổ thu chi tổng hợp, chốt lương, quản lý vật tư vệ sinh, KPI theo chỉ tiêu hoặc tỷ lệ hội viên rời bỏ.
