# PROGRESS — PCCC_App (bản cập nhật đề xuất 10/12/2026)

## Trạng thái hiện hành (ưu tiên hơn nhật ký lịch sử bên dưới)

- [x] Người dùng xác nhận UI hiện tại khá ổn; kết thúc giai đoạn thiết kế UI.
- [x] Điều hướng đã thống nhất: Trang chủ · Quản lý · Hồ sơ · Hoạt động · Cá nhân; chuông thông báo.
- [x] Trang chủ có header cơ sở, tiến độ hồ sơ/trách nhiệm và nội dung cần hoàn thành.
- [x] Lịch tháng trong Hoạt động, chọn ngày xem sự kiện; yêu cầu bao gồm tuyên truyền và huấn luyện.
- [ ] Xác nhận patch Quản lý hai tab con Nhân viên (mặc định) và Phương tiện đã áp dụng và chạy trên máy người dùng.
- [ ] Xác nhận lịch hiển thị cả tuyên truyền và huấn luyện quá khứ/tương lai sau patch.
- [ ] Chạy flutter analyze và kiểm thử hồi quy bản cuối; chưa có kết quả mới.
- [x] Soạn báo cáo Chương 3 và bản dự thảo LEGAL_REQUIREMENTS.md, BUSINESS_RULES.md, DATABASE_DESIGN.md.
- [ ] Xác minh toàn văn pháp luật, điều kiện áp dụng, biểu mẫu và thời hạn; duyệt quy tắc.
- [ ] Chốt schema và tạo/chạy migration Supabase, RLS, Storage, seed.
- [ ] Triển khai Auth và các Supabase repository; chưa nối backend.
- [ ] Tệp thật, xuất PDF + ZIP, thông báo nền và kiểm thử bảo mật.

## Quyết định phạm vi mới

Quản lý bỏ màn hình trung gian hai card, dùng hai tab con trực tiếp. Phân công vẫn thuộc Nhân viên. Lịch tháng luôn hiển thị, không có danh sách Sắp tới độc lập. Không khôi phục module tự nghiệm thu/hậu kiểm, ca trực, báo cáo tổng hợp độc lập; giữ hồ sơ và trách nhiệm tương ứng nếu áp dụng. Các quyết định này cần đồng bộ PROJECT_CONTEXT.md mục 4, 5.3, 5.4. Giữ kiến trúc, bảng màu, Mock data; không tự thêm package.

## Việc tiếp theo

1. Xác nhận patch UI và kiểm thử hồi quy.
2. Xác minh danh mục pháp lý và thuộc tính cơ sở.
3. Duyệt BUSINESS_RULES và DATABASE_DESIGN, đối chiếu model Dart.
4. Triển khai migration và kiểm thử RLS trước khi chuyển Locator sang Supabase.
5. Tích hợp từng repository và kiểm thử từng chức năng.

## Nhật ký lịch sử trước tái cấu trúc

Phần dưới giữ nguyên nội dung PROGRESS cũ để truy vết. Các mô tả tab, module, TODO cũ không phải phạm vi MVP hiện hành. Không coi trạng thái cũ là xác nhận triển khai mới.

# PROGRESS — PCCC_App

File tiến độ, **cập nhật thường xuyên**. Sau mỗi lần sửa, tải bản mới lên Project files của ChatGPT (xóa bản cũ).
Kiến trúc và quy tắc nghiệp vụ nằm ở `PROJECT_CONTEXT.md`. Danh sách màn hình chi tiết nằm ở `README.md` của repo.

Cập nhật lần cuối: 26/11/2026 (đối chiếu với `skeleton.txt` và các file nền tảng của repo)

Ký hiệu mức tin cậy trong bản đồ file: **✓** đã đọc code · **S** xác nhận qua tên lớp/import (chưa đọc logic) · **?** suy đoán.

## 1. Trạng thái hiện tại

