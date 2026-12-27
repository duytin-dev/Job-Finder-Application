# Dữ liệu thử nghiệm JobHunter

Trên MySQL 8, chọn bước phù hợp với dữ liệu hiện có.

1. Với schema trống đã có bảng hoặc chỉ có dữ liệu do `DatabaseInitializer` tạo, chạy [seed-50.sql](seed-50.sql). Script bỏ qua nếu đã có hai tài khoản.
2. Khi mỗi bảng có 50 dòng mẫu, chạy [seed-100.sql](seed-100.sql) để bổ sung 50 dòng mỗi bảng. Script kiểm tra đủ 100 dòng trên cả 11 bảng trước khi commit. Khi đã có 1.100 dòng, bạn không cần nạp lại.

Bước 2 thêm 10 HR (`hr10` đến `hr19`), 40 ứng viên (`candidate41` đến `candidate80`) và 10 khách đăng ký nhận tin. 50 quyền `/demo/` dùng để thử phân trang và chỉ gắn với các vai trò mẫu không hoạt động. Các đường dẫn này không có controller tương ứng.

## Nạp bằng MySQL Workbench

1. Chọn database test trong cấu hình dev (mặc định là `jobhunter`). Nếu chưa có database, chạy `CREATE DATABASE IF NOT EXISTS jobhunter CHARACTER SET utf8mb4;`.
2. Chạy Spring Boot một lần để Hibernate tạo bảng. Dừng ứng dụng sau khi thấy `END INIT DATABASE` hoặc `SKIP INIT DATABASE`.
3. Trong Workbench, nhấp đúp tên database test trong **SCHEMAS**. Dùng kết nối mới có quyền tạo, chạy và xóa stored procedure.
   - Trong trình soạn thảo mã nguồn, mở file SQL của bước đang thực hiện, nhấn **Ctrl+A** rồi **Ctrl+C**.
   - Trong Workbench, mở tab truy vấn mới bằng biểu tượng **SQL có dấu +**, dán toàn bộ nội dung. Nếu thấy hộp thoại **Open Document** hỏi về model, đóng hộp thoại và quay lại tab truy vấn.
   - Kiểm tra schema đang chọn. Để con trỏ trong tab, bỏ chọn văn bản rồi nhấn **biểu tượng tia sét đầu tiên** để chạy toàn bộ script, bao gồm các dòng `DELIMITER`.
4. Kiểm tra `seed_status` và bảng đếm ở cuối. Nếu hiện `SKIPPED`, script đã phát hiện dữ liệu khác hoặc đã nạp trước đó và giữ nguyên dữ liệu. Nếu cần bộ dữ liệu mới, dùng một schema test riêng.
5. Khởi động lại ứng dụng. Để tránh gửi thư qua Gmail khi tác vụ hằng ngày chạy, dùng SMTP thử nghiệm như Mailpit. Ví dụ nếu Mailpit đang nghe trên cổng 1025, thêm các đối số chạy ứng dụng sau.

```text
--spring.mail.host=127.0.0.1 --spring.mail.port=1025 --spring.mail.properties.mail.smtp.auth=false --spring.mail.properties.mail.smtp.starttls.enable=false
```

## Đăng nhập và kiểm tra

Gọi `POST /api/v1/auth/login` với JSON bên dưới. Dùng `data.access_token` làm Bearer token cho các API cần đăng nhập.

```json
{"username":"hr01@example.test","password":"DemoJob@50"}
```

| Tài khoản | API | Kết quả ngay sau khi nạp |
|---|---|---|
| `hr01@example.test` | `GET /api/v1/resumes` | 6 hồ sơ thuộc công ty của HR |
| `candidate01@example.test` | `POST /api/v1/resumes/by-user` | 2 hồ sơ của ứng viên |
| `hr10@example.test` | `GET /api/v1/resumes` | 5 hồ sơ sau bước 2 |
| `candidate41@example.test` | `POST /api/v1/resumes/by-user` | 2 hồ sơ sau bước 2 |

Các tài khoản mẫu của cả hai bước dùng đuôi `@example.test` và mật khẩu `DemoJob@50`. Bộ 50 ban đầu có `hr01` đến `hr08` và `candidate01` đến `candidate40`. Nếu ban đầu chỉ có admin hoặc chưa có tài khoản nào thì còn có `hr09`. Admin do ứng dụng tạo giữ nguyên thông tin đăng nhập. Nếu cả 11 bảng hoàn toàn trống, bước 1 tự tạo `admin@example.test` với mật khẩu mẫu.

## Quan hệ và dữ liệu mẫu của 50 dòng đầu mỗi bảng

| Bảng | Quan hệ |
|---|---|
| `companies`, `roles`, `users` | Mỗi người dùng mẫu có một vai trò. HR thuộc công ty, ứng viên không cần công ty. |
| `jobs`, `resumes` | Mỗi tin thuộc một công ty. Mỗi hồ sơ liên kết một ứng viên với một tin, email khớp tài khoản. |
| `skills`, `job_skill` | Tin tuyển dụng và kỹ năng liên kết nhiều–nhiều. |
| `subscribers`, `subscriber_skill` | Người đăng ký và kỹ năng liên kết nhiều–nhiều. 40 email trùng với tài khoản ứng viên, 10 email là khách. |
| `permissions`, `permission_role` | Vai trò và quyền liên kết nhiều–nhiều. 50 liên kết được phân bổ cho 3 vai trò dùng đăng nhập. |

Tại thời điểm nạp có 36 tin đang tuyển, 4 tin quá hạn vẫn bật, 5 tin đã tắt và 5 tin chưa đến ngày mở. Có đủ 5 cấp độ và 4 trạng thái hồ sơ. Một số tin và người đăng ký có nhiều kỹ năng, một số chưa gắn kỹ năng để thử trường hợp danh sách rỗng. Các tên PDF chỉ là dữ liệu mẫu, không kèm tệp thật.
