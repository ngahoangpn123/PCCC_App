# DATABASE_DESIGN — PCCC_App

Phiên bản 0.1 — 10/12/2026. Thiết kế đề xuất PostgreSQL/Supabase; chưa triển khai SQL hoặc kết nối Flutter. Tên bảng cần đối chiếu model Dart trước migration.

## 1. Quy ước

UUID cho khóa chính; timestamptz cho thời điểm, date cho ngày hạn; facility_id NOT NULL cho dữ liệu nghiệp vụ; created_at, updated_at, created_by khi phù hợp. FK liên cơ sở phải kiểm tra cùng facility_id bằng khóa ghép (facility_id,id). Không xóa cứng hồ sơ đã ký; dùng trạng thái lưu trữ và phiên bản. Không lưu mật khẩu trong public schema.

## 2. Từ điển bảng

| Bảng | Trường chính ngoài id | Quan hệ/ràng buộc |
|---|---|---|
| profiles | user_id, full_name, phone | user_id unique → auth.users |
| facilities | code, name, address, type, attributes jsonb, timezone | attributes chưa biết lưu null; chuẩn hóa sau xác minh |
| facility_users | facility_id, user_id, role, active | unique(facility_id,user_id); quản lý quyền qua RPC được kiểm soát |
| legal_requirements | code, version, title, citation, effective_from/to, applicability_rule, verification_status | unique(code,version); chỉ bản duyệt dùng thật |
| dossier_templates | code, version, title, legal_requirement_id, instructions | unique(code,version) |
| template_parts | template_id, part_key, kind, required, validation_rule | unique(template_id,part_key) |
| dossiers | facility_id, template_id, period_key, applicability, due_date, due_kind, assignee_id | unique(facility_id,template_id,period_key) |
| dossier_versions | facility_id, dossier_id, version_no, fields jsonb, stage, signed_at | unique(dossier_id,version_no); giữ bản gốc |
| dossier_files | facility_id, version_id, part_id, object_path, original_name, mime_type, size_bytes, checksum | object_path unique; cùng cơ sở |
| responsibility_instances | facility_id, requirement_id, period_key, applicability, due_date, due_kind, completed_at | unique(facility_id,requirement_id,period_key) |
| responsibility_evidence | facility_id, instance_id, dossier_version_id hoặc session_id hoặc inspection_id | đúng một nguồn; FK cùng cơ sở |
| members | facility_id, full_name, member_code, role, status, contact | unique(facility_id,member_code) |
| assignments | facility_id, member_id, duty, start_date, end_date | lịch sử phân công |
| equipment | facility_id, code, name, quantity, location, status, responsible_member_id, next_check_date | quantity > 0; unique(facility_id,code) |
| inspection_records | facility_id, equipment_id, performed_at, kind, result, next_due_date | FK cùng cơ sở |
| training_plans | facility_id, title, period_key, kind | một kế hoạch nhiều buổi |
| training_sessions | facility_id, plan_id nullable, kind, title, starts_at, ends_at, location, status, result | kind dissemination/training; ends_at >= starts_at |
| attendance | facility_id, session_id, member_id, attendance_status, result | unique(session_id,member_id) |
| activity_files | facility_id, session_id, object_path, original_name | tệp minh chứng riêng tư |
| scenarios | facility_id, title, dossier_id | liên kết hồ sơ phương án |
| drills | facility_id, scenario_id, starts_at, status, result | nhiều lần thực tập |
| fix_tasks | facility_id, description, due_date, completed_at, drill_id hoặc inspection_id hoặc dossier_id | nguồn rõ ràng, cùng cơ sở |
| notifications | facility_id, user_id, source_type, source_id, event_key, read_at, resolved_at | unique(user_id,facility_id,event_key); kiểm tra nguồn trong service |
| audit_logs | facility_id, actor_id, action, entity_type, entity_id, occurred_at | append-only qua trigger/service |

Các trường trạng thái tính toán có thể dùng view hoặc repository; không cho client tự ghi completed để bỏ qua tiêu chí. Bằng chứng hoàn thành phải được đánh giá từ nguồn thực tế.

## 3. Quan hệ chính

