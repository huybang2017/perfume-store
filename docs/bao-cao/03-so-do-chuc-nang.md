# 3. Sơ đồ chức năng

Sơ đồ phân rã chức năng dùng cùng cách đánh số với các sơ đồ luồng dữ liệu: nhóm x.0 và chức năng con x.y trùng với tiến trình x.0, x.y ở [mức đỉnh](05-dfd-muc-dinh.md) và [dưới đỉnh](06-dfd-duoi-dinh.md). Đây là cách phân rã theo xử lý, không phải cấu trúc menu giao diện.

## 3.1. Sơ đồ phân rã chức năng

Sơ đồ được chia thành hai hình cho dễ đọc; cả hai cùng xuất phát từ chức năng gốc 0.

### Nhóm chức năng 1.0 – 4.0

```mermaid
flowchart LR
  R["0. Hệ thống bán nước hoa trực tuyến"]
  R --> F1["1.0 Quản trị tài khoản và hệ thống"]
  F1 --> F1_1["1.1 Đăng ký, xác thực"]
  F1 --> F1_2["1.2 Quản lý hồ sơ và địa chỉ"]
  F1 --> F1_3["1.3 Quản lý người dùng, vai trò, phân quyền"]
  F1 --> F1_4["1.4 Quản lý cấu hình hệ thống"]
  R --> F2["2.0 Quản lý hàng hóa và khuyến mãi"]
  F2 --> F2_1["2.1 Tra cứu, tìm kiếm, lọc hàng hóa"]
  F2 --> F2_2["2.2 Thêm, sửa, xóa hàng hóa"]
  F2 --> F2_3["2.3 Quản lý khuyến mãi"]
  F2 --> F2_4["2.4 Quản lý nhà cung cấp"]
  F2 --> F2_5["2.5 Nhập kho, kiểm kê"]
```

```mermaid
flowchart LR
  R["0. Hệ thống bán nước hoa trực tuyến"]
  R --> F3["3.0 Đặt hàng"]
  F3 --> F3_1["3.1 Quản lý giỏ hàng"]
  F3 --> F3_2["3.2 Kiểm tra thông tin đặt hàng"]
  F3 --> F3_3["3.3 Tạo đơn hàng"]
  R --> F4["4.0 Xử lý đơn hàng"]
  F4 --> F4_1["4.1 Tra cứu đơn hàng"]
  F4 --> F4_2["4.2 Duyệt đơn hàng"]
  F4 --> F4_3["4.3 Hủy đơn hàng"]
  F4 --> F4_4["4.4 Cập nhật trạng thái giao hàng"]
```

### Nhóm chức năng 5.0 – 8.0

```mermaid
flowchart LR
  R["0. Hệ thống bán nước hoa trực tuyến"]
  R --> F5["5.0 Thanh toán"]
  F5 --> F5_1["5.1 Khởi tạo thanh toán"]
  F5 --> F5_2["5.2 Tiếp nhận kết quả từ cổng thanh toán"]
  F5 --> F5_3["5.3 Xác nhận chuyển khoản, hoàn tiền, tra cứu"]
  R --> F6["6.0 Quản lý hóa đơn"]
  F6 --> F6_1["6.1 Lập hóa đơn"]
  F6 --> F6_2["6.2 Hủy hóa đơn"]
  F6 --> F6_3["6.3 Xem hóa đơn theo thời gian"]
  F6 --> F6_4["6.4 In hóa đơn"]
  R --> F7["7.0 Thống kê, báo cáo bán hàng"]
  F7 --> F7_1["7.1 Báo cáo doanh thu"]
  F7 --> F7_2["7.2 Thống kê hàng bán chạy"]
  F7 --> F7_3["7.3 Thống kê tồn kho"]
  R --> F8["8.0 Chăm sóc khách hàng"]
  F8 --> F8_1["8.1 Quản lý đánh giá"]
  F8 --> F8_2["8.2 Hỗ trợ trực tuyến"]
  F8 --> F8_3["8.3 Quản lý thông báo"]
```

## 3.2. Bảng chức năng và người sử dụng

