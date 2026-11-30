# Checklist đối chiếu với mã nguồn cuối

Đối chiếu ngày 30/11/2026 trên nhánh `claude/giao-dien-bao-cao-0d12e0`. Tệp này không in. Cột "Cách kiểm": **Chạy** = thử trên ứng dụng đang chạy; **Mã** = đọc mã nguồn; **Test** = kiểm thử tự động.

Ký hiệu: ☑ đã khớp (hoặc đã sửa cho khớp); ☐ còn việc.

## A. Hóa đơn

| ✓ | Việc kiểm tra | Kết quả | Cách kiểm |
|---|---|---|---|
| ☑ | Cột, kiểu, khóa của `invoices`, JSON `items` | Khớp mục 7; lược đồ đã được so với script SQL ở đợt trước (tên cột, bắt buộc, khóa ngoại; không kiểm tự động kiểu, giá trị mặc định). Đợt này không đổi lược đồ | Mã |
| ☑ | Trạng thái, đánh số, quan hệ với đơn | `issued`/`void`, `HD` + số của mã đơn, mỗi đơn tối đa một | Chạy, Test |
| ☑ | Trang hóa đơn và chức năng in | Có. PDF kiểu in vừa một trang A4; chưa thử máy in giấy | Chạy |
| ☑ | Bản in có lấy `settings` không | Không (đặt trong mã giao diện) nên DFD không vẽ D12 → 6.4 là đúng; ghi ở 8.19, 11.2 | Mã |
| ☑ | Lọc, tìm hóa đơn | Theo ngày lập; số HĐ, mã đơn, tên, điện thoại | Chạy (ngày), Mã (từ khóa) |

## B. Phân quyền

| ✓ | Việc kiểm tra | Kết quả | Cách kiểm |
|---|---|---|---|
| ☑ | `admin` vào khu bán hàng; `staff`, khách không vào được khu quản trị | Đúng | Chạy, Test |
| ☑ | Xóa sản phẩm `staff` và `admin` | Đúng | Chạy, Mã |
| ☑ | Thương hiệu, danh mục | Thêm/xóa thương hiệu, xóa danh mục chỉ `admin`; còn lại cả `staff` | Mã |
| ☑ | Khuyến mãi thêm, sửa, xóa chỉ `admin` | Đúng. **Nhóm xác nhận đây là chủ ý** | Mã |
| ☑ | `staff` chỉ xem khách hàng; quy tắc xóa, khóa người dùng | Đúng | Chạy, Test |
| ☑ | `notifications` (tạo: bán hàng), `settings` (`admin`), `uploads`, `dashboard`, `invoices` (bán hàng) | Đúng. `auth/make-admin` **vẫn còn**, cần `ADMIN_SETUP_SECRET`; ghi ở 11.2 | Mã |
| ☑ | Đường dẫn `/admin`, `/staff` | Đúng | Chạy |

## C. Đơn hàng, kho, thanh toán

| ✓ | Việc kiểm tra | Kết quả | Cách kiểm |
|---|---|---|---|
| ☑ | Đặt hàng chỉ kiểm tra kho | Đúng | Chạy, Test |
| ☐ | **Thanh toán thành công / xác nhận chuyển khoản tự duyệt đơn** | Giữ nguyên hành vi, đã mô tả đúng ở 1.6, 6, 8.12, 8.22, 10, 11.2, `PAYMENT_STAGING.md`. **Nhóm phải hỏi giảng viên**: đề yêu cầu nhân viên bán hàng duyệt đơn | Chạy |
| ☑ | `payments/demo-confirm` | Chỉ chủ đơn, chỉ VNPay/MoMo chưa cấu hình, tắt ở production. Ở chế độ demo khách vẫn tự "trả tiền" được: ghi ở 10.2, 11.2 | Mã, Chạy |
| ☑ | Chuyển trạng thái; `delivered`, `cancelled` là cuối; `delivered` đặt `paid` | Đúng (`order-status.ts`) | Mã, Test |
| ☑ | Khách hủy được `pending`, `confirmed` | Đúng | Mã, Chạy (`pending`) |
| ☑ | Hủy đơn đã thanh toán không tự hoàn tiền | Đúng | Mã |
| ☑ | Lượt khuyến mãi ghi khi đặt, không hoàn khi hủy | Đúng | Mã |
| ☑ | Giao dịch CSDL | Có cho duyệt, hủy, chuyển trạng thái; chưa có cho đặt hàng | Mã |

## D. Báo cáo, tìm kiếm, lọc

| ✓ | Việc kiểm tra | Kết quả | Cách kiểm |
|---|---|---|---|
| ☑ | Công thức doanh thu, kỳ theo ngày đặt, giới hạn 5 năm, mốc 92 ngày | Khớp 6.7; số liệu khớp CSDL | Chạy, Test |
| ☑ | Chọn nhanh theo tháng, theo năm | Có ở giao diện | Chạy |
| ☑ | Thống kê tồn kho | Trang **Kho hàng** | Chạy |
| ☑ | Lọc theo giá và tên; phân biệt hoa thường | Đã sửa cả hai; còn phân biệt dấu | Chạy |

## E. Cài đặt và tài liệu

| ✓ | Việc kiểm tra | Kết quả |
|---|---|---|
| ☑ | Mục 9.4 trên bản clone mới | Chạy được ở đợt trước (cách A và B). Đợt này chỉ chạy lại cách A (nạp script), build và chạy ứng dụng |
| ☑ | `.env.example`, `docker-compose.yml`, seed, `readme.txt` | Khớp. **Nhóm phải điền** `readme.txt` |
| ☐ | Phương án B (Docker production) | **Chưa** kiểm chứng |
| ☑ | `docs/PAYMENT_STAGING.md` | Đã viết lại theo hành vi hiện tại |
| ☑ | Trang Sản phẩm: bốn ô thống kê | Đã sửa lỗi 500 |
| ☑ | Nhược điểm ở 11.2 | Đã rà, bỏ mục đã sửa, thêm hạn chế mới thấy |
| ☑ | Khối Mermaid hiển thị được | Cả các khối đều dựng được bằng thư viện Mermaid trên máy (không dùng mermaid.live) |
| ☑ | Sơ đồ chức năng | Tách thành hai hình, giữ nguyên mã và tên |
| ☑ | Bảng dòng dữ liệu mức đỉnh khớp sơ đồ tổng thể | Được kiểm khi dựng báo cáo Word (đánh số mũi tên theo STT) |
| ☑ | Ghi chú nội bộ cho các phiên làm việc | Đã bỏ khỏi chương 8–12; lưu ý **khảo sát giả định** được giữ |
