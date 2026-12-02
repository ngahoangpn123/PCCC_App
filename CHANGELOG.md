# CHANGELOG — UI v3

Bản tái cấu trúc thử nghiệm; chưa chạy Flutter analyze/build. Không thêm thư viện, không nối Supabase.

## File thêm
- `lib/core/legal/responsibility_summary.dart`
- `lib/features/training/screens/activity_screen.dart`

## File sửa
- `lib/core/mock/mock_database.dart`
- `lib/features/calendar/data/calendar_repository.dart`
- `lib/features/equipment/screens/equipment_detail_screen.dart`
- `lib/features/equipment/screens/equipment_list_screen.dart`
- `lib/features/facility/data/facility_repository.dart`
- `lib/features/facility/models/dossier.dart`
- `lib/features/facility/screens/dossier_detail_screen.dart`
- `lib/features/facility/screens/dossier_form_screen.dart`
- `lib/features/facility/screens/dossier_list_tab.dart`
- `lib/features/facility/screens/facility_hub_screen.dart`
- `lib/features/facility/screens/facility_info_tab.dart`
- `lib/features/facility/screens/form_template_detail_screen.dart`
- `lib/features/home/screens/home_screen.dart`
- `lib/features/management/management_modules.dart`
- `lib/features/management/screens/management_screen.dart`
- `lib/features/notifications/data/notification_repository.dart`
- `lib/features/notifications/screens/notification_detail_screen.dart`
- `lib/features/notifications/screens/notifications_screen.dart`
- `lib/features/profile/screens/profile_screen.dart`
- `lib/features/shell/main_shell.dart`
- `lib/features/team/screens/team_hub_screen.dart`
- `lib/features/training/models/training.dart`
- `lib/features/training/screens/training_hub_screen.dart`
- `lib/features/training/screens/training_session_detail_screen.dart`
- `lib/features/training/screens/training_session_form_screen.dart`

## Giới hạn
- Danh mục và tiêu chí hồ sơ/trách nhiệm là mock, chưa xác minh pháp lý; chưa đủ quy tắc áp dụng, chữ ký, kỳ hồ sơ và phiên bản tệp.
- Tuyên truyền dùng lại TrainingSession với loại riêng; chưa có model chuyên biệt.
- Chỉ lưu tên tệp, xuất hồ sơ chỉ xem trước.
- Lịch và thông báo tổng hợp từ dữ liệu mẫu; chưa có thông báo nền, chưa đủ hạn khắc phục và lịch sử thông báo.
- Dữ liệu seed nghiệp vụ thuộc f1; cơ sở khác bắt đầu trống, có danh mục hồ sơ gợi ý.
- Module cũ giữ lại để tương thích; chưa dọn toàn bộ phụ thuộc và logic cũ.
- Đã kiểm tra đường dẫn import tương đối, chưa kiểm tra kiểu Dart hoặc chạy app.
