insert into public.legal_requirements(code,title,verification_status) values
('LR01','Tuyên truyền, phổ biến, huấn luyện','draft'),
('LR02','Thành lập đội hoặc phân công','draft'),
('LR03','Ban hành, phổ biến, niêm yết nội quy','draft'),
('LR04','Kiểm tra, đôn đốc, giám sát, khắc phục','draft'),
('LR05','Duy trì điều kiện an toàn','draft'),
('LR06','Trang bị phương tiện/hệ thống','draft'),
('LR07','Quản lý, bảo quản, bảo dưỡng','draft'),
('LR08','Xây dựng và thực tập phương án','draft'),
('LR09','Tổ chức chữa cháy, CNCH khi sự cố','draft'),
('LR10','Khắc phục hậu quả','draft'),
('LR11','Lập và quản lý hồ sơ','draft'),
('LR12','Khai báo, cập nhật dữ liệu, truyền tin báo cháy','draft')
on conflict(code,version) do nothing;
