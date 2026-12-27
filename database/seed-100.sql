-- MySQL 8. Chạy sau bộ 50 dòng trong schema test đã chọn.
-- Chỉ thêm dữ liệu. Không thay đổi tài khoản hoặc quyền đã có.
-- Mật khẩu mẫu DemoJob@50. Dùng SMTP thử nghiệm khi chạy tác vụ gửi mail.
SET NAMES utf8mb4;
DELIMITER $$
CREATE PROCEDURE jobhunter_expand_100_v1()
SQL SECURITY INVOKER
seed: BEGIN
    DECLARE v_now DATETIME DEFAULT UTC_TIMESTAMP();
    DECLARE v_hash CHAR(60) DEFAULT '$2a$10$2ohQFtnWY3IcPUiMYvN.KupXnSwK1c36wR6bO3iyk4UFUh1wy1mo6';
    DECLARE v_hr, v_candidate BIGINT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    IF (SELECT COUNT(*) FROM companies) <> 50
       OR (SELECT COUNT(*) FROM skills) <> 50
       OR (SELECT COUNT(*) FROM roles) <> 50
       OR (SELECT COUNT(*) FROM permissions) <> 50
       OR (SELECT COUNT(*) FROM users) <> 50
       OR (SELECT COUNT(*) FROM jobs) <> 50
       OR (SELECT COUNT(*) FROM resumes) <> 50
       OR (SELECT COUNT(*) FROM subscribers) <> 50
       OR (SELECT COUNT(*) FROM job_skill) <> 50
       OR (SELECT COUNT(*) FROM subscriber_skill) <> 50
       OR (SELECT COUNT(*) FROM permission_role) <> 50
       OR (SELECT COUNT(*) FROM companies WHERE created_by = 'seed50') <> 50
       OR EXISTS (SELECT 1 FROM users WHERE email REGEXP '^(hr1[0-9]|candidate(4[1-9]|[5-7][0-9]|80))@example[.]test$')
       OR EXISTS (SELECT 1 FROM subscribers WHERE email REGEXP '^(guest(1[1-9]|20)|candidate(4[1-9]|[5-7][0-9]|80))@example[.]test$')
       OR EXISTS (SELECT 1 FROM roles WHERE name LIKE 'DEMO-%')
       OR EXISTS (SELECT 1 FROM permissions WHERE api_path LIKE '/demo/%') THEN
        ROLLBACK;
        SELECT 'SKIPPED: expected the 50-row demo dataset' AS seed_status;
        LEAVE seed;
    END IF;

    SELECT id INTO v_hr FROM roles WHERE name = 'HR';
    SELECT id INTO v_candidate FROM roles WHERE name = 'CANDIDATE';
    IF v_hr IS NULL OR v_candidate IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Missing HR or CANDIDATE role';
    END IF;

    -- Dữ liệu phân trang cho màn hình quản trị. Các route /demo/ không phải API thật.
    INSERT INTO roles (name, description, active, created_at, created_by) VALUES
        ('DEMO-INTERVIEWS-CREATE', 'Vai trò thử nghiệm 1', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-OFFERS-CREATE', 'Vai trò thử nghiệm 2', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-BOOKMARKS-CREATE', 'Vai trò thử nghiệm 3', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-MESSAGES-CREATE', 'Vai trò thử nghiệm 4', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-NOTIFICATIONS-CREATE', 'Vai trò thử nghiệm 5', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REPORTS-CREATE', 'Vai trò thử nghiệm 6', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REVIEWS-CREATE', 'Vai trò thử nghiệm 7', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-CAMPAIGNS-CREATE', 'Vai trò thử nghiệm 8', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-DEPARTMENTS-CREATE', 'Vai trò thử nghiệm 9', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-EVENTS-CREATE', 'Vai trò thử nghiệm 10', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-INTERVIEWS-LIST', 'Vai trò thử nghiệm 11', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-OFFERS-LIST', 'Vai trò thử nghiệm 12', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-BOOKMARKS-LIST', 'Vai trò thử nghiệm 13', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-MESSAGES-LIST', 'Vai trò thử nghiệm 14', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-NOTIFICATIONS-LIST', 'Vai trò thử nghiệm 15', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REPORTS-LIST', 'Vai trò thử nghiệm 16', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REVIEWS-LIST', 'Vai trò thử nghiệm 17', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-CAMPAIGNS-LIST', 'Vai trò thử nghiệm 18', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-DEPARTMENTS-LIST', 'Vai trò thử nghiệm 19', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-EVENTS-LIST', 'Vai trò thử nghiệm 20', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-INTERVIEWS-VIEW', 'Vai trò thử nghiệm 21', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-OFFERS-VIEW', 'Vai trò thử nghiệm 22', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-BOOKMARKS-VIEW', 'Vai trò thử nghiệm 23', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-MESSAGES-VIEW', 'Vai trò thử nghiệm 24', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-NOTIFICATIONS-VIEW', 'Vai trò thử nghiệm 25', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REPORTS-VIEW', 'Vai trò thử nghiệm 26', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REVIEWS-VIEW', 'Vai trò thử nghiệm 27', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-CAMPAIGNS-VIEW', 'Vai trò thử nghiệm 28', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-DEPARTMENTS-VIEW', 'Vai trò thử nghiệm 29', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-EVENTS-VIEW', 'Vai trò thử nghiệm 30', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-INTERVIEWS-EDIT', 'Vai trò thử nghiệm 31', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-OFFERS-EDIT', 'Vai trò thử nghiệm 32', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-BOOKMARKS-EDIT', 'Vai trò thử nghiệm 33', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-MESSAGES-EDIT', 'Vai trò thử nghiệm 34', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-NOTIFICATIONS-EDIT', 'Vai trò thử nghiệm 35', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REPORTS-EDIT', 'Vai trò thử nghiệm 36', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REVIEWS-EDIT', 'Vai trò thử nghiệm 37', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-CAMPAIGNS-EDIT', 'Vai trò thử nghiệm 38', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-DEPARTMENTS-EDIT', 'Vai trò thử nghiệm 39', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-EVENTS-EDIT', 'Vai trò thử nghiệm 40', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-INTERVIEWS-DELETE', 'Vai trò thử nghiệm 41', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-OFFERS-DELETE', 'Vai trò thử nghiệm 42', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-BOOKMARKS-DELETE', 'Vai trò thử nghiệm 43', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-MESSAGES-DELETE', 'Vai trò thử nghiệm 44', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-NOTIFICATIONS-DELETE', 'Vai trò thử nghiệm 45', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REPORTS-DELETE', 'Vai trò thử nghiệm 46', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-REVIEWS-DELETE', 'Vai trò thử nghiệm 47', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-CAMPAIGNS-DELETE', 'Vai trò thử nghiệm 48', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-DEPARTMENTS-DELETE', 'Vai trò thử nghiệm 49', 0, v_now - INTERVAL 90 DAY, 'seed100'),
        ('DEMO-EVENTS-DELETE', 'Vai trò thử nghiệm 50', 0, v_now - INTERVAL 90 DAY, 'seed100');
    INSERT INTO permissions (name, api_path, method, module, created_at, created_by) VALUES
        ('Demo CREATE interviews', '/demo/interviews', 'POST', 'DEMO_INTERVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE offers', '/demo/offers', 'POST', 'DEMO_OFFERS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE bookmarks', '/demo/bookmarks', 'POST', 'DEMO_BOOKMARKS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE messages', '/demo/messages', 'POST', 'DEMO_MESSAGES', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE notifications', '/demo/notifications', 'POST', 'DEMO_NOTIFICATIONS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE reports', '/demo/reports', 'POST', 'DEMO_REPORTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE reviews', '/demo/reviews', 'POST', 'DEMO_REVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE campaigns', '/demo/campaigns', 'POST', 'DEMO_CAMPAIGNS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE departments', '/demo/departments', 'POST', 'DEMO_DEPARTMENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo CREATE events', '/demo/events', 'POST', 'DEMO_EVENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST interviews', '/demo/interviews', 'GET', 'DEMO_INTERVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST offers', '/demo/offers', 'GET', 'DEMO_OFFERS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST bookmarks', '/demo/bookmarks', 'GET', 'DEMO_BOOKMARKS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST messages', '/demo/messages', 'GET', 'DEMO_MESSAGES', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST notifications', '/demo/notifications', 'GET', 'DEMO_NOTIFICATIONS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST reports', '/demo/reports', 'GET', 'DEMO_REPORTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST reviews', '/demo/reviews', 'GET', 'DEMO_REVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST campaigns', '/demo/campaigns', 'GET', 'DEMO_CAMPAIGNS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST departments', '/demo/departments', 'GET', 'DEMO_DEPARTMENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo LIST events', '/demo/events', 'GET', 'DEMO_EVENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW interviews', '/demo/interviews/{id}', 'GET', 'DEMO_INTERVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW offers', '/demo/offers/{id}', 'GET', 'DEMO_OFFERS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW bookmarks', '/demo/bookmarks/{id}', 'GET', 'DEMO_BOOKMARKS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW messages', '/demo/messages/{id}', 'GET', 'DEMO_MESSAGES', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW notifications', '/demo/notifications/{id}', 'GET', 'DEMO_NOTIFICATIONS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW reports', '/demo/reports/{id}', 'GET', 'DEMO_REPORTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW reviews', '/demo/reviews/{id}', 'GET', 'DEMO_REVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW campaigns', '/demo/campaigns/{id}', 'GET', 'DEMO_CAMPAIGNS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW departments', '/demo/departments/{id}', 'GET', 'DEMO_DEPARTMENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo VIEW events', '/demo/events/{id}', 'GET', 'DEMO_EVENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT interviews', '/demo/interviews/{id}', 'PUT', 'DEMO_INTERVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT offers', '/demo/offers/{id}', 'PUT', 'DEMO_OFFERS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT bookmarks', '/demo/bookmarks/{id}', 'PUT', 'DEMO_BOOKMARKS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT messages', '/demo/messages/{id}', 'PUT', 'DEMO_MESSAGES', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT notifications', '/demo/notifications/{id}', 'PUT', 'DEMO_NOTIFICATIONS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT reports', '/demo/reports/{id}', 'PUT', 'DEMO_REPORTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT reviews', '/demo/reviews/{id}', 'PUT', 'DEMO_REVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT campaigns', '/demo/campaigns/{id}', 'PUT', 'DEMO_CAMPAIGNS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT departments', '/demo/departments/{id}', 'PUT', 'DEMO_DEPARTMENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo EDIT events', '/demo/events/{id}', 'PUT', 'DEMO_EVENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE interviews', '/demo/interviews/{id}', 'DELETE', 'DEMO_INTERVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE offers', '/demo/offers/{id}', 'DELETE', 'DEMO_OFFERS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE bookmarks', '/demo/bookmarks/{id}', 'DELETE', 'DEMO_BOOKMARKS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE messages', '/demo/messages/{id}', 'DELETE', 'DEMO_MESSAGES', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE notifications', '/demo/notifications/{id}', 'DELETE', 'DEMO_NOTIFICATIONS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE reports', '/demo/reports/{id}', 'DELETE', 'DEMO_REPORTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE reviews', '/demo/reviews/{id}', 'DELETE', 'DEMO_REVIEWS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE campaigns', '/demo/campaigns/{id}', 'DELETE', 'DEMO_CAMPAIGNS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE departments', '/demo/departments/{id}', 'DELETE', 'DEMO_DEPARTMENTS', v_now - INTERVAL 90 DAY, 'seed100'),
        ('Demo DELETE events', '/demo/events/{id}', 'DELETE', 'DEMO_EVENTS', v_now - INTERVAL 90 DAY, 'seed100');
    INSERT INTO permission_role (role_id, permission_id)
    SELECT r.id, p.id FROM roles r JOIN permissions p
        ON r.name = CONCAT('DEMO-', SUBSTRING(p.module, 6), '-', SUBSTRING_INDEX(SUBSTRING(p.name, 6), ' ', 1))
    WHERE r.created_by = 'seed100' AND p.created_by = 'seed100';

    INSERT INTO companies (id, name, address, description, created_at, created_by) VALUES
        (51, 'Hải Vân Labs', '71 Lê Lợi, Hà Nội', 'Phát triển nền tảng thanh toán điện tử.', v_now - INTERVAL 90 DAY, 'seed100'),
        (52, 'Bảo Châu Tech', '72 Lê Lợi, TP. Hồ Chí Minh', 'Phát triển nền tảng đặt phòng trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (53, 'Tân Phong Digital', '73 Lê Lợi, Đà Nẵng', 'Phát triển nền tảng bán hàng đa kênh.', v_now - INTERVAL 90 DAY, 'seed100'),
        (54, 'Thiên Sơn Software', '74 Lê Lợi, Huế', 'Phát triển nền tảng quản lý vận tải.', v_now - INTERVAL 90 DAY, 'seed100'),
        (55, 'Ánh Sao Solutions', '75 Lê Lợi, Cần Thơ', 'Phát triển nền tảng dạy học trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (56, 'Lộc Vừng Labs', '76 Lê Lợi, Hải Phòng', 'Phát triển nền tảng phân tích dữ liệu.', v_now - INTERVAL 90 DAY, 'seed100'),
        (57, 'Minh Triết Tech', '77 Lê Lợi, Đà Lạt', 'Phát triển nền tảng dịch vụ đám mây.', v_now - INTERVAL 90 DAY, 'seed100'),
        (58, 'An Nhiên Digital', '78 Lê Lợi, Nha Trang', 'Phát triển nền tảng quản lý kho.', v_now - INTERVAL 90 DAY, 'seed100'),
        (59, 'Thành Nam Software', '79 Lê Lợi, Quy Nhơn', 'Phát triển nền tảng quản lý nhân sự.', v_now - INTERVAL 90 DAY, 'seed100'),
        (60, 'Tràng An Solutions', '80 Lê Lợi, Vũng Tàu', 'Phát triển nền tảng giải trí số.', v_now - INTERVAL 90 DAY, 'seed100'),
        (61, 'Thủy Mộc Labs', '81 Trần Phú, Hà Nội', 'Phát triển nền tảng thanh toán điện tử.', v_now - INTERVAL 90 DAY, 'seed100'),
        (62, 'Vân Hà Tech', '82 Trần Phú, TP. Hồ Chí Minh', 'Phát triển nền tảng đặt phòng trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (63, 'Quang Khải Digital', '83 Trần Phú, Đà Nẵng', 'Phát triển nền tảng bán hàng đa kênh.', v_now - INTERVAL 90 DAY, 'seed100'),
        (64, 'Hồng Lĩnh Software', '84 Trần Phú, Huế', 'Phát triển nền tảng quản lý vận tải.', v_now - INTERVAL 90 DAY, 'seed100'),
        (65, 'Bảo Ngọc Solutions', '85 Trần Phú, Cần Thơ', 'Phát triển nền tảng dạy học trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (66, 'Đông Hà Labs', '86 Trần Phú, Hải Phòng', 'Phát triển nền tảng phân tích dữ liệu.', v_now - INTERVAL 90 DAY, 'seed100'),
        (67, 'Việt Tín Tech', '87 Trần Phú, Đà Lạt', 'Phát triển nền tảng dịch vụ đám mây.', v_now - INTERVAL 90 DAY, 'seed100'),
        (68, 'Hải Nam Digital', '88 Trần Phú, Nha Trang', 'Phát triển nền tảng quản lý kho.', v_now - INTERVAL 90 DAY, 'seed100'),
        (69, 'Lam Giang Software', '89 Trần Phú, Quy Nhơn', 'Phát triển nền tảng quản lý nhân sự.', v_now - INTERVAL 90 DAY, 'seed100'),
        (70, 'Phú Khánh Solutions', '90 Trần Phú, Vũng Tàu', 'Phát triển nền tảng giải trí số.', v_now - INTERVAL 90 DAY, 'seed100'),
        (71, 'An Khang Labs', '91 Nguyễn Huệ, Hà Nội', 'Phát triển nền tảng thanh toán điện tử.', v_now - INTERVAL 90 DAY, 'seed100'),
        (72, 'Hải Âu Tech', '92 Nguyễn Huệ, TP. Hồ Chí Minh', 'Phát triển nền tảng đặt phòng trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (73, 'Trung Việt Digital', '93 Nguyễn Huệ, Đà Nẵng', 'Phát triển nền tảng bán hàng đa kênh.', v_now - INTERVAL 90 DAY, 'seed100'),
        (74, 'Bạch Mã Software', '94 Nguyễn Huệ, Huế', 'Phát triển nền tảng quản lý vận tải.', v_now - INTERVAL 90 DAY, 'seed100'),
        (75, 'Đông Nam Solutions', '95 Nguyễn Huệ, Cần Thơ', 'Phát triển nền tảng dạy học trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (76, 'Hương Giang Labs', '96 Nguyễn Huệ, Hải Phòng', 'Phát triển nền tảng phân tích dữ liệu.', v_now - INTERVAL 90 DAY, 'seed100'),
        (77, 'Nam Sơn Tech', '97 Nguyễn Huệ, Đà Lạt', 'Phát triển nền tảng dịch vụ đám mây.', v_now - INTERVAL 90 DAY, 'seed100'),
        (78, 'Hồng Bàng Digital', '98 Nguyễn Huệ, Nha Trang', 'Phát triển nền tảng quản lý kho.', v_now - INTERVAL 90 DAY, 'seed100'),
        (79, 'Việt Quang Software', '99 Nguyễn Huệ, Quy Nhơn', 'Phát triển nền tảng quản lý nhân sự.', v_now - INTERVAL 90 DAY, 'seed100'),
        (80, 'An Thành Solutions', '100 Nguyễn Huệ, Vũng Tàu', 'Phát triển nền tảng giải trí số.', v_now - INTERVAL 90 DAY, 'seed100'),
        (81, 'Hải Minh Labs', '101 Lý Thường Kiệt, Hà Nội', 'Phát triển nền tảng thanh toán điện tử.', v_now - INTERVAL 90 DAY, 'seed100'),
        (82, 'Bảo An Tech', '102 Lý Thường Kiệt, TP. Hồ Chí Minh', 'Phát triển nền tảng đặt phòng trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (83, 'Hồng Phúc Digital', '103 Lý Thường Kiệt, Đà Nẵng', 'Phát triển nền tảng bán hàng đa kênh.', v_now - INTERVAL 90 DAY, 'seed100'),
        (84, 'Hưng Thịnh Software', '104 Lý Thường Kiệt, Huế', 'Phát triển nền tảng quản lý vận tải.', v_now - INTERVAL 90 DAY, 'seed100'),
        (85, 'Thanh Vân Solutions', '105 Lý Thường Kiệt, Cần Thơ', 'Phát triển nền tảng dạy học trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (86, 'Tân Bình Labs', '106 Lý Thường Kiệt, Hải Phòng', 'Phát triển nền tảng phân tích dữ liệu.', v_now - INTERVAL 90 DAY, 'seed100'),
        (87, 'Đông Anh Tech', '107 Lý Thường Kiệt, Đà Lạt', 'Phát triển nền tảng dịch vụ đám mây.', v_now - INTERVAL 90 DAY, 'seed100'),
        (88, 'Phúc Lâm Digital', '108 Lý Thường Kiệt, Nha Trang', 'Phát triển nền tảng quản lý kho.', v_now - INTERVAL 90 DAY, 'seed100'),
        (89, 'Ngọc Hà Software', '109 Lý Thường Kiệt, Quy Nhơn', 'Phát triển nền tảng quản lý nhân sự.', v_now - INTERVAL 90 DAY, 'seed100'),
        (90, 'Vân Long Solutions', '110 Lý Thường Kiệt, Vũng Tàu', 'Phát triển nền tảng giải trí số.', v_now - INTERVAL 90 DAY, 'seed100'),
        (91, 'Phi Long Labs', '111 Phan Chu Trinh, Hà Nội', 'Phát triển nền tảng thanh toán điện tử.', v_now - INTERVAL 90 DAY, 'seed100'),
        (92, 'Sông Lam Tech', '112 Phan Chu Trinh, TP. Hồ Chí Minh', 'Phát triển nền tảng đặt phòng trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (93, 'Linh Sơn Digital', '113 Phan Chu Trinh, Đà Nẵng', 'Phát triển nền tảng bán hàng đa kênh.', v_now - INTERVAL 90 DAY, 'seed100'),
        (94, 'Thanh Phong Software', '114 Phan Chu Trinh, Huế', 'Phát triển nền tảng quản lý vận tải.', v_now - INTERVAL 90 DAY, 'seed100'),
        (95, 'Bảo Tâm Solutions', '115 Phan Chu Trinh, Cần Thơ', 'Phát triển nền tảng dạy học trực tuyến.', v_now - INTERVAL 90 DAY, 'seed100'),
        (96, 'Thái An Labs', '116 Phan Chu Trinh, Hải Phòng', 'Phát triển nền tảng phân tích dữ liệu.', v_now - INTERVAL 90 DAY, 'seed100'),
        (97, 'Vạn Xuân Tech', '117 Phan Chu Trinh, Đà Lạt', 'Phát triển nền tảng dịch vụ đám mây.', v_now - INTERVAL 90 DAY, 'seed100'),
        (98, 'Thịnh Vượng Digital', '118 Phan Chu Trinh, Nha Trang', 'Phát triển nền tảng quản lý kho.', v_now - INTERVAL 90 DAY, 'seed100'),
        (99, 'Gia Phát Software', '119 Phan Chu Trinh, Quy Nhơn', 'Phát triển nền tảng quản lý nhân sự.', v_now - INTERVAL 90 DAY, 'seed100'),
        (100, 'Tân Minh Solutions', '120 Phan Chu Trinh, Vũng Tàu', 'Phát triển nền tảng giải trí số.', v_now - INTERVAL 90 DAY, 'seed100');
    INSERT INTO skills (id, name, created_at, created_by) VALUES
        (51, 'Spring Security', v_now - INTERVAL 90 DAY, 'seed100'),
        (52, 'Hibernate', v_now - INTERVAL 90 DAY, 'seed100'),
        (53, 'Next.js', v_now - INTERVAL 90 DAY, 'seed100'),
        (54, 'Nuxt.js', v_now - INTERVAL 90 DAY, 'seed100'),
        (55, 'NestJS', v_now - INTERVAL 90 DAY, 'seed100'),
        (56, 'FastAPI', v_now - INTERVAL 90 DAY, 'seed100'),
        (57, 'Ruby on Rails', v_now - INTERVAL 90 DAY, 'seed100'),
        (58, 'Symfony', v_now - INTERVAL 90 DAY, 'seed100'),
        (59, 'ASP.NET Core', v_now - INTERVAL 90 DAY, 'seed100'),
        (60, 'Dart', v_now - INTERVAL 90 DAY, 'seed100'),
        (61, 'React Query', v_now - INTERVAL 90 DAY, 'seed100'),
        (62, 'Tailwind CSS', v_now - INTERVAL 90 DAY, 'seed100'),
        (63, 'Svelte', v_now - INTERVAL 90 DAY, 'seed100'),
        (64, 'Django REST Framework', v_now - INTERVAL 90 DAY, 'seed100'),
        (65, 'Flask', v_now - INTERVAL 90 DAY, 'seed100'),
        (66, 'Quarkus', v_now - INTERVAL 90 DAY, 'seed100'),
        (67, 'Micronaut', v_now - INTERVAL 90 DAY, 'seed100'),
        (68, 'Express.js', v_now - INTERVAL 90 DAY, 'seed100'),
        (69, 'GraphQL Federation', v_now - INTERVAL 90 DAY, 'seed100'),
        (70, 'gRPC', v_now - INTERVAL 90 DAY, 'seed100'),
        (71, 'Oracle Database', v_now - INTERVAL 90 DAY, 'seed100'),
        (72, 'SQL Server', v_now - INTERVAL 90 DAY, 'seed100'),
        (73, 'Cassandra', v_now - INTERVAL 90 DAY, 'seed100'),
        (74, 'DynamoDB', v_now - INTERVAL 90 DAY, 'seed100'),
        (75, 'ClickHouse', v_now - INTERVAL 90 DAY, 'seed100'),
        (76, 'Airflow', v_now - INTERVAL 90 DAY, 'seed100'),
        (77, 'dbt', v_now - INTERVAL 90 DAY, 'seed100'),
        (78, 'Snowflake', v_now - INTERVAL 90 DAY, 'seed100'),
        (79, 'Databricks', v_now - INTERVAL 90 DAY, 'seed100'),
        (80, 'Flink', v_now - INTERVAL 90 DAY, 'seed100'),
        (81, 'Prometheus', v_now - INTERVAL 90 DAY, 'seed100'),
        (82, 'Grafana', v_now - INTERVAL 90 DAY, 'seed100'),
        (83, 'Ansible', v_now - INTERVAL 90 DAY, 'seed100'),
        (84, 'Helm', v_now - INTERVAL 90 DAY, 'seed100'),
        (85, 'Argo CD', v_now - INTERVAL 90 DAY, 'seed100'),
        (86, 'GitHub Actions', v_now - INTERVAL 90 DAY, 'seed100'),
        (87, 'Google Cloud', v_now - INTERVAL 90 DAY, 'seed100'),
        (88, 'OpenShift', v_now - INTERVAL 90 DAY, 'seed100'),
        (89, 'Nginx', v_now - INTERVAL 90 DAY, 'seed100'),
        (90, 'Linux Kernel', v_now - INTERVAL 90 DAY, 'seed100'),
        (91, 'JUnit', v_now - INTERVAL 90 DAY, 'seed100'),
        (92, 'Cypress', v_now - INTERVAL 90 DAY, 'seed100'),
        (93, 'Appium', v_now - INTERVAL 90 DAY, 'seed100'),
        (94, 'Gatling', v_now - INTERVAL 90 DAY, 'seed100'),
        (95, 'Tableau', v_now - INTERVAL 90 DAY, 'seed100'),
        (96, 'Keras', v_now - INTERVAL 90 DAY, 'seed100'),
        (97, 'OpenCV', v_now - INTERVAL 90 DAY, 'seed100'),
        (98, 'PyTorch Lightning', v_now - INTERVAL 90 DAY, 'seed100'),
        (99, 'Unity', v_now - INTERVAL 90 DAY, 'seed100'),
        (100, 'Unreal Engine', v_now - INTERVAL 90 DAY, 'seed100');
    INSERT INTO users (name, email, password, age, gender, address, company_id, role_id, created_at, created_by) VALUES
        ('Hoàng Minh Chí', 'hr10@example.test', v_hash, 28, 'OTHER', 'Hà Nội', 51, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Nguyễn Thùy Trang', 'hr11@example.test', v_hash, 35, 'FEMALE', 'TP. Hồ Chí Minh', 52, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trịnh Gia Huy', 'hr12@example.test', v_hash, 42, 'MALE', 'Đà Nẵng', 53, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Đỗ Hồng Ngọc', 'hr13@example.test', v_hash, 34, 'FEMALE', 'Huế', 54, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Bùi Phúc An', 'hr14@example.test', v_hash, 41, 'MALE', 'Cần Thơ', 55, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Phạm Quỳnh Chi', 'hr15@example.test', v_hash, 33, 'FEMALE', 'Hải Phòng', 56, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trần Thanh Phong', 'hr16@example.test', v_hash, 40, 'MALE', 'Đà Lạt', 57, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hồ Minh Hằng', 'hr17@example.test', v_hash, 32, 'FEMALE', 'Nha Trang', 58, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Lê Đăng Khoa', 'hr18@example.test', v_hash, 39, 'MALE', 'Quy Nhơn', 59, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Huỳnh Mai Phương', 'hr19@example.test', v_hash, 31, 'FEMALE', 'Vũng Tàu', 60, v_hr, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hoàng Minh Long', 'candidate41@example.test', v_hash, 30, 'MALE', 'Hà Nội', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Nguyễn Ngọc Mai', 'candidate42@example.test', v_hash, 22, 'FEMALE', 'TP. Hồ Chí Minh', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trịnh Trọng Nghĩa', 'candidate43@example.test', v_hash, 29, 'MALE', 'Đà Nẵng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Đỗ Kim Ngân', 'candidate44@example.test', v_hash, 21, 'FEMALE', 'Huế', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Bùi Bình An', 'candidate45@example.test', v_hash, 28, 'MALE', 'Cần Thơ', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Phạm Hải Yến', 'candidate46@example.test', v_hash, 20, 'FEMALE', 'Hải Phòng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trần Tấn Tài', 'candidate47@example.test', v_hash, 27, 'MALE', 'Đà Lạt', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hồ Trúc Ly', 'candidate48@example.test', v_hash, 34, 'OTHER', 'Nha Trang', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Lê Quốc Huy', 'candidate49@example.test', v_hash, 26, 'MALE', 'Quy Nhơn', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Huỳnh Tâm An', 'candidate50@example.test', v_hash, 33, 'FEMALE', 'Vũng Tàu', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hoàng Tuấn Minh', 'candidate51@example.test', v_hash, 25, 'MALE', 'Hà Nội', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Nguyễn Mỹ Duyên', 'candidate52@example.test', v_hash, 32, 'FEMALE', 'TP. Hồ Chí Minh', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trịnh Đức Phúc', 'candidate53@example.test', v_hash, 24, 'MALE', 'Đà Nẵng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Đỗ Hà Anh', 'candidate54@example.test', v_hash, 31, 'FEMALE', 'Huế', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Bùi Phúc Khang', 'candidate55@example.test', v_hash, 23, 'MALE', 'Cần Thơ', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Phạm Hoài Thương', 'candidate56@example.test', v_hash, 30, 'FEMALE', 'Hải Phòng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trần Huy Hoàng', 'candidate57@example.test', v_hash, 22, 'MALE', 'Đà Lạt', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hồ Tuyết Mai', 'candidate58@example.test', v_hash, 29, 'FEMALE', 'Nha Trang', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Lê Trung Hiếu', 'candidate59@example.test', v_hash, 21, 'MALE', 'Quy Nhơn', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Huỳnh Ngọc Ánh', 'candidate60@example.test', v_hash, 28, 'FEMALE', 'Vũng Tàu', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hoàng Đình Khang', 'candidate61@example.test', v_hash, 20, 'MALE', 'Hà Nội', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Nguyễn Ngọc Diệp', 'candidate62@example.test', v_hash, 27, 'FEMALE', 'TP. Hồ Chí Minh', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trịnh Quang Thịnh', 'candidate63@example.test', v_hash, 34, 'MALE', 'Đà Nẵng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Đỗ Quỳnh Anh', 'candidate64@example.test', v_hash, 26, 'FEMALE', 'Huế', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Bùi Khánh Duy', 'candidate65@example.test', v_hash, 33, 'OTHER', 'Cần Thơ', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Phạm Thu Hà', 'candidate66@example.test', v_hash, 25, 'FEMALE', 'Hải Phòng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trần Văn Khánh', 'candidate67@example.test', v_hash, 32, 'MALE', 'Đà Lạt', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hồ Bảo Trân', 'candidate68@example.test', v_hash, 24, 'FEMALE', 'Nha Trang', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Lê Duy Anh', 'candidate69@example.test', v_hash, 31, 'MALE', 'Quy Nhơn', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Huỳnh Thanh Thảo', 'candidate70@example.test', v_hash, 23, 'FEMALE', 'Vũng Tàu', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hoàng Chí Thành', 'candidate71@example.test', v_hash, 30, 'MALE', 'Hà Nội', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Nguyễn Trà My', 'candidate72@example.test', v_hash, 22, 'FEMALE', 'TP. Hồ Chí Minh', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trịnh Khải Hoàn', 'candidate73@example.test', v_hash, 29, 'MALE', 'Đà Nẵng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Đỗ Hồng Nhung', 'candidate74@example.test', v_hash, 21, 'FEMALE', 'Huế', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Bùi Thiện Nhân', 'candidate75@example.test', v_hash, 28, 'MALE', 'Cần Thơ', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Phạm Trâm Anh', 'candidate76@example.test', v_hash, 20, 'FEMALE', 'Hải Phòng', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Trần Nhật Quang', 'candidate77@example.test', v_hash, 27, 'MALE', 'Đà Lạt', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Hồ Thảo Nguyên', 'candidate78@example.test', v_hash, 34, 'FEMALE', 'Nha Trang', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Lê Kim Long', 'candidate79@example.test', v_hash, 26, 'MALE', 'Quy Nhơn', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100'),
        ('Huỳnh Hạnh Nguyên', 'candidate80@example.test', v_hash, 33, 'FEMALE', 'Vũng Tàu', NULL, v_candidate, v_now - INTERVAL 80 DAY, 'seed100');
    INSERT INTO jobs (id, name, company_id, location, level, salary, quantity, description, start_date, end_date, active, created_at, created_by) VALUES
        (51, 'Java Security Engineer', 51, 'Hà Nội', 'INTERN', 5000000, 2, 'Xây dựng và cải tiến hệ thống thanh toán điện tử với Spring Security.', v_now - INTERVAL 55 DAY, v_now + INTERVAL 21 DAY, 1, v_now - INTERVAL 60 DAY, 'hr10@example.test'),
        (52, 'Java Persistence Developer', 52, 'TP. Hồ Chí Minh', 'FRESHER', 16000000, 3, 'Xây dựng và cải tiến hệ thống đặt phòng trực tuyến với Hibernate.', v_now - INTERVAL 54 DAY, v_now + INTERVAL 22 DAY, 1, v_now - INTERVAL 59 DAY, 'hr11@example.test'),
        (53, 'Next.js Developer', 53, 'Đà Nẵng', 'JUNIOR', 27000000, 4, 'Xây dựng và cải tiến hệ thống bán hàng đa kênh với Next.js.', v_now - INTERVAL 53 DAY, v_now + INTERVAL 23 DAY, 1, v_now - INTERVAL 58 DAY, 'hr12@example.test'),
        (54, 'Nuxt.js Developer', 54, 'Huế', 'MIDDLE', 38000000, 5, 'Xây dựng và cải tiến hệ thống quản lý vận tải với Nuxt.js.', v_now - INTERVAL 52 DAY, v_now + INTERVAL 24 DAY, 1, v_now - INTERVAL 57 DAY, 'hr13@example.test'),
        (55, 'NestJS Backend Developer', 55, 'Cần Thơ', 'SENIOR', 45000000, 6, 'Xây dựng và cải tiến hệ thống dạy học trực tuyến với NestJS.', v_now - INTERVAL 51 DAY, v_now + INTERVAL 25 DAY, 1, v_now - INTERVAL 56 DAY, 'hr14@example.test'),
        (56, 'Python API Developer', 56, 'Hải Phòng', 'INTERN', 6000000, 7, 'Xây dựng và cải tiến hệ thống phân tích dữ liệu với FastAPI.', v_now - INTERVAL 50 DAY, v_now + INTERVAL 26 DAY, 1, v_now - INTERVAL 55 DAY, 'hr15@example.test'),
        (57, 'Ruby Developer', 57, 'Remote', 'FRESHER', 17000000, 2, 'Xây dựng và cải tiến hệ thống dịch vụ đám mây với Ruby on Rails.', v_now - INTERVAL 49 DAY, v_now + INTERVAL 27 DAY, 1, v_now - INTERVAL 54 DAY, 'hr16@example.test'),
        (58, 'Symfony Developer', 58, 'Nha Trang', 'JUNIOR', 28000000, 3, 'Xây dựng và cải tiến hệ thống quản lý kho với Symfony.', v_now - INTERVAL 48 DAY, v_now + INTERVAL 28 DAY, 1, v_now - INTERVAL 53 DAY, 'hr17@example.test'),
        (59, '.NET Web Developer', 59, 'Quy Nhơn', 'MIDDLE', 35000000, 4, 'Xây dựng và cải tiến hệ thống quản lý nhân sự với ASP.NET Core.', v_now - INTERVAL 47 DAY, v_now + INTERVAL 29 DAY, 1, v_now - INTERVAL 52 DAY, 'hr18@example.test'),
        (60, 'Dart Mobile Developer', 60, 'Vũng Tàu', 'SENIOR', 46000000, 5, 'Xây dựng và cải tiến hệ thống giải trí số với Dart.', v_now - INTERVAL 46 DAY, v_now + INTERVAL 30 DAY, 1, v_now - INTERVAL 51 DAY, 'hr19@example.test'),
        (61, 'React Developer', 51, 'Hà Nội', 'FRESHER', 17000000, 6, 'Xây dựng và cải tiến hệ thống thanh toán điện tử với React Query.', v_now - INTERVAL 45 DAY, v_now + INTERVAL 31 DAY, 1, v_now - INTERVAL 50 DAY, 'hr10@example.test'),
        (62, 'UI Developer', 52, 'TP. Hồ Chí Minh', 'JUNIOR', 28000000, 7, 'Xây dựng và cải tiến hệ thống đặt phòng trực tuyến với Tailwind CSS.', v_now - INTERVAL 44 DAY, v_now + INTERVAL 32 DAY, 1, v_now - INTERVAL 49 DAY, 'hr11@example.test'),
        (63, 'Svelte Developer', 53, 'Đà Nẵng', 'MIDDLE', 35000000, 2, 'Xây dựng và cải tiến hệ thống bán hàng đa kênh với Svelte.', v_now - INTERVAL 43 DAY, v_now + INTERVAL 33 DAY, 1, v_now - INTERVAL 48 DAY, 'hr12@example.test'),
        (64, 'Django API Developer', 54, 'Remote', 'SENIOR', 46000000, 3, 'Xây dựng và cải tiến hệ thống quản lý vận tải với Django REST Framework.', v_now - INTERVAL 42 DAY, v_now + INTERVAL 34 DAY, 1, v_now - INTERVAL 47 DAY, 'hr13@example.test'),
        (65, 'Flask Developer', 55, 'Cần Thơ', 'INTERN', 7000000, 4, 'Xây dựng và cải tiến hệ thống dạy học trực tuyến với Flask.', v_now - INTERVAL 41 DAY, v_now + INTERVAL 35 DAY, 1, v_now - INTERVAL 46 DAY, 'hr14@example.test'),
        (66, 'Java Microservices Engineer', 56, 'Hải Phòng', 'FRESHER', 18000000, 5, 'Xây dựng và cải tiến hệ thống phân tích dữ liệu với Quarkus.', v_now - INTERVAL 40 DAY, v_now + INTERVAL 36 DAY, 1, v_now - INTERVAL 45 DAY, 'hr15@example.test'),
        (67, 'Cloud Native Java Developer', 57, 'Đà Lạt', 'JUNIOR', 25000000, 6, 'Xây dựng và cải tiến hệ thống dịch vụ đám mây với Micronaut.', v_now - INTERVAL 39 DAY, v_now + INTERVAL 37 DAY, 1, v_now - INTERVAL 44 DAY, 'hr16@example.test'),
        (68, 'Express.js Developer', 58, 'Nha Trang', 'MIDDLE', 36000000, 7, 'Xây dựng và cải tiến hệ thống quản lý kho với Express.js.', v_now - INTERVAL 55 DAY, v_now + INTERVAL 38 DAY, 1, v_now - INTERVAL 60 DAY, 'hr17@example.test'),
        (69, 'GraphQL Engineer', 59, 'Quy Nhơn', 'SENIOR', 47000000, 2, 'Xây dựng và cải tiến hệ thống quản lý nhân sự với GraphQL Federation.', v_now - INTERVAL 54 DAY, v_now + INTERVAL 39 DAY, 1, v_now - INTERVAL 59 DAY, 'hr18@example.test'),
        (70, 'Backend Platform Engineer', 60, 'Vũng Tàu', 'INTERN', 8000000, 3, 'Xây dựng và cải tiến hệ thống giải trí số với gRPC.', v_now - INTERVAL 53 DAY, v_now + INTERVAL 40 DAY, 1, v_now - INTERVAL 58 DAY, 'hr19@example.test'),
        (71, 'Oracle DBA', 51, 'Remote', 'JUNIOR', 25000000, 4, 'Xây dựng và cải tiến hệ thống thanh toán điện tử với Oracle Database.', v_now - INTERVAL 52 DAY, v_now + INTERVAL 41 DAY, 1, v_now - INTERVAL 57 DAY, 'hr10@example.test'),
        (72, 'SQL Server Developer', 52, 'TP. Hồ Chí Minh', 'MIDDLE', 36000000, 5, 'Xây dựng và cải tiến hệ thống đặt phòng trực tuyến với SQL Server.', v_now - INTERVAL 51 DAY, v_now + INTERVAL 42 DAY, 1, v_now - INTERVAL 56 DAY, 'hr11@example.test'),
        (73, 'NoSQL Engineer', 53, 'Đà Nẵng', 'SENIOR', 47000000, 6, 'Xây dựng và cải tiến hệ thống bán hàng đa kênh với Cassandra.', v_now - INTERVAL 50 DAY, v_now + INTERVAL 43 DAY, 1, v_now - INTERVAL 55 DAY, 'hr12@example.test'),
        (74, 'AWS Data Engineer', 54, 'Huế', 'INTERN', 8000000, 7, 'Xây dựng và cải tiến hệ thống quản lý vận tải với DynamoDB.', v_now - INTERVAL 49 DAY, v_now + INTERVAL 44 DAY, 1, v_now - INTERVAL 54 DAY, 'hr13@example.test'),
        (75, 'Analytics Engineer', 55, 'Cần Thơ', 'FRESHER', 15000000, 2, 'Xây dựng và cải tiến hệ thống dạy học trực tuyến với ClickHouse.', v_now - INTERVAL 48 DAY, v_now + INTERVAL 45 DAY, 1, v_now - INTERVAL 53 DAY, 'hr14@example.test'),
        (76, 'Data Pipeline Developer', 56, 'Hải Phòng', 'JUNIOR', 26000000, 3, 'Xây dựng và cải tiến hệ thống phân tích dữ liệu với Airflow.', v_now - INTERVAL 47 DAY, v_now + INTERVAL 21 DAY, 1, v_now - INTERVAL 52 DAY, 'hr15@example.test'),
        (77, 'Data Transformation Engineer', 57, 'Đà Lạt', 'MIDDLE', 37000000, 4, 'Xây dựng và cải tiến hệ thống dịch vụ đám mây với dbt.', v_now - INTERVAL 46 DAY, v_now + INTERVAL 22 DAY, 1, v_now - INTERVAL 51 DAY, 'hr16@example.test'),
        (78, 'Data Warehouse Engineer', 58, 'Remote', 'SENIOR', 48000000, 5, 'Xây dựng và cải tiến hệ thống quản lý kho với Snowflake.', v_now - INTERVAL 45 DAY, v_now + INTERVAL 23 DAY, 1, v_now - INTERVAL 50 DAY, 'hr17@example.test'),
        (79, 'Lakehouse Engineer', 59, 'Quy Nhơn', 'INTERN', 5000000, 6, 'Xây dựng và cải tiến hệ thống quản lý nhân sự với Databricks.', v_now - INTERVAL 44 DAY, v_now + INTERVAL 24 DAY, 1, v_now - INTERVAL 49 DAY, 'hr18@example.test'),
        (80, 'Stream Processing Engineer', 60, 'Vũng Tàu', 'FRESHER', 16000000, 7, 'Xây dựng và cải tiến hệ thống giải trí số với Flink.', v_now - INTERVAL 43 DAY, v_now + INTERVAL 25 DAY, 1, v_now - INTERVAL 48 DAY, 'hr19@example.test'),
        (81, 'Site Reliability Engineer', 51, 'Hà Nội', 'MIDDLE', 37000000, 2, 'Xây dựng và cải tiến hệ thống thanh toán điện tử với Prometheus.', v_now - INTERVAL 42 DAY, v_now + INTERVAL 26 DAY, 1, v_now - INTERVAL 47 DAY, 'hr10@example.test'),
        (82, 'Observability Engineer', 52, 'TP. Hồ Chí Minh', 'SENIOR', 48000000, 3, 'Xây dựng và cải tiến hệ thống đặt phòng trực tuyến với Grafana.', v_now - INTERVAL 41 DAY, v_now + INTERVAL 27 DAY, 1, v_now - INTERVAL 46 DAY, 'hr11@example.test'),
        (83, 'Automation Engineer', 53, 'Đà Nẵng', 'INTERN', 5000000, 4, 'Xây dựng và cải tiến hệ thống bán hàng đa kênh với Ansible.', v_now - INTERVAL 40 DAY, v_now + INTERVAL 28 DAY, 1, v_now - INTERVAL 45 DAY, 'hr12@example.test'),
        (84, 'Kubernetes Engineer', 54, 'Huế', 'FRESHER', 16000000, 5, 'Xây dựng và cải tiến hệ thống quản lý vận tải với Helm.', v_now - INTERVAL 39 DAY, v_now + INTERVAL 29 DAY, 1, v_now - INTERVAL 44 DAY, 'hr13@example.test'),
        (85, 'GitOps Engineer', 55, 'Remote', 'JUNIOR', 27000000, 6, 'Xây dựng và cải tiến hệ thống dạy học trực tuyến với Argo CD.', v_now - INTERVAL 55 DAY, v_now + INTERVAL 30 DAY, 1, v_now - INTERVAL 60 DAY, 'hr14@example.test'),
        (86, 'Build Engineer', 56, 'Hải Phòng', 'MIDDLE', 38000000, 7, 'Xây dựng và cải tiến hệ thống phân tích dữ liệu với GitHub Actions.', v_now - INTERVAL 54 DAY, v_now + INTERVAL 31 DAY, 1, v_now - INTERVAL 59 DAY, 'hr15@example.test'),
        (87, 'Cloud Architect', 57, 'Đà Lạt', 'SENIOR', 45000000, 2, 'Xây dựng và cải tiến hệ thống dịch vụ đám mây với Google Cloud.', v_now - INTERVAL 53 DAY, v_now + INTERVAL 32 DAY, 1, v_now - INTERVAL 58 DAY, 'hr16@example.test'),
        (88, 'OpenShift Administrator', 58, 'Nha Trang', 'INTERN', 6000000, 3, 'Xây dựng và cải tiến hệ thống quản lý kho với OpenShift.', v_now - INTERVAL 52 DAY, v_now + INTERVAL 33 DAY, 1, v_now - INTERVAL 57 DAY, 'hr17@example.test'),
        (89, 'Web Infrastructure Engineer', 59, 'Quy Nhơn', 'FRESHER', 17000000, 4, 'Xây dựng và cải tiến hệ thống quản lý nhân sự với Nginx.', v_now - INTERVAL 51 DAY, v_now + INTERVAL 34 DAY, 1, v_now - INTERVAL 56 DAY, 'hr18@example.test'),
        (90, 'Kernel Developer', 60, 'Vũng Tàu', 'JUNIOR', 28000000, 5, 'Xây dựng và cải tiến hệ thống giải trí số với Linux Kernel.', v_now - INTERVAL 50 DAY, v_now + INTERVAL 35 DAY, 1, v_now - INTERVAL 55 DAY, 'hr19@example.test'),
        (91, 'Java Test Engineer', 61, 'Hà Nội', 'SENIOR', 45000000, 6, 'Xây dựng và cải tiến hệ thống thanh toán điện tử với JUnit.', v_now - INTERVAL 49 DAY, v_now - INTERVAL 1 DAY, 1, v_now - INTERVAL 54 DAY, 'seed100'),
        (92, 'Frontend Test Engineer', 62, 'Remote', 'INTERN', 6000000, 7, 'Xây dựng và cải tiến hệ thống đặt phòng trực tuyến với Cypress.', v_now - INTERVAL 48 DAY, v_now - INTERVAL 2 DAY, 1, v_now - INTERVAL 53 DAY, 'seed100'),
        (93, 'Mobile QA Engineer', 63, 'Đà Nẵng', 'FRESHER', 17000000, 2, 'Xây dựng và cải tiến hệ thống bán hàng đa kênh với Appium.', v_now - INTERVAL 47 DAY, v_now - INTERVAL 3 DAY, 1, v_now - INTERVAL 52 DAY, 'seed100'),
        (94, 'Load Test Engineer', 64, 'Huế', 'JUNIOR', 28000000, 3, 'Xây dựng và cải tiến hệ thống quản lý vận tải với Gatling.', v_now - INTERVAL 46 DAY, v_now - INTERVAL 4 DAY, 1, v_now - INTERVAL 51 DAY, 'seed100'),
        (95, 'BI Analyst', 65, 'Cần Thơ', 'MIDDLE', 35000000, 4, 'Xây dựng và cải tiến hệ thống dạy học trực tuyến với Tableau.', v_now - INTERVAL 45 DAY, v_now + INTERVAL 40 DAY, 0, v_now - INTERVAL 50 DAY, 'seed100'),
        (96, 'Deep Learning Engineer', 66, 'Hải Phòng', 'SENIOR', 46000000, 5, 'Xây dựng và cải tiến hệ thống phân tích dữ liệu với Keras.', v_now - INTERVAL 44 DAY, v_now + INTERVAL 41 DAY, 0, v_now - INTERVAL 49 DAY, 'seed100'),
        (97, 'Image Processing Engineer', 67, 'Đà Lạt', 'INTERN', 7000000, 6, 'Xây dựng và cải tiến hệ thống dịch vụ đám mây với OpenCV.', v_now - INTERVAL 43 DAY, v_now + INTERVAL 42 DAY, 0, v_now - INTERVAL 48 DAY, 'seed100'),
        (98, 'AI Research Engineer', 68, 'Nha Trang', 'FRESHER', 18000000, 7, 'Xây dựng và cải tiến hệ thống quản lý kho với PyTorch Lightning.', v_now + INTERVAL 1 DAY, v_now + INTERVAL 43 DAY, 1, v_now - INTERVAL 47 DAY, 'seed100'),
        (99, 'Unity Developer', 69, 'Remote', 'JUNIOR', 25000000, 2, 'Xây dựng và cải tiến hệ thống quản lý nhân sự với Unity.', v_now + INTERVAL 2 DAY, v_now + INTERVAL 44 DAY, 1, v_now - INTERVAL 46 DAY, 'seed100'),
        (100, 'Unreal Developer', 70, 'Vũng Tàu', 'MIDDLE', 36000000, 3, 'Xây dựng và cải tiến hệ thống giải trí số với Unreal Engine.', v_now + INTERVAL 3 DAY, v_now + INTERVAL 45 DAY, 1, v_now - INTERVAL 45 DAY, 'seed100');

    INSERT INTO job_skill (job_id, skill_id)
    SELECT j.id, s.id FROM jobs j JOIN skills s ON s.id = j.id WHERE j.id BETWEEN 51 AND 100;

    INSERT INTO subscribers (id, name, email, created_at, created_by)
    SELECT CAST(SUBSTRING(u.email, 10, 2) AS UNSIGNED) + 10, u.name, u.email,
           v_now - INTERVAL 32 DAY, 'seed100'
    FROM users u WHERE u.created_by = 'seed100' AND u.role_id = v_candidate;

    INSERT INTO subscribers (id, name, email, created_at, created_by) VALUES
        (91, 'An Nguyễn', 'guest11@example.test', v_now - INTERVAL 11 DAY, 'seed100'),
        (92, 'Bình Nguyễn', 'guest12@example.test', v_now - INTERVAL 12 DAY, 'seed100'),
        (93, 'Châu Nguyễn', 'guest13@example.test', v_now - INTERVAL 13 DAY, 'seed100'),
        (94, 'Dương Nguyễn', 'guest14@example.test', v_now - INTERVAL 14 DAY, 'seed100'),
        (95, 'Giang Nguyễn', 'guest15@example.test', v_now - INTERVAL 15 DAY, 'seed100'),
        (96, 'Hà Nguyễn', 'guest16@example.test', v_now - INTERVAL 16 DAY, 'seed100'),
        (97, 'Khanh Nguyễn', 'guest17@example.test', v_now - INTERVAL 17 DAY, 'seed100'),
        (98, 'Lan Nguyễn', 'guest18@example.test', v_now - INTERVAL 18 DAY, 'seed100'),
        (99, 'Minh Nguyễn', 'guest19@example.test', v_now - INTERVAL 19 DAY, 'seed100'),
        (100, 'Nam Nguyễn', 'guest20@example.test', v_now - INTERVAL 20 DAY, 'seed100');

    INSERT INTO subscriber_skill (subscriber_id, skill_id)
    SELECT s.id, k.id FROM subscribers s JOIN skills k ON k.id = s.id
    WHERE s.id BETWEEN 51 AND 100;

    -- 40 ứng viên nộp vào tin tương ứng với kỹ năng, 10 người nộp thêm tin khác.
    INSERT INTO resumes (user_id, job_id, email, url, status, created_at, created_by, updated_at, updated_by)
    SELECT u.id, j.id, u.email, CONCAT('cv-', SUBSTRING_INDEX(u.email, '@', 1), '.pdf'),
           ELT(1 + MOD(j.id - 51, 4), 'APPROVED', 'REJECTED', 'PENDING', 'REVIEWING'),
           v_now - INTERVAL (5 + MOD(j.id, 24)) DAY, u.email,
           IF(MOD(j.id - 51, 4) = 2, NULL, v_now - INTERVAL (3 + MOD(j.id, 24)) DAY),
           IF(MOD(j.id - 51, 4) = 2, NULL, j.created_by)
    FROM subscribers s JOIN users u ON u.email = s.email
    JOIN jobs j ON j.id = s.id OR (s.id <= 60 AND j.id = s.id + 11)
    WHERE s.id BETWEEN 51 AND 90 AND u.created_by = 'seed100';

    IF (SELECT COUNT(*) FROM companies) <> 100
       OR (SELECT COUNT(*) FROM skills) <> 100
       OR (SELECT COUNT(*) FROM roles) <> 100
       OR (SELECT COUNT(*) FROM permissions) <> 100
       OR (SELECT COUNT(*) FROM users) <> 100
       OR (SELECT COUNT(*) FROM jobs) <> 100
       OR (SELECT COUNT(*) FROM resumes) <> 100
       OR (SELECT COUNT(*) FROM subscribers) <> 100
       OR (SELECT COUNT(*) FROM job_skill) <> 100
       OR (SELECT COUNT(*) FROM subscriber_skill) <> 100
       OR (SELECT COUNT(*) FROM permission_role) <> 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unexpected row count. Rolling back seed.';
    END IF;
    COMMIT;
    SELECT 'OK: 11 x 100 = 1100 rows' AS seed_status;
END$$
DELIMITER ;
CALL jobhunter_expand_100_v1();
DROP PROCEDURE jobhunter_expand_100_v1;

SELECT 'companies' AS table_name, COUNT(*) AS row_count FROM companies
UNION ALL
SELECT 'skills' AS table_name, COUNT(*) AS row_count FROM skills
UNION ALL
SELECT 'roles' AS table_name, COUNT(*) AS row_count FROM roles
UNION ALL
SELECT 'permissions' AS table_name, COUNT(*) AS row_count FROM permissions
UNION ALL
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'jobs' AS table_name, COUNT(*) AS row_count FROM jobs
UNION ALL
SELECT 'resumes' AS table_name, COUNT(*) AS row_count FROM resumes
UNION ALL
SELECT 'subscribers' AS table_name, COUNT(*) AS row_count FROM subscribers
UNION ALL
SELECT 'job_skill' AS table_name, COUNT(*) AS row_count FROM job_skill
UNION ALL
SELECT 'subscriber_skill' AS table_name, COUNT(*) AS row_count FROM subscriber_skill
UNION ALL
SELECT 'permission_role' AS table_name, COUNT(*) AS row_count FROM permission_role;