- Flutter, dự án `pccc_app`, repo `PCCC_App`, nhánh `flutter`. Có 1 cộng tác viên trên GitHub.
- **Giao diện gần như đầy đủ cho mọi chức năng, dữ liệu mẫu nằm trong bộ nhớ** (tắt app là mất dữ liệu thêm mới).
- **Chưa nối Supabase** (✓): `main.dart` chỉ khởi tạo Supabase khi có `env/dev.json`; các lớp `Supabase...Repository` là khung rỗng, gọi vào sẽ ném lỗi "Chưa nối Supabase".
- Chưa có thư viện ngoài ngoài `supabase_flutter` (✓ `pubspec.yaml`): chưa có `mobile_scanner`, `image_picker`, `file_picker`, `url_launcher`, `qr_flutter`.
- Code có nhiều ghi chú `///` tiếng Việt và `TODO` (✓ các file đã đọc); README liệt kê các TODO ở mục 6.
- Chưa xác nhận: những màn hình nào đã chạy thử trên máy ảo và đã commit.

## 2. Kiến trúc (✓ từ `locator.dart`, `app_session.dart`, `facility_repository.dart`)

- **Không dùng thư viện quản lý state.** Dùng `StatefulWidget` + `Future` (S), kèm một `ChangeNotifier` duy nhất là `AppSession`.
- **`Locator` (service locator tự viết)** trong `core/di/locator.dart` là nơi DUY NHẤT chọn nguồn dữ liệu. Màn hình gọi dạng `Locator.facility.getFacilities()`. Hiện toàn bộ trỏ tới `Mock...Repository`.
- **Mỗi tính năng có repository 3 lớp** trong `data/`: lớp trừu tượng (hợp đồng) + `Mock...` (dữ liệu mẫu) + `Supabase...` (khung rỗng). Khi nối Supabase: viết lớp Supabase, rồi đổi từng dòng trong `locator.dart`, màn hình không phải sửa.
- **`MockDatabase.instance`** (✓) là "cơ sở dữ liệu" trong bộ nhớ, tạo dữ liệu mẫu trong `_seed()`. Hàm `mockDelay(...)` giả lập độ trễ 250 ms.
- **`AppSession.instance`** (✓) lưu cơ sở đang chọn (`currentFacilityId`, `currentFacilityName`, mặc định `f1`), gọi `switchFacility(...)` để đổi.
- Quy tắc nghiệp vụ nằm trong repository, ví dụ (✓): `MockFacilityRepository.saveFacility` đổi trạng thái PC01 sang "cần cập nhật" khi sửa thông tin cơ sở (hạn 72 giờ).

## 3. Điều hướng (✓ `main_shell.dart`, `management_modules.dart`)

- Khởi động: `main.dart` → `PcccApp` (`app.dart`, tiếng Việt, theme `AppTheme.light`) → `SplashScreen` → đăng nhập → `MainShell`.
- `MainShell` có 5 tab theo thứ tự: **Trang chủ · Quản lý · Lịch · Thông báo · Cá nhân**. Tab Thông báo có số chưa đọc. Mỗi lần đổi tab sẽ tải lại dữ liệu tab đó.
- Tab Quản lý lấy danh sách từ `managementModules` (7 mục): Tự nghiệm thu & hậu kiểm (nổi bật) · Hồ sơ cơ sở · Đội PCCC & CNCH · Phương tiện PCCC · Huấn luyện, bồi dưỡng · Phương án & thực tập · Báo cáo tổng hợp.

## 4. Nhật ký quyết định

### Giai đoạn 1 — Kotlin + Jetpack Compose + Room (đã bỏ)
- Làm MVP, hạn 2 tháng. Đã có Room (bảng Facility), khung Compose, danh sách cơ sở, form thêm cơ sở 2 bước. Toàn bộ đã bị thay thế, chỉ giữ làm tham khảo ý tưởng.

