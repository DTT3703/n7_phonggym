# Cài SQL Server cho N7

Dùng Windows Authentication. Ví dụ dùng `.\SQLEXPRESS` trên máy cá nhân. Kết nối SSMS trước để biết chính xác tên instance. Có thể là `localhost\SQLEXPRESS`, `.` cho instance mặc định hoặc `(localdb)\MSSQLLocalDB` nếu đã cài đúng LocalDB. Không tự chuyển máy chủ khi lỗi. Tên CSDL cho công cụ gồm 1–100 chữ Latin không dấu, số hoặc dấu gạch dưới.

## Chọn đúng trường hợp

| Hiện trạng | Menu Setup_Database.cmd ở thư mục gốc | Tệp SQL |
|---|---|---|
| A. Đã có CSDL N7 | Sao lưu, thử trên bản sao, chọn 3 | Chỉ [02_Update_Admin.sql](02_Update_Admin.sql) để cập nhật |
| B. Chưa có CSDL | Chọn 2, nhập tên mới, tạo Admin | [01_Install_New.sql](01_Install_New.sql) tự gọi 02 |
| Xem tình trạng | Chọn 4, đọc dòng cuối và từng lỗi | [04_Check_Database.sql](04_Check_Database.sql) chỉ đọc |
| Trình diễn | Chọn 2 với tên N7_Demo, tạo Admin, sau đó 5 | [03_Demo_Data.sql](03_Demo_Data.sql) chỉ dùng riêng |

Mục 1 thử kết nối tới một CSDL đã tồn tại. Mục 6 thoát. Trước khi nhập `CO` hãy đọc lại máy chủ và tên CSDL. Xác nhận tạo cấu hình ở cuối mục 1, 2 hoặc 3 nếu cần. Git không tự cài SQL. Tệp SQL gốc của nhóm được giữ để đối chiếu, không chạy chồng lên các bước trên.

## A. Có dữ liệu riêng

1. Tạm dừng website và ghi nhận tổng số dòng, các khoản thu, tài khoản và cấu hình đang dùng. Lưu bản sao cấu hình web riêng.
2. Trong SSMS, bấm phải CSDL → **Tasks → Back Up…**. Chọn Full, Copy-only, Disk, chọn một tệp .bak mới ngoài Git mà dịch vụ SQL có quyền ghi. Bật kiểm tra bản sao lưu và checksum. Kiểm tra thông báo thành công.
3. Chọn **Databases → Restore Database… → Device**. Chọn bản sao, đặt tên đích mới như `N7_Test_Ghep`. Trong Files đổi cả tên tệp dữ liệu và nhật ký sang đường dẫn mới. Không chọn ghi đè. Kiểm tra tên đích trước khi tiếp tục.
4. Trên **bản sao**, chọn mục 3 hoặc chọn đúng CSDL trong SSMS, chạy `SELECT @@SERVERNAME, DB_NAME()`, mở 02 và chạy toàn bộ bằng F5. Chạy 04, đối chiếu dữ liệu ban đầu rồi thử đăng nhập và xem các phân hệ. Chỉ lặp lại 02 trên CSDL của mình sau khi kết quả đúng và đã sao lưu bản mới nhất.
5. Bản nền cần 13 bảng đúng kiểu cột, gồm CAI_DAT_GYM và PHIEU_THU_GOI. 02 bổ sung MoTa, HO_SO_ADMIN, NHAT_KY_ADMIN, THIET_BI, BAO_TRI_THIET_BI và THONG_BAO_DA_DOC cùng các ràng buộc. Chỉ thêm cấu hình ID 1 nếu thiếu. Có thể chạy lại trên cấu trúc tương thích. Khi thiếu bảng nền, sai kiểu hoặc xung đột khóa, dừng, giữ bản sao và gửi nhóm thông báo lỗi đã ẩn dữ liệu cá nhân. Không chạy 01 để chữa CSDL cũ.

## B. Máy mới

Mục 2 cần quyền CREATE DATABASE. Tạo Admin đầu tiên với tên 3–50 ký tự chữ Latin, số, chấm, gạch dưới hoặc gạch ngang và mật khẩu riêng 12–128 ký tự. Chạy mục 4 sau khi tạo. CSDL mới không có tài khoản mặc định hoặc giao dịch. Nếu đã bỏ qua bước tạo Admin, dùng lệnh New-Admin bên dưới. Công cụ từ chối khi đã có Admin, kể cả bị khóa.

### Dùng lệnh thay menu

Mở Windows PowerShell tại thư mục chứa solution. Chạy **từng bước phù hợp**. Các ví dụ giả định đã vào thư mục Database.

