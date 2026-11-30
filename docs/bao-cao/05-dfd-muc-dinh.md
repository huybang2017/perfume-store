# 5. Sơ đồ luồng dữ liệu mức đỉnh

Tiến trình 0 được phân rã thành tám tiến trình. Ký hiệu xem [mục 4](04-so-do-ngu-canh.md#quy-ước-ký-hiệu).

## Kho dữ liệu

| Mã | Kho dữ liệu | Bảng trong CSDL |
|---|---|---|
| D1 | Người dùng | `users, user_addresses, staff_roles` |
| D2 | Phiên đăng nhập | `refresh_tokens` |
| D3 | Hàng hóa | `products, product_variants, product_options, product_option_values, variant_option_values, product_images, categories, brands` |
| D4 | Khuyến mãi | `vouchers` |
| D5 | Giỏ hàng | `carts, cart_items` |
| D6 | Đơn hàng | `orders, order_items, order_status_history` |
| D7 | Thanh toán | `payments, payment_history` |
| D8 | Hóa đơn | `invoices` |
| D9 | Đánh giá | `reviews` |
| D10 | Hội thoại | `conversations, chat_messages` |
| D11 | Thông báo | `notifications` |
| D12 | Cấu hình | `settings` |
| D13 | Nhà cung cấp | `suppliers` |
| D14 | Kho hàng | `inventories, inventory_receipts` |

## Sơ đồ tổng thể

Sơ đồ tổng thể nhiều dòng dữ liệu nên khi in cần đặt trên trang ngang (A3 nếu được). Để dễ đọc, bên dưới tách riêng sơ đồ của từng tiến trình; hợp các hình đó lại đúng bằng sơ đồ tổng thể.

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P1("1.0<br/>Quản trị tài khoản<br/>và hệ thống"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  D1[["D1 | Người dùng"]]:::store
  D2[["D2 | Phiên đăng nhập"]]:::store
  D12[["D12 | Cấu hình"]]:::store
  D6[["D6 | Đơn hàng"]]:::store
  D9[["D9 | Đánh giá"]]:::store
  D10[["D10 | Hội thoại"]]:::store
  D5[["D5 | Giỏ hàng"]]:::store
  D11[["D11 | Thông báo"]]:::store
  P2("2.0<br/>Quản lý hàng hóa<br/>và khuyến mãi"):::proc
  D3[["D3 | Hàng hóa"]]:::store
  D4[["D4 | Khuyến mãi"]]:::store
  P3("3.0<br/>Đặt hàng"):::proc
  P5("5.0<br/>Thanh toán"):::proc
  P4("4.0<br/>Xử lý đơn hàng"):::proc
  P6("6.0<br/>Quản lý hóa đơn"):::proc
  D7[["D7 | Thanh toán"]]:::store
  CTT["E4<br/>Cổng thanh toán<br/>(VNPay, MoMo)"]:::ent
  D8[["D8 | Hóa đơn"]]:::store
  P7("7.0<br/>Thống kê,<br/>báo cáo bán hàng"):::proc
  P8("8.0<br/>Chăm sóc<br/>khách hàng"):::proc
  D13[["D13 | Nhà cung cấp"]]:::store
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Thông tin đăng ký, đăng nhập<br/>Thông tin hồ sơ, địa chỉ, mật khẩu"| P1
  P1 -->|"Kết quả xác thực khách hàng<br/>Hồ sơ, địa chỉ đã lưu"| KH
  NV -->|"Thông tin đăng nhập nhân viên<br/>Yêu cầu xem khách hàng"| P1
  P1 -->|"Kết quả đăng nhập nhân viên<br/>Danh sách khách hàng"| NV
  QT -->|"Thông tin đăng nhập quản trị<br/>Yêu cầu quản lý người dùng, phân quyền<br/>Thông tin cấu hình"| P1
  P1 -->|"Kết quả đăng nhập quản trị<br/>Danh sách người dùng, vai trò<br/>Cấu hình hiện hành"| QT
  D1 -->|"Thông tin tài khoản<br/>Hồ sơ, địa chỉ hiện có<br/>Dữ liệu người dùng"| P1
  P1 -->|"Tài khoản đăng ký mới<br/>Hồ sơ, địa chỉ cập nhật<br/>Người dùng, vai trò cập nhật"| D1
  D2 -->|"Phiên còn hiệu lực"| P1
  P1 -->|"Phiên mới, phiên thu hồi<br/>Phiên bị thu hồi khi đổi mật khẩu<br/>Phiên bị thu hồi khi khóa, đổi quyền"| D2
  D12 -->|"Dữ liệu cấu hình"| P1
  P1 -->|"Cấu hình cập nhật"| D12
  D6 -->|"Lịch sử đơn của tài khoản"| P1
  D9 -->|"Lịch sử đánh giá của tài khoản"| P1
  D10 -->|"Lịch sử tin nhắn của tài khoản"| P1
  P1 -->|"Xóa giỏ của tài khoản bị xóa"| D5
  P1 -->|"Gỡ hội thoại của tài khoản bị xóa"| D10
  P1 -->|"Xóa thông báo của tài khoản bị xóa"| D11
  KH -->|"Từ khóa, tiêu chí lọc"| P2
  P2 -->|"Thông tin hàng hóa, số lượng tồn"| KH
  D3 -->|"Dữ liệu hàng hóa hiển thị<br/>Hàng hóa hiện có<br/>Cách tính giá của biến thể"| P2
  NV -->|"Hàng hóa cần thêm, sửa, xóa<br/>Yêu cầu xem khuyến mãi<br/>Thông tin nhà cung cấp<br/>Phiếu nhập hàng, số lượng kiểm kê"| P2
  P2 -->|"Danh sách hàng hóa, tồn kho<br/>Danh sách khuyến mãi<br/>Danh sách nhà cung cấp<br/>Tồn kho, giá mua, lịch sử nhập"| NV
  P2 -->|"Hàng hóa cập nhật<br/>Giá bán tính lại theo giá mua"| D3
  QT -->|"Thương hiệu cần thêm, xóa; danh mục cần xóa<br/>Thông tin khuyến mãi cần cập nhật"| P2
  P2 -->|"Kết quả quản trị thương hiệu, danh mục<br/>Kết quả cập nhật khuyến mãi"| QT
  D4 -->|"Khuyến mãi hiện có"| P2
  P2 -->|"Khuyến mãi cập nhật"| D4
  KH -->|"Yêu cầu cập nhật giỏ hàng, mua lại<br/>Thông tin đặt hàng"| P3
  P3 -->|"Thông tin giỏ hàng<br/>Thông báo lỗi đặt hàng<br/>Xác nhận đặt hàng"| KH
  D6 -->|"Dòng hàng của đơn cũ"| P3
  D5 -->|"Giỏ hàng hiện tại<br/>Dòng hàng đặt mua"| P3
  P3 -->|"Giỏ hàng cập nhật<br/>Xóa giỏ hàng đã đặt"| D5
  D1 -->|"Địa chỉ giao hàng đã lưu"| P3
  D4 -->|"Điều kiện khuyến mãi"| P3
  P3 -->|"Đơn hàng mới chờ duyệt"| D6
  P3 -->|"Lượt sử dụng khuyến mãi"| D4
  P3 -->|"Yêu cầu khởi tạo thanh toán"| P5
  KH -->|"Yêu cầu xem đơn của tôi<br/>Yêu cầu hủy đơn của khách"| P4
  P4 -->|"Thông tin, trạng thái đơn hàng<br/>Kết quả hủy đơn cho khách"| KH
  NV -->|"Tiêu chí tra cứu đơn<br/>Yêu cầu duyệt đơn<br/>Yêu cầu hủy đơn của nhân viên<br/>Trạng thái giao hàng"| P4
  P4 -->|"Danh sách đơn hàng<br/>Kết quả duyệt đơn<br/>Kết quả hủy đơn cho nhân viên<br/>Kết quả cập nhật trạng thái"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4
  P4 -->|"Trạng thái, lịch sử đơn"| D6
  P4 -->|"Yêu cầu lập hóa đơn<br/>Yêu cầu hủy hóa đơn"| P6
  D6 -->|"Đơn cần thanh toán"| P5
  P5 -->|"Giao dịch, lịch sử thanh toán"| D7
  D7 -->|"Dữ liệu giao dịch"| P5
  P5 -->|"Trạng thái thanh toán của đơn"| D6
  P5 -->|"Yêu cầu thanh toán<br/>Phản hồi nhận IPN"| CTT
  P5 -->|"Hướng dẫn thanh toán<br/>Kết quả thanh toán"| KH
  CTT -->|"Kết quả giao dịch (return, IPN)"| P5
  NV -->|"Xác nhận chuyển khoản, yêu cầu hoàn tiền"| P5
  P5 -->|"Danh sách, trạng thái thanh toán"| NV
  P5 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4
  D6 -->|"Chi tiết đơn được duyệt"| P6
  D1 -->|"Thông tin người mua, người duyệt"| P6
  P6 -->|"Hóa đơn mới<br/>Trạng thái hủy hóa đơn"| D8
  D8 -->|"Hóa đơn của đơn bị hủy<br/>Dữ liệu hóa đơn"| P6
  NV -->|"Khoảng thời gian cần xem<br/>Yêu cầu in hóa đơn"| P6
  P6 -->|"Danh sách hóa đơn<br/>Hóa đơn bán hàng để in"| NV
  NV -->|"Kỳ báo cáo doanh thu<br/>Kỳ thống kê hàng bán<br/>Yêu cầu thống kê tồn kho"| P7
  P7 -->|"Báo cáo doanh thu<br/>Thống kê hàng bán chạy<br/>Thống kê tồn kho"| NV
  D6 -->|"Đơn, dòng hàng trong kỳ"| P7
  KH -->|"Đánh giá của khách<br/>Tin nhắn cần hỗ trợ<br/>Yêu cầu xem, đánh dấu đã đọc"| P8
  P8 -->|"Đánh giá sản phẩm hiển thị<br/>Tin nhắn trả lời<br/>Danh sách thông báo"| KH
  NV -->|"Yêu cầu duyệt, xóa đánh giá<br/>Nội dung trả lời<br/>Nội dung thông báo cần gửi"| P8
  P8 -->|"Danh sách đánh giá<br/>Danh sách hội thoại, tin nhắn<br/>Kết quả gửi thông báo"| NV
  D3 -->|"Thông tin sản phẩm liên quan"| P8
  D9 -->|"Dữ liệu đánh giá"| P8
  P8 -->|"Đánh giá cập nhật"| D9
  D10 -->|"Lịch sử hội thoại"| P8
  P8 -->|"Hội thoại, tin nhắn mới"| D10
  D11 -->|"Dữ liệu thông báo"| P8
  P8 -->|"Thông báo cập nhật"| D11
  D14 -->|"Số lượng tồn hiển thị<br/>Tồn kho, giá mua của hàng hóa<br/>Lịch sử nhập theo nhà cung cấp<br/>Dữ liệu tồn kho, phiếu nhập"| P2
  D13 -->|"Nhà cung cấp hiện có<br/>Nhà cung cấp đang hợp tác"| P2
  P2 -->|"Nhà cung cấp cập nhật"| D13
  P2 -->|"Tồn kho, giá mua, phiếu nhập mới"| D14
  D3 -->|"Giá bán khi đặt"| P3
  D14 -->|"Tồn kho khi đặt"| P3
  D14 -->|"Số lượng tồn khi duyệt"| P4
  P4 -->|"Tồn kho đã trừ<br/>Tồn kho hoàn lại"| D14
  D14 -->|"Số liệu tồn kho"| P7
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

## Hình tách theo từng tiến trình

### Tiến trình 1.0 – Quản trị tài khoản và hệ thống

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P1("1.0<br/>Quản trị tài khoản<br/>và hệ thống"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  D1[["D1 | Người dùng"]]:::store
  D2[["D2 | Phiên đăng nhập"]]:::store
  D12[["D12 | Cấu hình"]]:::store
  D6[["D6 | Đơn hàng"]]:::store
  D9[["D9 | Đánh giá"]]:::store
  D10[["D10 | Hội thoại"]]:::store
  D5[["D5 | Giỏ hàng"]]:::store
  D11[["D11 | Thông báo"]]:::store
  KH -->|"Thông tin đăng ký, đăng nhập<br/>Thông tin hồ sơ, địa chỉ, mật khẩu"| P1
  P1 -->|"Kết quả xác thực khách hàng<br/>Hồ sơ, địa chỉ đã lưu"| KH
  NV -->|"Thông tin đăng nhập nhân viên<br/>Yêu cầu xem khách hàng"| P1
  P1 -->|"Kết quả đăng nhập nhân viên<br/>Danh sách khách hàng"| NV
  QT -->|"Thông tin đăng nhập quản trị<br/>Yêu cầu quản lý người dùng, phân quyền<br/>Thông tin cấu hình"| P1
  P1 -->|"Kết quả đăng nhập quản trị<br/>Danh sách người dùng, vai trò<br/>Cấu hình hiện hành"| QT
  D1 -->|"Thông tin tài khoản<br/>Hồ sơ, địa chỉ hiện có<br/>Dữ liệu người dùng"| P1
  P1 -->|"Tài khoản đăng ký mới<br/>Hồ sơ, địa chỉ cập nhật<br/>Người dùng, vai trò cập nhật"| D1
  D2 -->|"Phiên còn hiệu lực"| P1
  P1 -->|"Phiên mới, phiên thu hồi<br/>Phiên bị thu hồi khi đổi mật khẩu<br/>Phiên bị thu hồi khi khóa, đổi quyền"| D2
  D12 -->|"Dữ liệu cấu hình"| P1
  P1 -->|"Cấu hình cập nhật"| D12
  D6 -->|"Lịch sử đơn của tài khoản"| P1
  D9 -->|"Lịch sử đánh giá của tài khoản"| P1
  D10 -->|"Lịch sử tin nhắn của tài khoản"| P1
  P1 -->|"Xóa giỏ của tài khoản bị xóa"| D5
  P1 -->|"Gỡ hội thoại của tài khoản bị xóa"| D10
  P1 -->|"Xóa thông báo của tài khoản bị xóa"| D11
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 2.0 – Quản lý hàng hóa và khuyến mãi

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P2("2.0<br/>Quản lý hàng hóa<br/>và khuyến mãi"):::proc
  D3[["D3 | Hàng hóa"]]:::store
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  D4[["D4 | Khuyến mãi"]]:::store
  D13[["D13 | Nhà cung cấp"]]:::store
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Từ khóa, tiêu chí lọc"| P2
  P2 -->|"Thông tin hàng hóa, số lượng tồn"| KH
  D3 -->|"Dữ liệu hàng hóa hiển thị<br/>Hàng hóa hiện có<br/>Cách tính giá của biến thể"| P2
  NV -->|"Hàng hóa cần thêm, sửa, xóa<br/>Yêu cầu xem khuyến mãi<br/>Thông tin nhà cung cấp<br/>Phiếu nhập hàng, số lượng kiểm kê"| P2
  P2 -->|"Danh sách hàng hóa, tồn kho<br/>Danh sách khuyến mãi<br/>Danh sách nhà cung cấp<br/>Tồn kho, giá mua, lịch sử nhập"| NV
  P2 -->|"Hàng hóa cập nhật<br/>Giá bán tính lại theo giá mua"| D3
  QT -->|"Thương hiệu cần thêm, xóa; danh mục cần xóa<br/>Thông tin khuyến mãi cần cập nhật"| P2
  P2 -->|"Kết quả quản trị thương hiệu, danh mục<br/>Kết quả cập nhật khuyến mãi"| QT
  D4 -->|"Khuyến mãi hiện có"| P2
  P2 -->|"Khuyến mãi cập nhật"| D4
  D14 -->|"Số lượng tồn hiển thị<br/>Tồn kho, giá mua của hàng hóa<br/>Lịch sử nhập theo nhà cung cấp<br/>Dữ liệu tồn kho, phiếu nhập"| P2
  D13 -->|"Nhà cung cấp hiện có<br/>Nhà cung cấp đang hợp tác"| P2
  P2 -->|"Nhà cung cấp cập nhật"| D13
  P2 -->|"Tồn kho, giá mua, phiếu nhập mới"| D14
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 3.0 – Đặt hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P3("3.0<br/>Đặt hàng"):::proc
  D3[["D3 | Hàng hóa"]]:::store
  D6[["D6 | Đơn hàng"]]:::store
  D5[["D5 | Giỏ hàng"]]:::store
  D1[["D1 | Người dùng"]]:::store
  D4[["D4 | Khuyến mãi"]]:::store
  P5("5.0<br/>Thanh toán"):::proc
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Yêu cầu cập nhật giỏ hàng, mua lại<br/>Thông tin đặt hàng"| P3
  P3 -->|"Thông tin giỏ hàng<br/>Thông báo lỗi đặt hàng<br/>Xác nhận đặt hàng"| KH
  D6 -->|"Dòng hàng của đơn cũ"| P3
  D5 -->|"Giỏ hàng hiện tại<br/>Dòng hàng đặt mua"| P3
  P3 -->|"Giỏ hàng cập nhật<br/>Xóa giỏ hàng đã đặt"| D5
  D1 -->|"Địa chỉ giao hàng đã lưu"| P3
  D4 -->|"Điều kiện khuyến mãi"| P3
  P3 -->|"Đơn hàng mới chờ duyệt"| D6
  P3 -->|"Lượt sử dụng khuyến mãi"| D4
  P3 -->|"Yêu cầu khởi tạo thanh toán"| P5
  D3 -->|"Giá bán khi đặt"| P3
  D14 -->|"Tồn kho khi đặt"| P3
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 4.0 – Xử lý đơn hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P4("4.0<br/>Xử lý đơn hàng"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  D6[["D6 | Đơn hàng"]]:::store
  P6("6.0<br/>Quản lý hóa đơn"):::proc
  P5("5.0<br/>Thanh toán"):::proc
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Yêu cầu xem đơn của tôi<br/>Yêu cầu hủy đơn của khách"| P4
  P4 -->|"Thông tin, trạng thái đơn hàng<br/>Kết quả hủy đơn cho khách"| KH
  NV -->|"Tiêu chí tra cứu đơn<br/>Yêu cầu duyệt đơn<br/>Yêu cầu hủy đơn của nhân viên<br/>Trạng thái giao hàng"| P4
  P4 -->|"Danh sách đơn hàng<br/>Kết quả duyệt đơn<br/>Kết quả hủy đơn cho nhân viên<br/>Kết quả cập nhật trạng thái"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4
  P4 -->|"Trạng thái, lịch sử đơn"| D6
  P4 -->|"Yêu cầu lập hóa đơn<br/>Yêu cầu hủy hóa đơn"| P6
  P5 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4
  D14 -->|"Số lượng tồn khi duyệt"| P4
  P4 -->|"Tồn kho đã trừ<br/>Tồn kho hoàn lại"| D14
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 5.0 – Thanh toán

```mermaid
flowchart LR
  P3("3.0<br/>Đặt hàng"):::proc
  P5("5.0<br/>Thanh toán"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D7[["D7 | Thanh toán"]]:::store
  CTT["E4<br/>Cổng thanh toán<br/>(VNPay, MoMo)"]:::ent
  KH["E1<br/>Khách hàng"]:::ent
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P4("4.0<br/>Xử lý đơn hàng"):::proc
  P3 -->|"Yêu cầu khởi tạo thanh toán"| P5
  D6 -->|"Đơn cần thanh toán"| P5
  P5 -->|"Giao dịch, lịch sử thanh toán"| D7
  D7 -->|"Dữ liệu giao dịch"| P5
  P5 -->|"Trạng thái thanh toán của đơn"| D6
  P5 -->|"Yêu cầu thanh toán<br/>Phản hồi nhận IPN"| CTT
  P5 -->|"Hướng dẫn thanh toán<br/>Kết quả thanh toán"| KH
  CTT -->|"Kết quả giao dịch (return, IPN)"| P5
  NV -->|"Xác nhận chuyển khoản, yêu cầu hoàn tiền"| P5
  P5 -->|"Danh sách, trạng thái thanh toán"| NV
  P5 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 6.0 – Quản lý hóa đơn

```mermaid
flowchart LR
  P4("4.0<br/>Xử lý đơn hàng"):::proc
  P6("6.0<br/>Quản lý hóa đơn"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D1[["D1 | Người dùng"]]:::store
  D8[["D8 | Hóa đơn"]]:::store
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P4 -->|"Yêu cầu lập hóa đơn<br/>Yêu cầu hủy hóa đơn"| P6
  D6 -->|"Chi tiết đơn được duyệt"| P6
  D1 -->|"Thông tin người mua, người duyệt"| P6
  P6 -->|"Hóa đơn mới<br/>Trạng thái hủy hóa đơn"| D8
  D8 -->|"Hóa đơn của đơn bị hủy<br/>Dữ liệu hóa đơn"| P6
  NV -->|"Khoảng thời gian cần xem<br/>Yêu cầu in hóa đơn"| P6
  P6 -->|"Danh sách hóa đơn<br/>Hóa đơn bán hàng để in"| NV
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 7.0 – Thống kê, báo cáo bán hàng

```mermaid
flowchart LR
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P7("7.0<br/>Thống kê,<br/>báo cáo bán hàng"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D14[["D14 | Kho hàng"]]:::store
  NV -->|"Kỳ báo cáo doanh thu<br/>Kỳ thống kê hàng bán<br/>Yêu cầu thống kê tồn kho"| P7
  P7 -->|"Báo cáo doanh thu<br/>Thống kê hàng bán chạy<br/>Thống kê tồn kho"| NV
  D6 -->|"Đơn, dòng hàng trong kỳ"| P7
  D14 -->|"Số liệu tồn kho"| P7
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

### Tiến trình 8.0 – Chăm sóc khách hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P8("8.0<br/>Chăm sóc<br/>khách hàng"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  D3[["D3 | Hàng hóa"]]:::store
  D9[["D9 | Đánh giá"]]:::store
  D10[["D10 | Hội thoại"]]:::store
  D11[["D11 | Thông báo"]]:::store
  KH -->|"Đánh giá của khách<br/>Tin nhắn cần hỗ trợ<br/>Yêu cầu xem, đánh dấu đã đọc"| P8
  P8 -->|"Đánh giá sản phẩm hiển thị<br/>Tin nhắn trả lời<br/>Danh sách thông báo"| KH
  NV -->|"Yêu cầu duyệt, xóa đánh giá<br/>Nội dung trả lời<br/>Nội dung thông báo cần gửi"| P8
  P8 -->|"Danh sách đánh giá<br/>Danh sách hội thoại, tin nhắn<br/>Kết quả gửi thông báo"| NV
  D3 -->|"Thông tin sản phẩm liên quan"| P8
  D9 -->|"Dữ liệu đánh giá"| P8
  P8 -->|"Đánh giá cập nhật"| D9
  D10 -->|"Lịch sử hội thoại"| P8
  P8 -->|"Hội thoại, tin nhắn mới"| D10
  D11 -->|"Dữ liệu thông báo"| P8
  P8 -->|"Thông báo cập nhật"| D11
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

## Bảng dòng dữ liệu mức đỉnh

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 1.0 | Thông tin đăng ký, đăng nhập |
| 2 | 1.0 | E1 Khách hàng | Kết quả xác thực khách hàng |
| 3 | E2 Nhân viên bán hàng | 1.0 | Thông tin đăng nhập nhân viên |
| 4 | 1.0 | E2 Nhân viên bán hàng | Kết quả đăng nhập nhân viên |
| 5 | E3 Quản trị viên | 1.0 | Thông tin đăng nhập quản trị |
| 6 | 1.0 | E3 Quản trị viên | Kết quả đăng nhập quản trị |
| 7 | D1 Người dùng | 1.0 | Thông tin tài khoản |
| 8 | 1.0 | D1 Người dùng | Tài khoản đăng ký mới |
| 9 | D2 Phiên đăng nhập | 1.0 | Phiên còn hiệu lực |
| 10 | 1.0 | D2 Phiên đăng nhập | Phiên mới, phiên thu hồi |
| 11 | E1 Khách hàng | 1.0 | Thông tin hồ sơ, địa chỉ, mật khẩu |
| 12 | 1.0 | E1 Khách hàng | Hồ sơ, địa chỉ đã lưu |
| 13 | D1 Người dùng | 1.0 | Hồ sơ, địa chỉ hiện có |
| 14 | 1.0 | D1 Người dùng | Hồ sơ, địa chỉ cập nhật |
| 15 | 1.0 | D2 Phiên đăng nhập | Phiên bị thu hồi khi đổi mật khẩu |
| 16 | E3 Quản trị viên | 1.0 | Yêu cầu quản lý người dùng, phân quyền |
| 17 | 1.0 | E3 Quản trị viên | Danh sách người dùng, vai trò |
| 18 | D1 Người dùng | 1.0 | Dữ liệu người dùng |
| 19 | 1.0 | D1 Người dùng | Người dùng, vai trò cập nhật |
| 20 | E3 Quản trị viên | 1.0 | Thông tin cấu hình |
| 21 | 1.0 | E3 Quản trị viên | Cấu hình hiện hành |
| 22 | D12 Cấu hình | 1.0 | Dữ liệu cấu hình |
| 23 | 1.0 | D12 Cấu hình | Cấu hình cập nhật |
| 24 | E2 Nhân viên bán hàng | 1.0 | Yêu cầu xem khách hàng |
| 25 | 1.0 | E2 Nhân viên bán hàng | Danh sách khách hàng |
| 26 | 1.0 | D2 Phiên đăng nhập | Phiên bị thu hồi khi khóa, đổi quyền |
| 27 | D6 Đơn hàng | 1.0 | Lịch sử đơn của tài khoản |
| 28 | D9 Đánh giá | 1.0 | Lịch sử đánh giá của tài khoản |
| 29 | D10 Hội thoại | 1.0 | Lịch sử tin nhắn của tài khoản |
| 30 | 1.0 | D5 Giỏ hàng | Xóa giỏ của tài khoản bị xóa |
| 31 | 1.0 | D10 Hội thoại | Gỡ hội thoại của tài khoản bị xóa |
| 32 | 1.0 | D11 Thông báo | Xóa thông báo của tài khoản bị xóa |
| 33 | E1 Khách hàng | 2.0 | Từ khóa, tiêu chí lọc |
| 34 | 2.0 | E1 Khách hàng | Thông tin hàng hóa, số lượng tồn |
| 35 | D3 Hàng hóa | 2.0 | Dữ liệu hàng hóa hiển thị |
| 36 | E2 Nhân viên bán hàng | 2.0 | Hàng hóa cần thêm, sửa, xóa |
| 37 | 2.0 | E2 Nhân viên bán hàng | Danh sách hàng hóa, tồn kho |
| 38 | D3 Hàng hóa | 2.0 | Hàng hóa hiện có |
| 39 | 2.0 | D3 Hàng hóa | Hàng hóa cập nhật |
| 40 | E3 Quản trị viên | 2.0 | Thương hiệu cần thêm, xóa; danh mục cần xóa |
| 41 | 2.0 | E3 Quản trị viên | Kết quả quản trị thương hiệu, danh mục |
| 42 | E3 Quản trị viên | 2.0 | Thông tin khuyến mãi cần cập nhật |
| 43 | 2.0 | E3 Quản trị viên | Kết quả cập nhật khuyến mãi |
| 44 | E2 Nhân viên bán hàng | 2.0 | Yêu cầu xem khuyến mãi |
| 45 | 2.0 | E2 Nhân viên bán hàng | Danh sách khuyến mãi |
| 46 | D4 Khuyến mãi | 2.0 | Khuyến mãi hiện có |
| 47 | 2.0 | D4 Khuyến mãi | Khuyến mãi cập nhật |
| 48 | D14 Kho hàng | 2.0 | Số lượng tồn hiển thị |
| 49 | D14 Kho hàng | 2.0 | Tồn kho, giá mua của hàng hóa |
| 50 | E2 Nhân viên bán hàng | 2.0 | Thông tin nhà cung cấp |
| 51 | 2.0 | E2 Nhân viên bán hàng | Danh sách nhà cung cấp |
| 52 | D13 Nhà cung cấp | 2.0 | Nhà cung cấp hiện có |
| 53 | 2.0 | D13 Nhà cung cấp | Nhà cung cấp cập nhật |
| 54 | D14 Kho hàng | 2.0 | Lịch sử nhập theo nhà cung cấp |
| 55 | E2 Nhân viên bán hàng | 2.0 | Phiếu nhập hàng, số lượng kiểm kê |
| 56 | 2.0 | E2 Nhân viên bán hàng | Tồn kho, giá mua, lịch sử nhập |
| 57 | D13 Nhà cung cấp | 2.0 | Nhà cung cấp đang hợp tác |
| 58 | D14 Kho hàng | 2.0 | Dữ liệu tồn kho, phiếu nhập |
| 59 | 2.0 | D14 Kho hàng | Tồn kho, giá mua, phiếu nhập mới |
| 60 | D3 Hàng hóa | 2.0 | Cách tính giá của biến thể |
| 61 | 2.0 | D3 Hàng hóa | Giá bán tính lại theo giá mua |
| 62 | E1 Khách hàng | 3.0 | Yêu cầu cập nhật giỏ hàng, mua lại |
| 63 | 3.0 | E1 Khách hàng | Thông tin giỏ hàng |
| 64 | D6 Đơn hàng | 3.0 | Dòng hàng của đơn cũ |
| 65 | D5 Giỏ hàng | 3.0 | Giỏ hàng hiện tại |
| 66 | 3.0 | D5 Giỏ hàng | Giỏ hàng cập nhật |
| 67 | E1 Khách hàng | 3.0 | Thông tin đặt hàng |
| 68 | 3.0 | E1 Khách hàng | Thông báo lỗi đặt hàng |
| 69 | D5 Giỏ hàng | 3.0 | Dòng hàng đặt mua |
| 70 | D1 Người dùng | 3.0 | Địa chỉ giao hàng đã lưu |
| 71 | D4 Khuyến mãi | 3.0 | Điều kiện khuyến mãi |
| 72 | 3.0 | D6 Đơn hàng | Đơn hàng mới chờ duyệt |
| 73 | 3.0 | D4 Khuyến mãi | Lượt sử dụng khuyến mãi |
| 74 | 3.0 | D5 Giỏ hàng | Xóa giỏ hàng đã đặt |
| 75 | 3.0 | E1 Khách hàng | Xác nhận đặt hàng |
| 76 | 3.0 | 5.0 | Yêu cầu khởi tạo thanh toán |
| 77 | D3 Hàng hóa | 3.0 | Giá bán khi đặt |
| 78 | D14 Kho hàng | 3.0 | Tồn kho khi đặt |
| 79 | E1 Khách hàng | 4.0 | Yêu cầu xem đơn của tôi |
| 80 | 4.0 | E1 Khách hàng | Thông tin, trạng thái đơn hàng |
| 81 | E2 Nhân viên bán hàng | 4.0 | Tiêu chí tra cứu đơn |
| 82 | 4.0 | E2 Nhân viên bán hàng | Danh sách đơn hàng |
| 83 | D6 Đơn hàng | 4.0 | Dữ liệu đơn hàng |
| 84 | E2 Nhân viên bán hàng | 4.0 | Yêu cầu duyệt đơn |
| 85 | 4.0 | E2 Nhân viên bán hàng | Kết quả duyệt đơn |
| 86 | 4.0 | D6 Đơn hàng | Trạng thái, lịch sử đơn |
| 87 | 4.0 | 6.0 | Yêu cầu lập hóa đơn |
| 88 | E1 Khách hàng | 4.0 | Yêu cầu hủy đơn của khách |
| 89 | 4.0 | E1 Khách hàng | Kết quả hủy đơn cho khách |
| 90 | E2 Nhân viên bán hàng | 4.0 | Yêu cầu hủy đơn của nhân viên |
| 91 | 4.0 | E2 Nhân viên bán hàng | Kết quả hủy đơn cho nhân viên |
| 92 | 4.0 | 6.0 | Yêu cầu hủy hóa đơn |
| 93 | E2 Nhân viên bán hàng | 4.0 | Trạng thái giao hàng |
| 94 | 4.0 | E2 Nhân viên bán hàng | Kết quả cập nhật trạng thái |
| 95 | D6 Đơn hàng | 5.0 | Đơn cần thanh toán |
| 96 | 5.0 | D7 Thanh toán | Giao dịch, lịch sử thanh toán |
| 97 | D7 Thanh toán | 5.0 | Dữ liệu giao dịch |
| 98 | 5.0 | D6 Đơn hàng | Trạng thái thanh toán của đơn |
| 99 | 5.0 | E4 Cổng thanh toán (VNPay, MoMo) | Yêu cầu thanh toán |
| 100 | 5.0 | E1 Khách hàng | Hướng dẫn thanh toán |
| 101 | E4 Cổng thanh toán (VNPay, MoMo) | 5.0 | Kết quả giao dịch (return, IPN) |
| 102 | 5.0 | E4 Cổng thanh toán (VNPay, MoMo) | Phản hồi nhận IPN |
| 103 | 5.0 | E1 Khách hàng | Kết quả thanh toán |
| 104 | E2 Nhân viên bán hàng | 5.0 | Xác nhận chuyển khoản, yêu cầu hoàn tiền |
| 105 | 5.0 | E2 Nhân viên bán hàng | Danh sách, trạng thái thanh toán |
| 106 | 5.0 | 4.0 | Yêu cầu duyệt tự động đơn đã thanh toán |
| 107 | D14 Kho hàng | 4.0 | Số lượng tồn khi duyệt |
| 108 | 4.0 | D14 Kho hàng | Tồn kho đã trừ |
| 109 | 4.0 | D14 Kho hàng | Tồn kho hoàn lại |
| 110 | D6 Đơn hàng | 6.0 | Chi tiết đơn được duyệt |
| 111 | D1 Người dùng | 6.0 | Thông tin người mua, người duyệt |
| 112 | 6.0 | D8 Hóa đơn | Hóa đơn mới |
| 113 | D8 Hóa đơn | 6.0 | Hóa đơn của đơn bị hủy |
| 114 | 6.0 | D8 Hóa đơn | Trạng thái hủy hóa đơn |
| 115 | E2 Nhân viên bán hàng | 6.0 | Khoảng thời gian cần xem |
| 116 | 6.0 | E2 Nhân viên bán hàng | Danh sách hóa đơn |
| 117 | D8 Hóa đơn | 6.0 | Dữ liệu hóa đơn |
| 118 | E2 Nhân viên bán hàng | 6.0 | Yêu cầu in hóa đơn |
| 119 | 6.0 | E2 Nhân viên bán hàng | Hóa đơn bán hàng để in |
| 120 | E2 Nhân viên bán hàng | 7.0 | Kỳ báo cáo doanh thu |
| 121 | 7.0 | E2 Nhân viên bán hàng | Báo cáo doanh thu |
| 122 | D6 Đơn hàng | 7.0 | Đơn, dòng hàng trong kỳ |
| 123 | E2 Nhân viên bán hàng | 7.0 | Kỳ thống kê hàng bán |
| 124 | 7.0 | E2 Nhân viên bán hàng | Thống kê hàng bán chạy |
| 125 | E2 Nhân viên bán hàng | 7.0 | Yêu cầu thống kê tồn kho |
| 126 | 7.0 | E2 Nhân viên bán hàng | Thống kê tồn kho |
| 127 | D14 Kho hàng | 7.0 | Số liệu tồn kho |
| 128 | E1 Khách hàng | 8.0 | Đánh giá của khách |
| 129 | 8.0 | E1 Khách hàng | Đánh giá sản phẩm hiển thị |
| 130 | E2 Nhân viên bán hàng | 8.0 | Yêu cầu duyệt, xóa đánh giá |
| 131 | 8.0 | E2 Nhân viên bán hàng | Danh sách đánh giá |
| 132 | D3 Hàng hóa | 8.0 | Thông tin sản phẩm liên quan |
| 133 | D9 Đánh giá | 8.0 | Dữ liệu đánh giá |
| 134 | 8.0 | D9 Đánh giá | Đánh giá cập nhật |
| 135 | E1 Khách hàng | 8.0 | Tin nhắn cần hỗ trợ |
| 136 | 8.0 | E1 Khách hàng | Tin nhắn trả lời |
| 137 | E2 Nhân viên bán hàng | 8.0 | Nội dung trả lời |
| 138 | 8.0 | E2 Nhân viên bán hàng | Danh sách hội thoại, tin nhắn |
| 139 | D10 Hội thoại | 8.0 | Lịch sử hội thoại |
| 140 | 8.0 | D10 Hội thoại | Hội thoại, tin nhắn mới |
| 141 | E1 Khách hàng | 8.0 | Yêu cầu xem, đánh dấu đã đọc |
| 142 | 8.0 | E1 Khách hàng | Danh sách thông báo |
| 143 | E2 Nhân viên bán hàng | 8.0 | Nội dung thông báo cần gửi |
| 144 | 8.0 | E2 Nhân viên bán hàng | Kết quả gửi thông báo |
| 145 | D11 Thông báo | 8.0 | Dữ liệu thông báo |
| 146 | 8.0 | D11 Thông báo | Thông báo cập nhật |
