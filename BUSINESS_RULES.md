# BUSINESS_RULES — PCCC_App

Phiên bản 0.1 — 10/12/2026. Đặc tả mục tiêu, chưa phải logic đã triển khai. Tham chiếu LEGAL_REQUIREMENTS.md và PROJECT_CONTEXT.md v3.

## 1. Nguyên tắc

Một dữ liệu nguồn cho mỗi nghiệp vụ; mọi dữ liệu thuộc cơ sở đang chọn. Repository hoặc thành phần nghiệp vụ dùng chung xử lý logic; UI chỉ trình bày. Giữ StatefulWidget + Future, AppSession và Locator. Quy tắc pháp lý chưa duyệt không được dùng để kết luận tuân thủ.

## 2. Quy tắc xử lý

| ID | Quy tắc | Đầu vào → đầu ra |
|---|---|---|
| BR01 | Phạm vi cơ sở | Tài khoản, membership, facility_id → dữ liệu được phép truy cập |
| BR02 | Xác định áp dụng | Thuộc tính cơ sở + quy tắc đã duyệt → applicable/not_applicable/unknown/not_triggered |
| BR03 | Sinh danh mục | Yêu cầu áp dụng + kỳ → hồ sơ/trách nhiệm duy nhất theo cơ sở, loại, kỳ |
| BR04 | Kiểm tra hồ sơ | Phiên bản hiện tại, trường bắt buộc, tệp, chữ ký nếu cần → danh sách thiếu |
| BR05 | Trạng thái hồ sơ | Đủ thành phần → đầy đủ; thiếu và quá hạn → quá hạn; còn lại → còn thiếu |
| BR06 | Trạng thái trách nhiệm | Tiêu chí thực tế đạt → đã thực hiện; chưa đạt và quá hạn → quá hạn; còn lại → chưa thực hiện |
| BR07 | Tiến độ | Số đầy đủ/đã thực hiện chia số áp dụng; mẫu số 0 → chưa có dữ liệu; unknown → cảnh báo |
| BR08 | Ưu tiên | Quá hạn trước, gần hạn tiếp theo, còn thiếu sau; ổn định theo ID khi bằng nhau |
| BR09 | Phiên bản | Cập nhật tạo bản mới, giữ bản gốc và lịch sử; bản đã ký không bị ghi đè |
| BR10 | Nhân sự | Danh sách, mô hình lực lượng, phân công và lịch sử; không mặc định quân số |
| BR11 | Phương tiện | Ghi kết quả kiểm tra/bảo dưỡng, tồn tại, người phụ trách, hạn tiếp theo nếu có căn cứ |
| BR12 | Hoạt động | Tuyên truyền/huấn luyện, lịch, tham gia, kết quả, minh chứng; kế hoạch không đồng nghĩa hoàn thành |
| BR13 | Phương án | Phương án, lần thực tập, kết quả là dữ liệu riêng; tải phương án không tính đã thực tập |
| BR14 | Lịch | Tổng hợp thời hạn và hoạt động theo ngày; không nhập lịch trùng |
| BR15 | Thông báo | Tạo theo nguồn, loại cảnh báo, kỳ và người nhận; đã đọc khác đã xử lý |
| BR16 | Xuất hồ sơ | Kiểm tra quyền, tạo PDF danh mục + ZIP tệp gốc, ghi thiếu/quá hạn, không tạo tài liệu giả |
| BR17 | Thay đổi cơ sở | Đánh giá lại điều kiện áp dụng, giữ lịch sử; tải lại dữ liệu khi chuyển cơ sở |
| BR18 | Thủ tục ngoài app | Trạng thái nộp/tiếp nhận và bằng chứng riêng; upload không đồng nghĩa nộp |

## 3. Thuật toán cốt lõi

```text
for rule in approved_rules:
    applicability = evaluate(rule, facility)
    if applicability == unknown: request_missing_attributes()
    if applicability == applicable: upsert_instance(facility, rule_version, period)
```

Không xóa bản ghi lịch sử khi quy tắc hoặc phạm vi áp dụng thay đổi. Kỳ mới có bản ghi riêng. Trạng thái chỉ tính cho nghĩa vụ đang áp dụng và đã phát sinh.

```text
if criteria_met_for_current_period: status = completed
else if due_date exists and local_today > due_date: status = overdue
else: status = pending
```

Quy ước ngày hạn là hết ngày theo múi giờ cơ sở nếu văn bản không yêu cầu thời điểm khác; phải xác minh trước khi áp dụng pháp lý. Hoàn thành muộn lưu thời điểm và lịch sử quá hạn. Hạn nội bộ không được gắn nhãn hạn pháp lý.

Tiến độ = completed / applicable * 100. Không đếm trùng quá hạn và còn thiếu. Nếu còn unknown, chỉ trình bày tiến độ trên phần đã xác định, không tuyên bố hoàn tất toàn bộ.

## 4. Liên kết nghiệp vụ

- Kết quả huấn luyện → lịch sử nhân sự → minh chứng hồ sơ → đánh giá LR01 nếu đủ tiêu chí.
- Kết quả bảo dưỡng → tình trạng phương tiện → hồ sơ liên quan → đánh giá LR07.
- Nội quy đầy đủ nhưng chưa phổ biến → hồ sơ đầy đủ, LR03 chưa thực hiện.
- Lịch tháng lấy cả hoạt động quá khứ và tương lai; chấm đỏ thời hạn, xanh dương hoạt động; chọn ngày xem sự kiện, mở đúng nguồn.
- Thông báo được đánh dấu xử lý theo kết quả nguồn, không theo thao tác đọc.

## 5. Kiểm thử chấp nhận

| Case | Đầu vào | Mong đợi |
|---|---|---|
| B01 | Thiếu thuộc tính phân loại | unknown, không kết luận không áp dụng |
| B02 | Hồ sơ thiếu tệp bắt buộc | Còn thiếu, chỉ rõ tệp |
| B03 | Thiếu hồ sơ và qua hạn | Quá hạn, chỉ đếm một lần |
| B04 | Hoàn thành sau hạn | Đã thực hiện, giữ lịch sử muộn |
| B05 | Kỳ mới | Không dùng kết quả kỳ cũ tự động |
| B06 | Nội quy đủ nhưng chưa phổ biến | Hồ sơ đủ, trách nhiệm chưa thực hiện |
| B07 | Tuyên truyền và huấn luyện cùng ngày | Cả hai xuất hiện, đúng loại |
| B08 | Đọc cảnh báo | Không tự hoàn thành công việc |
| B09 | Tài khoản cơ sở A truy cập B | Backend từ chối |
| B10 | Cập nhật bản đã ký | Bản gốc còn nguyên |
| B11 | Xuất hồ sơ thiếu | Danh mục ghi thiếu, không có tệp giả |
| B12 | Mẫu số bằng 0 hoặc unknown | Không kết luận 100% |

Các test trên là tiêu chí dự kiến, chưa có kết quả chạy.
