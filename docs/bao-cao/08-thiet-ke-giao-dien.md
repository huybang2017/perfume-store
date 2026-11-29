# 8. Thiết kế giao diện

> **Chỗ chờ bổ sung:** ảnh chụp màn hình và mô tả chi tiết sẽ làm sau, khi giao diện đã hoàn tất. Đây là phần 5 điểm của đề bài.

## 8.1. Nguyên tắc tổ chức

- Khách hàng, nhân viên bán hàng (`staff`) và quản trị viên (`admin`) làm việc trên các giao diện phù hợp vai trò; giao diện quản trị hệ thống tách biệt với giao diện bán hàng.
- Khu quản trị: `/admin/dashboard`, `/admin/users`, `/admin/settings` (chỉ `admin`). Khu bán hàng: `/staff/...` (`staff` và `admin`). Cần đối chiếu với mã cuối.

## 8.2. Khung hình ảnh

Mỗi màn hình cần: ảnh chụp, mục đích, thành phần chính, thao tác, kết quả và thông báo lỗi.

| STT | Người dùng | Màn hình | Tiến trình | Ảnh và mô tả |
|---|---|---|---|---|
| 1 | Chung | Đăng nhập, đăng ký | 1.1 | [chờ bổ sung] |
| 2 | Khách | Trang chủ | 2.1 | [chờ bổ sung] |
| 3 | Khách | Danh sách hàng: tìm kiếm, lọc | 2.1 | [chờ bổ sung] |
| 4 | Khách | Chi tiết sản phẩm: dung tích, giá, số lượng; đánh giá | 2.1, 8.1 | [chờ bổ sung] |
| 5 | Khách | Giỏ hàng | 3.1 | [chờ bổ sung] |
| 6 | Khách | Đặt hàng, chọn thanh toán, kết quả thanh toán | 3.2, 3.3, 5.0 | [chờ bổ sung] |
| 7 | Khách | Đơn của tôi, chi tiết, hủy đơn | 4.1, 4.3 | [chờ bổ sung] |
| 8 | Khách | Hồ sơ, địa chỉ, đổi mật khẩu | 1.2 | [chờ bổ sung] |
| 9 | Bán hàng | Quản lý sản phẩm, biến thể | 2.2 | [chờ bổ sung] |
| 10 | Bán hàng | Quản lý khuyến mãi | 2.3 | [chờ bổ sung] |
| 11 | Bán hàng | Danh sách đơn, duyệt, hủy, trạng thái | 4.0 | [chờ bổ sung] |
| 12 | Bán hàng | Thanh toán | 5.3 | [chờ bổ sung] |
| 13 | Bán hàng | Danh sách hóa đơn theo thời gian | 6.3 | [chờ bổ sung] |
| 14 | Bán hàng | Hóa đơn in | 6.4 | [chờ bổ sung] |
| 15 | Bán hàng | Báo cáo theo khoảng ngày, tháng, năm | 7.0 | [chờ bổ sung] |
| 16 | Chung | Đánh giá, trò chuyện, thông báo | 8.0 | [chờ bổ sung] |
| 17 | Quản trị | Quản lý người dùng, phân quyền | 1.3 | [chờ bổ sung] |
| 18 | Quản trị | Cấu hình hệ thống | 1.4 | [chờ bổ sung] |
