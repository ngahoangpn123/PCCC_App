# PCCC_App — Supabase backend v0.1

Bản SQL nền tảng, chưa chạy trên Supabase. Dùng project thử nghiệm mới, không chạy trên dữ liệu thật. Không chứa key. 24 bảng theo DATABASE_DESIGN.md. Không đổi Flutter hoặc Locator trong đợt này.

## Cài đặt
1. Tạo project Supabase, chọn mật khẩu database mạnh. Authentication > Providers > Email: bật Email, giữ xác nhận email cho production.
2. SQL Editor: chạy từng file trong supabase/migrations theo thứ tự 001–004, mỗi file một lần. Nếu lỗi, dừng và kiểm tra; không bỏ qua lỗi. Hoặc dùng CLI `supabase link --project-ref <ref>` rồi `supabase db push` từ project đã `supabase init` và sao chép migrations.
3. Tạo hai tài khoản thử nghiệm qua Authentication > Users. Profile tự sinh bằng trigger. Từ client đã đăng nhập gọi `supabase.rpc('create_facility', params: {'p_code':'TEST-A','p_name':'Cơ sở thử A'})`. RPC tạo cơ sở và owner trong một transaction.
4. Kiểm tra bằng client với publishable key và JWT người dùng, không dùng SQL Editor/service_role để kết luận RLS. Xem TESTS.md.
5. Flutter: main.dart hiện đã đọc SUPABASE_URL và SUPABASE_PUBLISHABLE_KEY. Tạo env/dev.json từ mẫu; chạy flutter run --dart-define-from-file=env/dev.json. Việc này chỉ khởi tạo SDK; Locator vẫn Mock. Không bật Supabase repositories còn stub.

## Quyền và giới hạn
Owner quản lý dữ liệu cơ sở; pccc_officer ghi nghiệp vụ chung; team_lead ghi nhân sự/phân công/điểm danh; equipment_manager ghi phương tiện/kiểm tra. Bốn vai trò này đọc dữ liệu nghiệp vụ cùng cơ sở; assignee mặc định không đọc nghiệp vụ cho tới khi có phân quyền từng nhiệm vụ. Membership chỉ quản trị server cấp, chưa có RPC mời người dùng. Không cấp xóa cứng. Audit table chưa có trigger ghi. Trách nhiệm và minh chứng trách nhiệm chỉ backend quản trị ghi; chưa có bộ đánh giá tiêu chí. Catalog LR01–LR12 đều draft. Chưa sinh danh mục tự động, chưa có view tiến độ hồ sơ vì chưa có tiêu chí và xác minh tệp đầy đủ. View lịch có cả hoạt động quá khứ và tương lai; hạn hồ sơ hiện bao gồm cả hồ sơ đã hoàn thành vì chưa có bộ đánh giá. Thông báo có bảng và quyền đánh dấu đọc, chưa có job sinh cảnh báo.

Storage private: đăng ký metadata trước, sau đó upload với upsert:false vào facility-documents, đường dẫn facility_uuid/dossiers/version_uuid/file_uuid.ext hoặc facility_uuid/activities/session_uuid/file_uuid.ext. Policy kiểm tra metadata và quyền. Metadata không chứng minh upload thành công; cần kiểm tra đối tượng thật trước đánh giá. Không cấp ghi đè/xóa; quản trị xử lý metadata/tệp mồ côi. Chưa có khóa chốt tập hợp tệp của phiên bản đã ký; không dùng cho hồ sơ chính thức trước khi bổ sung. Signed URL ngắn hạn; URL đã phát hành có thể còn hiệu lực sau thu hồi quyền.

## Tích hợp tiếp theo
Auth + chọn/tạo cơ sở → facility/dossier → team → equipment → training → calendar/notifications → profile. Đối chiếu DTO Dart với schema (UUID, enum, date/time); AppSession mặc định f1 phải thay bằng UUID thật. Không trộn Mock và dữ liệu thật trong dashboard. Không đưa service_role hoặc mật khẩu DB vào app. Chưa triển khai repository Dart, upload UI, export PDF/ZIP, scheduler hay Edge Functions.