### Giai đoạn 2 — Flutter + Supabase (hiện tại)
- **16/10:** Làm xong toàn bộ UI tĩnh trước, rồi mới nối dữ liệu/logic. Giao diện nền sáng, đỏ đô – trắng – vàng đồng.
- **20/10:** Làm lại từ đầu bằng Flutter (ưu tiên Android, sau đó iOS), backend Supabase. IDE: Android Studio.
- **07/11:** Thay code Kotlin bằng dự án Flutter, nhánh `flutter`; thêm cộng tác viên.
- **Phạm vi đã mở rộng so với `APP_PCCC.md`** (theo README): thêm module **Tự nghiệm thu PC18 & sẵn sàng hậu kiểm, khai báo PC01**, **Báo cáo tổng hợp**, danh mục pháp lý (`core/legal`); đổi tên tab thứ 2 thành **Quản lý**; kho biểu mẫu gồm 18 mẫu PC + 2 mẫu TT 36.

## 5. Bản đồ file `lib/`

### Gốc
- `main.dart` ✓ — khởi động; khởi tạo Supabase chỉ khi có `SUPABASE_URL` và `SUPABASE_PUBLISHABLE_KEY` (truyền bằng `--dart-define-from-file=env/dev.json`)
- `app.dart` ✓ — `PcccApp`: MaterialApp, theme, ngôn ngữ vi/en, màn đầu là `SplashScreen`

### core/ (dùng chung)
- `di/locator.dart` ✓ — `Locator`: chọn nguồn dữ liệu cho 10 repository (auth, facility, team, equipment, training, drills, notifications, calendar, profile, acceptance)
- `mock/mock_database.dart` ✓ (570 dòng) — `MockDatabase`: toàn bộ danh sách dữ liệu mẫu, `currentFacility`, `pc01For(facilityId)`, `newAcceptance(...)` (hồ sơ nghiệm thu trống: 6 bước, 21 hạng mục, 3 thông số đo, 4 chữ ký)
- `session/app_session.dart` ✓ — cơ sở đang chọn
- `supabase/supabase_service.dart` ✓ — chỉ chứa ghi chú kế hoạch nối database, chưa có code
- `legal/legal_catalog.dart` S (166 dòng) — `CatalogItem`, `MeasureSpec`; danh mục HT1–HT16, 21 hạng mục nghiệm thu, 9 nhóm trách nhiệm, ngưỡng đo, giờ huấn luyện, 7 vai trò (theo README)
- `models/history_entry.dart` S — `HistoryEntry` (lịch sử thay đổi, dùng cho dossier, member...)
- `theme/app_colors.dart`, `app_theme.dart` S — màu và theme
- `utils/formatters.dart`, `ui_helpers.dart` S — định dạng ngày, hàm hỗ trợ giao diện
- `widgets/` S — `AsyncBody<T>`, `AttachmentList`, `ChoiceFilterBar<T>`, `EmptyState`, `AppTextField`/`DatePickerField`/`TimePickerField`/`DropdownField`/`FormSectionTitle`/`BottomActionBar` (trong `form_fields.dart`), `HistoryTimeline`, `InfoSection`/`InfoRow`, `PersonAvatar`, `SearchBox`, `SectionHeader`, `StatusChip`, `StatCard`

### features/ (mỗi thư mục một tính năng: `models/`, `data/`, `screens/`)
- `shell/main_shell.dart` ✓ — khung 5 tab (mục 3)
- `management/management_modules.dart` ✓ — danh sách module; `screens/management_screen.dart` S
- `auth/` S — repository + `SplashScreen` (có `AppLogo`), `LoginScreen` (vào `MainShell`), `RegisterScreen`, `ForgotPasswordScreen`
- `home/screens/home_screen.dart` S (**652 dòng, file lớn nhất**) — thẻ cơ sở, thanh trạng thái pháp lý, banner PC18, việc cần xử lý, lịch 7 ngày; đọc dữ liệu từ nhiều tính năng
- `facility/` — Hồ sơ cơ sở
  - `models/facility.dart`, `dossier.dart`, `form_template.dart` S
  - `data/facility_repository.dart` ✓ — facilities, form templates, dossiers
  - `screens/facility_hub_screen.dart` ✓ (3 tab: Thông tin · Kho biểu mẫu · Theo dõi hồ sơ); `facility_info_tab`, `facility_edit_screen`, `form_library_tab`, `form_template_detail_screen`, `dossier_list_tab`, `dossier_detail_screen`, `dossier_form_screen` S