| Mã | Chức năng | Chức năng con | Người sử dụng |
|---|---|---|---|
| 1.1 | Quản trị tài khoản và hệ thống | Đăng ký, xác thực | Khách hàng, Nhân viên bán hàng, Quản trị viên |
| 1.2 | Quản trị tài khoản và hệ thống | Quản lý hồ sơ và địa chỉ | Khách hàng |
| 1.3 | Quản trị tài khoản và hệ thống | Quản lý người dùng, phân quyền | Nhân viên bán hàng, Quản trị viên |
| 1.4 | Quản trị tài khoản và hệ thống | Quản lý cấu hình hệ thống | Quản trị viên |
| 2.1 | Quản lý hàng hóa và khuyến mãi | Tra cứu, tìm kiếm, lọc hàng hóa | Khách hàng |
| 2.2 | Quản lý hàng hóa và khuyến mãi | Thêm, sửa, xóa hàng hóa | Nhân viên bán hàng, Quản trị viên |
| 2.3 | Quản lý hàng hóa và khuyến mãi | Quản lý khuyến mãi | Nhân viên bán hàng, Quản trị viên |
| 2.4 | Quản lý hàng hóa và khuyến mãi | Quản lý nhà cung cấp | Nhân viên bán hàng, Quản trị viên |
| 2.5 | Quản lý hàng hóa và khuyến mãi | Nhập kho, kiểm kê | Nhân viên bán hàng, Quản trị viên |
| 3.1 | Đặt hàng | Quản lý giỏ hàng | Khách hàng |
| 3.2 | Đặt hàng | Kiểm tra thông tin đặt hàng | Khách hàng |
| 3.3 | Đặt hàng | Tạo đơn hàng | Khách hàng |
| 4.1 | Xử lý đơn hàng | Tra cứu đơn hàng | Khách hàng, Nhân viên bán hàng |
| 4.2 | Xử lý đơn hàng | Duyệt đơn hàng | Nhân viên bán hàng |
| 4.3 | Xử lý đơn hàng | Hủy đơn hàng | Khách hàng, Nhân viên bán hàng |
| 4.4 | Xử lý đơn hàng | Cập nhật trạng thái giao hàng | Nhân viên bán hàng |
| 5.1 | Thanh toán | Khởi tạo thanh toán | Khách hàng, Cổng thanh toán (VNPay, MoMo) |
| 5.2 | Thanh toán | Tiếp nhận kết quả từ cổng thanh toán | Khách hàng, Cổng thanh toán (VNPay, MoMo) |
| 5.3 | Thanh toán | Xác nhận chuyển khoản, hoàn tiền, tra cứu | Nhân viên bán hàng |
| 6.1 | Quản lý hóa đơn | Lập hóa đơn | Hệ thống tự thực hiện |
| 6.2 | Quản lý hóa đơn | Hủy hóa đơn | Hệ thống tự thực hiện |
| 6.3 | Quản lý hóa đơn | Xem hóa đơn theo thời gian | Nhân viên bán hàng |
| 6.4 | Quản lý hóa đơn | In hóa đơn | Nhân viên bán hàng |
| 7.1 | Thống kê, báo cáo bán hàng | Báo cáo doanh thu | Nhân viên bán hàng |
| 7.2 | Thống kê, báo cáo bán hàng | Thống kê hàng bán chạy | Nhân viên bán hàng |
| 7.3 | Thống kê, báo cáo bán hàng | Thống kê tồn kho | Nhân viên bán hàng |
| 8.1 | Chăm sóc khách hàng | Quản lý đánh giá | Khách hàng, Nhân viên bán hàng |
| 8.2 | Chăm sóc khách hàng | Hỗ trợ trực tuyến | Khách hàng, Nhân viên bán hàng |
| 8.3 | Chăm sóc khách hàng | Quản lý thông báo | Khách hàng, Nhân viên bán hàng |

Chức năng 6.1 và 6.2 không có người thao tác trực tiếp: chúng được kích hoạt bởi 4.2 (duyệt đơn) và 4.3 (hủy đơn). 4.2 cũng được kích hoạt tự động khi đơn chờ duyệt được ghi nhận đã thanh toán. Quyền chi tiết của từng vai trò xem trong [mục 1.2](01-gioi-thieu.md#12-người-sử-dụng).
