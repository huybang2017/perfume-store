# Checklist đối chiếu với mã nguồn cuối

Báo cáo dựa trên commit `1dc3e07`, cộng với phần **đang làm dở, chưa commit** của hai nhánh `claude/don-hang-hoa-don-8b4fbc` (đơn hàng, kho, hóa đơn, báo cáo) và `claude/user-phan-quyen-79e031` (người dùng, phân quyền), đọc ngày 29/11/2026. Mọi điểm lấy từ phần làm dở đều có thể đổi. Làm hết danh sách này sau khi gộp mã. Tệp này không in.

## A. Hóa đơn

| ✓ | Việc kiểm tra | Báo cáo đang ghi | Nơi sửa |
|---|---|---|---|
| ☐ | **Cột, kiểu, khóa, mặc định** của `invoices` và cấu trúc JSON `items` | Theo `schema/invoices.ts` đang làm dở | 7.5, ERD, `docs/DIAGRAMS.md` |
| ☐ | Trạng thái, quy tắc đánh số, quan hệ với đơn | `issued`/`void`; `HD` + số của mã đơn; mỗi đơn tối đa một | 6.0, 7 |
| ☐ | Trang hóa đơn và chức năng **in** đã có chưa (lúc viết mới có API, trang `/staff/invoices` là trang giữ chỗ) | Có xem và in | 6.4, 8 |
| ☐ | Bản in có lấy thông tin cửa hàng từ `settings` không | Không vẽ dòng D12 → 6.4 | DFD 6.0 |
| ☐ | Lọc, tìm hóa đơn | Theo ngày lập; số HĐ, mã đơn, tên, điện thoại | 6.6 |

## B. Phân quyền

| ✓ | Việc kiểm tra | Báo cáo đang ghi | Nơi sửa |
|---|---|---|---|
| ☐ | `admin` vào được khu bán hàng | Được | 1.2, 4 |
| ☐ | Xóa sản phẩm | `staff` và `admin` | 2.2 |
| ☐ | Thương hiệu, danh mục | Thêm/xóa thương hiệu, xóa danh mục: chỉ `admin`; còn lại cả `staff` | 2.2 |
| ☐ | Khuyến mãi. Đề A4 không yêu cầu; nhóm xác nhận đây là chủ ý | Thêm, sửa, xóa: chỉ `admin`; `staff` xem | 2.3 |
| ☐ | `staff` xem người dùng | Chỉ khách hàng | 1.3 |
| ☐ | Quản lý người dùng | Xóa hẳn nếu không có đơn, đánh giá, tin nhắn; nếu có thì khóa; không tự khóa, xóa, đổi vai trò; còn ít nhất một `admin` | 1.3 |
| ☐ | Quyền của `notifications`, `settings`, `uploads`, `dashboard`, `invoices`; còn `auth/make-admin` không | Theo mục 1.2 | 1.2, 11 |
| ☐ | Đường dẫn `/admin`, `/staff` | Theo mục 8.1 | 8, 9.4 |

## C. Đơn hàng, kho, thanh toán

| ✓ | Việc kiểm tra | Báo cáo đang ghi |
|---|---|---|
| ☐ | Đặt hàng chỉ kiểm tra kho | Đúng |
| ☐ | **Thanh toán thành công / xác nhận chuyển khoản tự duyệt đơn.** Yêu cầu gốc là "nhân viên duyệt đơn"; nhóm cần chấp nhận hành vi này hoặc đổi lại | Tự duyệt (DFD 5 → 4.2, `issued_by` để trống) |
| ☐ | API `payments/demo-confirm` (không yêu cầu vai trò ở mã cũ, chỉ chặn ở production) khi có tự duyệt cho phép khách tự "trả tiền" đơn của mình và làm trừ kho | Không đưa vào báo cáo |
| ☐ | Chuyển trạng thái | Như sơ đồ 1.7; `delivered`, `cancelled` là cuối; `delivered` đặt `paid` |
| ☐ | Khách được hủy | `pending`, `confirmed` |
| ☐ | Hủy đơn đã thanh toán có tự hoàn tiền không | Không; nhân viên thao tác ở 5.3 |
| ☐ | Lượt dùng khuyến mãi ghi lúc nào, hủy đơn có hoàn lượt không | Ghi khi đặt, không hoàn |
| ☐ | Giao dịch CSDL | Có cho duyệt, hủy, chuyển trạng thái; chưa có cho đặt hàng |

## D. Báo cáo, tìm kiếm, lọc

| ✓ | Việc kiểm tra | Báo cáo đang ghi |
|---|---|---|
| ☐ | Công thức doanh thu, kỳ theo ngày đặt, giới hạn 5 năm, mốc 92 ngày | Mục 6.7 |
| ☐ | Giao diện có chọn nhanh **theo tháng, theo năm** không (API lúc viết chỉ nhận khoảng ngày) | Chọn trọn tháng, năm bằng khoảng ngày |
| ☐ | Thống kê tồn kho nằm ở trang nào | Chức năng 7.3 dùng số liệu kho |
| ☐ | Khách lọc được theo giá và tên (đề A3); tìm kiếm có còn phân biệt hoa thường không | Còn (mục 11.2) |

## E. Cài đặt và tài liệu

| ✓ | Việc kiểm tra |
|---|---|
| ☐ | Chạy lại toàn bộ mục 9.4 trên bản clone mới; kiểm tra `db:push` có tự đọc `backend/.env` |
| ☐ | `.env.example`, `docker-compose.yml`, seed (tài khoản nhân viên, khách; bỏ dữ liệu quần áo) đã sửa chưa; cập nhật mục 9 |
| ☐ | Có script nâng cấp dữ liệu đơn cũ cho `stock_deducted` không; nhánh đơn hàng đang thêm `backend/pnpm-workspace.yaml`, xem có ảnh hưởng cách cài |
| ☐ | Vị trí `main.js` sau build; phương án B (Docker production) nếu muốn nêu là chạy được. Cần chú ý `outputFileTracingRoot` trong `next.config.ts` có thể làm đổi vị trí `server.js` trong ảnh Docker |
| ☐ | Sửa `README.md` ("Clothing Store", `frontend/.env.local.example`, lệnh `postgres redis`), `DEPLOYMENT.md`, `docs/PAYMENT_STAGING.md` (còn ghi trừ kho khi tạo đơn) |
| ☐ | Đối chiếu lại toàn bộ lược đồ trong `backend/src/database/schema/` với mục 7 (lúc viết: 25 bảng, gồm `invoices`) |
| ☐ | Rà lại từng nhược điểm ở mục 11.2 |
| ☐ | Mở mọi khối Mermaid trên mermaid.live để kiểm tra hiển thị và bố cục |
| ☐ | Xóa các khung "Cần đối chiếu", "Cần kiểm tra" trước khi in. Riêng lưu ý **khảo sát giả định** chỉ được bỏ khi đã thay bằng khảo sát thật |