- `team/` — Đội PCCC & CNCH: model `Member`, `Shift`; màn `team_hub_screen` (+ banner mô hình tổ chức), `member_*`, `shift_*`, tab `shift_schedule`, `task_assignment`, `team_alerts`, `training_capacity` S
- `equipment/` — Thiết bị: model `Equipment`, `InspectionRecord`, `EquipmentStatus`; màn danh sách, chi tiết, form, `inspection_screen`, `qr_scan_screen` S
- `training/` — Huấn luyện: model `TrainingPlan`, `TrainingSession`, `Attendance`; màn hub (tab kế hoạch/buổi), chi tiết và form của kế hoạch và buổi S
- `drills/` — Phương án và diễn tập: model `Scenario`, `Drill`, `DrillStage`, `FixTask`; màn hub, chi tiết, form cho phương án (`scenario_*`) và đợt diễn tập (`drill_*`) S
- `acceptance/` — Tự nghiệm thu và hậu kiểm S: model (`ProjectAcceptance`, `AcceptanceStep`, `Measurement`, `SignOff`, `ReadinessItem`, `RemediationItem`, `PostInspection`, `Pc01Declaration`...); màn `acceptance_hub` (quy trình 6 bước), `acceptance_step`, `readiness_screen` (sẵn sàng hậu kiểm), `inspection_mode_screen` (chế độ tiếp đoàn), `pc01_declaration_screen` (khai báo PC01, đếm ngược 72 giờ)
- `calendar/` S — `CalendarEvent`/`EventKind`; `calendar_screen` (ngày/tuần/tháng, lịch trực và lịch sự kiện tách riêng); `widgets/month_grid.dart`; repository tổng hợp sự kiện từ acceptance, facility, training...
- `notifications/` S — `AppNotification` (+ `NotifCategory`, `NotifPriority`, `NotifTarget`); danh sách có lọc, chi tiết (xác nhận đã xử lý); `notification_router.dart` chuyển từ thông báo sang đúng màn hình liên quan
- `profile/` S — `UserAccount`, `DelegatedUser`, `ActivityLog`, `NotificationSettings`, `SignatureSettings`; màn tài khoản, đổi cơ sở, ủy quyền, cài đặt thông báo, bảo mật, chữ ký, nhật ký, trợ giúp
- `reports/screens/report_screen.dart` S — báo cáo tổng hợp (điểm sẵn sàng, hồ sơ, thiết bị, đội, huấn luyện, thực tập)

### Quan hệ phụ thuộc đáng chú ý (S, từ import)
- `home`, `reports`, `calendar`, `notification_router` đọc dữ liệu từ nhiều tính năng khác. Sửa model của một tính năng có thể ảnh hưởng 4 nơi này.
- `team` ↔ `training` phụ thuộc lẫn nhau (`training_capacity_tab` dùng training; `training_session_*` dùng team).
- `team/shift_schedule_tab` dùng `calendar`; `facility/facility_repository` dùng `acceptance` (trạng thái PC01).
- Mọi `screens/` đều dùng `core/di/locator.dart`, `core/widgets/`, `core/utils/`.

### Cách tìm nhanh
- Giao diện dùng chung → `core/widgets/`, `core/theme/`
- Dữ liệu mẫu → `core/mock/mock_database.dart` (`_seed`) và `features/<tên>/data/*_repository.dart`
- Thêm module vào tab Quản lý → `features/management/management_modules.dart`
- Chuyển từ thông báo sang màn hình → `features/notifications/notification_router.dart`
- Nối Supabase → viết lớp `Supabase...Repository` trong từng `data/`, đổi `core/di/locator.dart`