~~~powershell
Set-Location .\Database
$server = '.\SQLEXPRESS'
$db = 'N7_Test_Moi'
~~~

Chỉ với máy mới, chạy từ thư mục Database để sqlcmd tìm thấy 02.

~~~powershell
sqlcmd.exe -S $server -E -I -b -d master -v "N7Database=$db" -i .\01_Install_New.sql
~~~

Nếu thành công và chưa có Admin, chạy lệnh sau rồi nhập mật khẩu khi được hỏi.

~~~powershell
.\New-Admin.ps1 -Server $server -Database $db -Login quantri
~~~

Khi cập nhật bản sao ở trường hợp A, đặt đúng tên bản sao, bỏ qua bước cài mới và chạy lệnh sau.

~~~powershell
$db = 'N7_Test_Ghep'
sqlcmd.exe -S $server -E -I -b -d $db -i .\02_Update_Admin.sql
~~~

Với cả hai trường hợp, kiểm tra lại đích và chạy lần lượt. Dừng nếu có lỗi.

~~~powershell
sqlcmd.exe -S $server -E -I -b -d $db -i .\04_Check_Database.sql
.\Set-Connection.ps1 -Server $server -Database $db
~~~

### SSMS khi thiếu sqlcmd

02, 03 và 04 chạy bằng F5 trên đúng CSDL đích. Riêng 01 cần **Query → SQLCMD Mode**. Mở bản sao nội dung 01 trong cửa sổ truy vấn mới, thêm dòng `:setvar N7Database "N7_Test_Moi"` ngay sau `:ON ERROR EXIT`. Đổi dòng `:r .\02_Update_Admin.sql` thành đường dẫn thật, ví dụ `:r "D:\N7\Database\02_Update_Admin.sql"`. Kiểm tra tên mới và sự tồn tại của tệp 02 trước khi chạy toàn bộ. Không lưu thay đổi này vào Git. Sau đó dùng New-Admin và Set-Connection như trên. Nếu tạo dở, kiểm tra bảng bằng 04, không xóa CSDL hoặc chạy lại 01 vào tên đã tồn tại.

## Trình diễn và kiểm thử

Dùng một bản clone riêng nếu muốn giữ nguyên kết nối đang dùng. Chọn tên `N7_Demo` hoặc `N7_Demo_Lop`. Sau mục 2 và tạo Admin, chạy mục 5 trên đúng CSDL demo trống. Lần sau có dấu đã nạp sẽ bỏ qua. Đăng nhập bằng Admin vừa tạo. Mẫu có 4 hội viên, 4 phiếu thu giả lập, thiết bị và bảo trì. Không chứa thông tin tài khoản ngân hàng. Muốn thử thu QR, Admin tải ảnh QR của cửa hàng và kiểm tra đúng người nhận. Không chuyển tiền thật khi thử.

Dùng Windows PowerShell 5.1, chỉ trên CSDL thử. Mở đúng website từ cùng bản clone. Đổi cổng theo IIS Express. Bỏ Url và Admin để chỉ kiểm tra SQL. Đăng nhập có thể tạo nhật ký.

~~~powershell
..\Tests\Test-Admin.ps1 -Server $server -Database N7_Demo -Url http://localhost:50995 -Admin (Get-Credential)
~~~

Đối chiếu thêm các trang Hội viên, Gói tập, Lịch tập và Nhân viên. Kiểm tra tiền mặt và QR trong Báo cáo. 04 kiểm tra cấu trúc, khóa, liên kết, dữ liệu trùng và một số điều kiện sẵn sàng. Kết quả này không thay thế so sánh dữ liệu với bản sao lưu.

## Khi cần quay lại

Dừng website và giữ bản sao mới nhất. Ưu tiên phục hồi bản sao trước nâng cấp sang **tên riêng** để đối chiếu và giữ giao dịch phát sinh. Bản đăng nhập cũ có thể không đọc được mật khẩu Admin đã băm. Giữ mã xác thực tương thích.

[05_Rollback_Admin.sql](05_Rollback_Admin.sql) chỉ dành cho người phụ trách CSDL xem xét thủ công trong SSMS. Không chạy khi cài, cập nhật hay thử lại. Script yêu cầu điền tên đích ở `@xacNhan`, đủ dấu nguồn gốc cả 5 bảng và cột mới, chưa có dữ liệu Admin cần giữ. Khi bị từ chối, không bỏ điều kiện kiểm tra. Dùng bản sao riêng và nhờ nhóm đối chiếu trước khi đổi kết nối.