```mermaid
erDiagram
  PROFILES ||--o{ FACILITY_USERS : membership
  FACILITIES ||--o{ FACILITY_USERS : grants
  FACILITIES ||--o{ DOSSIERS : owns
  DOSSIER_TEMPLATES ||--o{ DOSSIERS : defines
  DOSSIER_TEMPLATES ||--o{ TEMPLATE_PARTS : requires
  DOSSIERS ||--o{ DOSSIER_VERSIONS : versions
  DOSSIER_VERSIONS ||--o{ DOSSIER_FILES : contains
  FACILITIES ||--o{ MEMBERS : employs
  MEMBERS ||--o{ ASSIGNMENTS : duties
  FACILITIES ||--o{ EQUIPMENT : owns
  EQUIPMENT ||--o{ INSPECTION_RECORDS : checked
  FACILITIES ||--o{ TRAINING_SESSIONS : organizes
  TRAINING_PLANS ||--o{ TRAINING_SESSIONS : schedules
  TRAINING_SESSIONS ||--o{ ATTENDANCE : records
  MEMBERS ||--o{ ATTENDANCE : participates
  LEGAL_REQUIREMENTS ||--o{ RESPONSIBILITY_INSTANCES : defines
  FACILITIES ||--o{ RESPONSIBILITY_INSTANCES : tracks
  RESPONSIBILITY_INSTANCES ||--o{ RESPONSIBILITY_EVIDENCE : supported
  SCENARIOS ||--o{ DRILLS : practiced
```

## 4. RLS và quyền

| Vai trò đề xuất | Đọc | Ghi |
|---|---|---|
| owner | Cơ sở được cấp quyền | Quản lý nghiệp vụ và thành viên qua RPC |
| pccc_officer | Cơ sở được cấp quyền | Hồ sơ, hoạt động, trách nhiệm theo quyền |
| team_lead | Dữ liệu được cấp quyền | Nhân sự/phân công, kết quả liên quan |
| equipment_manager | Dữ liệu được cấp quyền | Phương tiện và kiểm tra |
| assignee | Dữ liệu được giao | Chỉ nhiệm vụ được cấp quyền |

Bật RLS cho mọi bảng public. SELECT kiểm tra membership đang active và phạm vi quyền; INSERT/UPDATE có WITH CHECK; DELETE hạn chế. Không cho người dùng tự nâng quyền hoặc chuyển facility_id. Hàm kiểm tra membership tránh đệ quy RLS, SECURITY DEFINER chỉ khi cần, search_path cố định và quyền EXECUTE giới hạn. Khởi tạo cơ sở và owner trong giao dịch/RPC. Catalog pháp lý chỉ quản trị backend được sửa. Không đưa service_role key vào Flutter. View phải tuân RLS (security_invoker hoặc truy vấn được kiểm soát).

## 5. Storage

Bucket private `facility-documents`. Đường dẫn `facility_uuid/dossier_uuid/version_uuid/file_uuid.ext`; minh chứng hoạt động dùng namespace riêng dưới facility_uuid. Policy kiểm tra membership, quyền nghiệp vụ và metadata tương ứng; không chỉ tin đường dẫn client gửi. Signed URL ngắn hạn. Giữ bản gốc, checksum, MIME, kích thước; giới hạn upload theo cấu hình. Xử lý upload lỗi và tệp mồ côi bằng quy trình bù trừ; không giả định Storage và SQL cùng transaction.

## 6. Truy vấn và tích hợp

Index facility_id trên bảng nghiệp vụ; composite index (facility_id,due_date), (facility_id,starts_at), (facility_id,user_id,read_at) phù hợp truy vấn. Lịch tổng hợp từ hạn hồ sơ, kiểm tra, khắc phục và hoạt động; không tạo bảng lịch trùng. Dashboard dùng dữ liệu đã đánh giá áp dụng. Export lấy snapshot danh mục và tệp trong phạm vi quyền.

Thứ tự triển khai: Auth/profiles → facilities/membership/RLS → catalog → hồ sơ/Storage → nhân sự → phương tiện → hoạt động → trách nhiệm/lịch/thông báo → xuất hồ sơ. Giữ Mock repository để kiểm thử; Locator chuyển nguồn theo cấu hình. Mọi truy vấn dùng AppSession.currentFacilityId và RLS phía server.

## 7. Migration và kiểm thử

Tách migration schema, constraints/indexes, functions/RLS, Storage policies, seed thử nghiệm. Seed không chứa dữ liệu cá nhân thật hoặc quy tắc pháp lý chưa duyệt ở trạng thái active. Kiểm thử hai tài khoản hai cơ sở, quyền đọc/ghi, FK chéo cơ sở, nâng quyền, signed URL, phiên bản hồ sơ và truy vấn lịch. Chưa chạy migration hoặc test Supabase; tài liệu này không phải bộ SQL thực thi.