## 6. Việc còn lại (theo README và `TODO` trong code)

**Nối database**
- [ ] Thiết kế bảng Supabase và RLS (facilities, dossiers, members, shifts, equipment, inspection_records, training_plans, training_sessions, attendance, scenarios, drills, fix_tasks, notifications, profiles...)
- [ ] Viết các lớp `Supabase...Repository`, đổi `locator.dart`
- [ ] Lọc mọi truy vấn theo `AppSession.currentFacilityId`
- [ ] Đăng nhập thật (hiện đăng nhập bằng tài khoản mẫu)

**Nội dung chờ xác nhận**
- [ ] Tên chính thức các mẫu PC04, 05, 08, 09, 10, 11, 14, 22, 23 (đang để tên tạm)
- [ ] Tên 8 nhóm trách nhiệm đầu (N1–N8) theo Phụ lục III
- [ ] Nội dung chuẩn 16 bảng kiểm tra HT1–HT16 cho checklist thiết bị
- [ ] Tiêu chí chính thức phân cấp quản lý (Công an / UBND cấp xã)

**Tích hợp**
- [ ] Chữ ký số, API CSDL Quốc gia, tự điền CCCD/GIS
- [ ] Thư viện: `qr_flutter` (sinh QR), `mobile_scanner` (quét QR), `image_picker` (chụp ảnh, Geotag), `file_picker` (đính kèm), `url_launcher` (gọi điện)
- [ ] Nếu `Supabase.initialize(publishableKey: ...)` lỗi với bản thư viện, đổi thành `anonKey`

**Kiểm thử**
- [ ] Chạy thử từng màn hình trên máy ảo và ghi lại màn nào đã commit
- [ ] Kiểm thử Android rồi iOS

## 7. Vấn đề còn mở

- **Tên tab và thứ tự không khớp `APP_PCCC.md`:** code là *Trang chủ · Quản lý · Lịch · Thông báo · Cá nhân*, tài liệu là *Trang chủ · Chức năng · Thông báo · Lịch · Cá nhân*. Cần chọn một bản làm chuẩn, rồi sửa file còn lại.
- **Phạm vi lệch tài liệu thiết kế:** `acceptance/`, `reports/`, `core/legal/` nằm trong code nhưng chưa có trong `APP_PCCC.md` và `PROJECT_CONTEXT.md` (đang ghi 5 nhóm chức năng, code có 7 mục).
- **Bảo mật:** repo có thư mục `env/` (chứa `dev.example.json`, sau này có `dev.json` với khóa Supabase). Kiểm tra `.gitignore` đã loại `env/dev.json` chưa, vì repo có cộng tác viên.
- Chưa ghi lại cách chia việc giữa hai người trên GitHub.
- `README.md` trong repo có hướng dẫn chạy lần đầu theo kiểu "giải nén rồi `flutter create`"; cần xác nhận còn đúng với repo hiện tại.

## 8. Nhật ký tiến độ (thêm dòng mới ở cuối)

Mẫu: `- [dd/mm] Xong: <chức năng> — file chính: <đường dẫn> — đã commit: có/chưa. Ghi chú: <...>`

- [20/10] Chuyển sang Flutter + Supabase, bỏ code Kotlin.
- [07/11] Thay code Kotlin bằng dự án Flutter `pccc_app`, nhánh `flutter`; thêm cộng tác viên.
- [26/11] Đối chiếu repo: UI gần đủ mọi chức năng với dữ liệu mẫu, chưa nối Supabase; cập nhật bản đồ file và kiến trúc trong file này.
- [11/12] Xong: Tạo Supabase schema và chạy 4 migration không lỗi.
- [11/12] Xong: Tạo Storage bucket facility-documents ở chế độ Private.
- [11/12] Xong: Kiểm tra cấu trúc Storage policies, document_access() và has_facility_role().
- [11/12] Tiếp theo: Kiểm thử phân quyền truy cập tài liệu giữa các cơ sở.