# Kiểm thử chấp nhận (chưa chạy)

- A/B: tạo hai user và hai cơ sở bằng RPC. A đọc/ghi cơ sở A; không đọc được B, insert B bị từ chối.
- A thử đổi facility_id của member sang B: bị từ chối; tạo attendance với member của B: FK từ chối.
- A thử insert/update facility_users để tự nâng quyền: bị từ chối.
- A thử sửa catalog hoặc completed_at của responsibility_instances: bị từ chối.
- A tạo phiên bản hồ sơ mới, thử sửa/xóa phiên bản cũ: bị từ chối.
- A đăng ký metadata đúng template, upload đúng path; B không đọc/upload; upload không metadata bị từ chối.
- Kiểm tra tệp metadata sai template không upload được. Kiểm tra lỗi upload không được tính là hoàn thành.
- Tạo hai training_sessions khác kind cùng ngày; calendar_events trả cả hai. Kiểm tra múi giờ Việt Nam.
- Kiểm tra user chưa đăng nhập không đọc bảng. Thu hồi membership và kiểm tra truy vấn mới bị từ chối.
- Kiểm tra role team_lead không sửa equipment; equipment_manager không sửa members.
- Kiểm tra notifications chỉ người nhận đọc và chỉ cập nhật read_at.
