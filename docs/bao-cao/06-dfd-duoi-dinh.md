# 6. Sơ đồ luồng dữ liệu dưới đỉnh

Mỗi tiến trình mức đỉnh x.0 được phân rã thành các tiến trình x.y. Tác nhân, kho dữ liệu và tiến trình bên ngoài (mã khác nhóm x) xuất hiện trong hình là các đầu nối ở biên; tên và chiều dòng dữ liệu qua biên trùng với [sơ đồ mức đỉnh](05-dfd-muc-dinh.md). Dòng nối hai tiến trình cùng nhóm là dòng nội bộ, chỉ xuất hiện ở mức này.

## 6.1. Phân rã tiến trình 1.0 – Quản trị tài khoản và hệ thống

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P1_1("1.1<br/>Đăng ký,<br/>xác thực"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  D1[["D1 | Người dùng"]]:::store
  D2[["D2 | Phiên đăng nhập"]]:::store
  P1_2("1.2<br/>Quản lý hồ sơ<br/>và địa chỉ"):::proc
  KH -->|"Thông tin đăng ký, đăng nhập"| P1_1
  P1_1 -->|"Kết quả xác thực khách hàng"| KH
  NV -->|"Thông tin đăng nhập nhân viên"| P1_1
  P1_1 -->|"Kết quả đăng nhập nhân viên"| NV
  QT -->|"Thông tin đăng nhập quản trị"| P1_1
  P1_1 -->|"Kết quả đăng nhập quản trị"| QT
  D1 -->|"Thông tin tài khoản"| P1_1
  P1_1 -->|"Tài khoản đăng ký mới"| D1
  D2 -->|"Phiên còn hiệu lực"| P1_1
  P1_1 -->|"Phiên mới, phiên thu hồi"| D2
  KH -->|"Thông tin hồ sơ, địa chỉ, mật khẩu"| P1_2
  P1_2 -->|"Hồ sơ, địa chỉ đã lưu"| KH
  D1 -->|"Hồ sơ, địa chỉ hiện có"| P1_2
  P1_2 -->|"Hồ sơ, địa chỉ cập nhật"| D1
  P1_2 -->|"Phiên bị thu hồi khi đổi mật khẩu"| D2
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

```mermaid
flowchart LR
  QT["E3<br/>Quản trị viên"]:::ent
  P1_4("1.4<br/>Quản lý cấu hình<br/>hệ thống"):::proc
  D12[["D12 | Cấu hình"]]:::store
  QT -->|"Thông tin cấu hình"| P1_4
  P1_4 -->|"Cấu hình hiện hành"| QT
  D12 -->|"Dữ liệu cấu hình"| P1_4
  P1_4 -->|"Cấu hình cập nhật"| D12
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

```mermaid
flowchart LR
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  D1[["D1 | Người dùng"]]:::store
  D2[["D2 | Phiên đăng nhập"]]:::store
  P1_3("1.3<br/>Quản lý người dùng,<br/>phân quyền"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D9[["D9 | Đánh giá"]]:::store
  D10[["D10 | Hội thoại"]]:::store
  D5[["D5 | Giỏ hàng"]]:::store
  D11[["D11 | Thông báo"]]:::store
  QT -->|"Yêu cầu quản lý người dùng, phân quyền"| P1_3
  P1_3 -->|"Danh sách người dùng, vai trò"| QT
  D1 -->|"Dữ liệu người dùng"| P1_3
  P1_3 -->|"Người dùng, vai trò cập nhật"| D1
  NV -->|"Yêu cầu xem khách hàng"| P1_3
  P1_3 -->|"Danh sách khách hàng"| NV
  P1_3 -->|"Phiên bị thu hồi khi khóa, đổi quyền"| D2
  D6 -->|"Lịch sử đơn của tài khoản"| P1_3
  D9 -->|"Lịch sử đánh giá của tài khoản"| P1_3
  D10 -->|"Lịch sử tin nhắn của tài khoản"| P1_3
  P1_3 -->|"Xóa giỏ của tài khoản bị xóa"| D5
  P1_3 -->|"Gỡ hội thoại của tài khoản bị xóa"| D10
  P1_3 -->|"Xóa thông báo của tài khoản bị xóa"| D11
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Khách tự đăng ký (luôn nhận vai trò `customer`); mọi người dùng đăng nhập qua cùng một tiến trình, hệ thống cấp mã truy cập và phiên làm mới. Đổi mật khẩu thuộc 1.2 và thu hồi các phiên cũ. Ở 1.3, quản trị viên thêm, sửa, khóa, xóa người dùng và gán vai trò; không được tự khóa, tự xóa, tự đổi vai trò, và hệ thống luôn còn ít nhất một quản trị viên hoạt động. Tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn chỉ bị khóa thay vì xóa; tài khoản chưa có lịch sử mới bị xóa cùng dữ liệu riêng. Nhân viên bán hàng chỉ xem được khách hàng.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 1.1 | Thông tin đăng ký, đăng nhập |
| 2 | 1.1 | E1 Khách hàng | Kết quả xác thực khách hàng |
| 3 | E2 Nhân viên bán hàng | 1.1 | Thông tin đăng nhập nhân viên |
| 4 | 1.1 | E2 Nhân viên bán hàng | Kết quả đăng nhập nhân viên |
| 5 | E3 Quản trị viên | 1.1 | Thông tin đăng nhập quản trị |
| 6 | 1.1 | E3 Quản trị viên | Kết quả đăng nhập quản trị |
| 7 | D1 Người dùng | 1.1 | Thông tin tài khoản |
| 8 | 1.1 | D1 Người dùng | Tài khoản đăng ký mới |
| 9 | D2 Phiên đăng nhập | 1.1 | Phiên còn hiệu lực |
| 10 | 1.1 | D2 Phiên đăng nhập | Phiên mới, phiên thu hồi |
| 11 | E1 Khách hàng | 1.2 | Thông tin hồ sơ, địa chỉ, mật khẩu |
| 12 | 1.2 | E1 Khách hàng | Hồ sơ, địa chỉ đã lưu |
| 13 | D1 Người dùng | 1.2 | Hồ sơ, địa chỉ hiện có |
| 14 | 1.2 | D1 Người dùng | Hồ sơ, địa chỉ cập nhật |
| 15 | 1.2 | D2 Phiên đăng nhập | Phiên bị thu hồi khi đổi mật khẩu |
| 16 | E3 Quản trị viên | 1.3 | Yêu cầu quản lý người dùng, phân quyền |
| 17 | 1.3 | E3 Quản trị viên | Danh sách người dùng, vai trò |
| 18 | D1 Người dùng | 1.3 | Dữ liệu người dùng |
| 19 | 1.3 | D1 Người dùng | Người dùng, vai trò cập nhật |
| 20 | E3 Quản trị viên | 1.4 | Thông tin cấu hình |
| 21 | 1.4 | E3 Quản trị viên | Cấu hình hiện hành |
| 22 | D12 Cấu hình | 1.4 | Dữ liệu cấu hình |
| 23 | 1.4 | D12 Cấu hình | Cấu hình cập nhật |
| 24 | E2 Nhân viên bán hàng | 1.3 | Yêu cầu xem khách hàng |
| 25 | 1.3 | E2 Nhân viên bán hàng | Danh sách khách hàng |
| 26 | 1.3 | D2 Phiên đăng nhập | Phiên bị thu hồi khi khóa, đổi quyền |
| 27 | D6 Đơn hàng | 1.3 | Lịch sử đơn của tài khoản |
| 28 | D9 Đánh giá | 1.3 | Lịch sử đánh giá của tài khoản |
| 29 | D10 Hội thoại | 1.3 | Lịch sử tin nhắn của tài khoản |
| 30 | 1.3 | D5 Giỏ hàng | Xóa giỏ của tài khoản bị xóa |
| 31 | 1.3 | D10 Hội thoại | Gỡ hội thoại của tài khoản bị xóa |
| 32 | 1.3 | D11 Thông báo | Xóa thông báo của tài khoản bị xóa |

## 6.2. Phân rã tiến trình 2.0 – Quản lý hàng hóa và khuyến mãi

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P2_1("2.1<br/>Tra cứu, tìm kiếm,<br/>lọc hàng hóa"):::proc
  D3[["D3 | Hàng hóa"]]:::store
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P2_2("2.2<br/>Thêm, sửa, xóa<br/>hàng hóa"):::proc
  QT["E3<br/>Quản trị viên"]:::ent
  P2_3("2.3<br/>Quản lý<br/>khuyến mãi"):::proc
  D4[["D4 | Khuyến mãi"]]:::store
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Từ khóa, tiêu chí lọc"| P2_1
  P2_1 -->|"Thông tin hàng hóa, số lượng tồn"| KH
  D3 -->|"Dữ liệu hàng hóa hiển thị"| P2_1
  NV -->|"Hàng hóa cần thêm, sửa, xóa"| P2_2
  P2_2 -->|"Danh sách hàng hóa, tồn kho"| NV
  D3 -->|"Hàng hóa hiện có"| P2_2
  P2_2 -->|"Hàng hóa cập nhật"| D3
  QT -->|"Thương hiệu cần thêm, xóa; danh mục cần xóa"| P2_2
  P2_2 -->|"Kết quả quản trị thương hiệu, danh mục"| QT
  QT -->|"Thông tin khuyến mãi cần cập nhật"| P2_3
  P2_3 -->|"Kết quả cập nhật khuyến mãi"| QT
  NV -->|"Yêu cầu xem khuyến mãi"| P2_3
  P2_3 -->|"Danh sách khuyến mãi"| NV
  D4 -->|"Khuyến mãi hiện có"| P2_3
  P2_3 -->|"Khuyến mãi cập nhật"| D4
  D14 -->|"Số lượng tồn hiển thị"| P2_1
  D14 -->|"Tồn kho, giá mua của hàng hóa"| P2_2
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

```mermaid
flowchart LR
  D3[["D3 | Hàng hóa"]]:::store
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P2_4("2.4<br/>Quản lý<br/>nhà cung cấp"):::proc
  P2_5("2.5<br/>Nhập kho,<br/>kiểm kê"):::proc
  D13[["D13 | Nhà cung cấp"]]:::store
  D14[["D14 | Kho hàng"]]:::store
  NV -->|"Thông tin nhà cung cấp"| P2_4
  P2_4 -->|"Danh sách nhà cung cấp"| NV
  D13 -->|"Nhà cung cấp hiện có"| P2_4
  P2_4 -->|"Nhà cung cấp cập nhật"| D13
  D14 -->|"Lịch sử nhập theo nhà cung cấp"| P2_4
  NV -->|"Phiếu nhập hàng, số lượng kiểm kê"| P2_5
  P2_5 -->|"Tồn kho, giá mua, lịch sử nhập"| NV
  D13 -->|"Nhà cung cấp đang hợp tác"| P2_5
  D14 -->|"Dữ liệu tồn kho, phiếu nhập"| P2_5
  P2_5 -->|"Tồn kho, giá mua, phiếu nhập mới"| D14
  D3 -->|"Cách tính giá của biến thể"| P2_5
  P2_5 -->|"Giá bán tính lại theo giá mua"| D3
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Khách xem thông tin và số lượng tồn, tìm theo tên hoặc mã, lọc theo giá, danh mục, thương hiệu. Nhân viên bán hàng thêm, sửa, xóa sản phẩm (kèm biến thể dung tích, ảnh), thêm và sửa danh mục, sửa thương hiệu, xem mã khuyến mãi. Hàng hóa không lưu số lượng: số tồn nằm ở kho hàng (D14). Ở 2.4 nhân viên thêm, sửa, ngừng hoặc xóa nhà cung cấp (nhà cung cấp đã có hàng nhập thì không xóa được). Ở 2.5 nhân viên lập phiếu nhập (nhà cung cấp, số lượng, giá mua) làm tăng tồn và cập nhật giá mua gần nhất, hoặc kiểm kê để đặt lại số tồn; giá bán của biến thể tính theo phần trăm được tính lại theo công thức giá mua × (1 + phần trăm lãi), làm tròn tới đồng, còn giá nhập tay giữ nguyên và chỉ hiển thị dòng ghi chú lãi/lỗ. Chỉ quản trị viên thêm, xóa thương hiệu, xóa danh mục và thêm, sửa, xóa mã khuyến mãi.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 2.1 | Từ khóa, tiêu chí lọc |
| 2 | 2.1 | E1 Khách hàng | Thông tin hàng hóa, số lượng tồn |
| 3 | D3 Hàng hóa | 2.1 | Dữ liệu hàng hóa hiển thị |
| 4 | D14 Kho hàng | 2.1 | Số lượng tồn hiển thị |
| 5 | E2 Nhân viên bán hàng | 2.2 | Hàng hóa cần thêm, sửa, xóa |
| 6 | 2.2 | E2 Nhân viên bán hàng | Danh sách hàng hóa, tồn kho |
| 7 | D3 Hàng hóa | 2.2 | Hàng hóa hiện có |
| 8 | 2.2 | D3 Hàng hóa | Hàng hóa cập nhật |
| 9 | E3 Quản trị viên | 2.2 | Thương hiệu cần thêm, xóa; danh mục cần xóa |
| 10 | 2.2 | E3 Quản trị viên | Kết quả quản trị thương hiệu, danh mục |
| 11 | D14 Kho hàng | 2.2 | Tồn kho, giá mua của hàng hóa |
| 12 | E3 Quản trị viên | 2.3 | Thông tin khuyến mãi cần cập nhật |
| 13 | 2.3 | E3 Quản trị viên | Kết quả cập nhật khuyến mãi |
| 14 | E2 Nhân viên bán hàng | 2.3 | Yêu cầu xem khuyến mãi |
| 15 | 2.3 | E2 Nhân viên bán hàng | Danh sách khuyến mãi |
| 16 | D4 Khuyến mãi | 2.3 | Khuyến mãi hiện có |
| 17 | 2.3 | D4 Khuyến mãi | Khuyến mãi cập nhật |
| 18 | E2 Nhân viên bán hàng | 2.4 | Thông tin nhà cung cấp |
| 19 | 2.4 | E2 Nhân viên bán hàng | Danh sách nhà cung cấp |
| 20 | D13 Nhà cung cấp | 2.4 | Nhà cung cấp hiện có |
| 21 | 2.4 | D13 Nhà cung cấp | Nhà cung cấp cập nhật |
| 22 | D14 Kho hàng | 2.4 | Lịch sử nhập theo nhà cung cấp |
| 23 | E2 Nhân viên bán hàng | 2.5 | Phiếu nhập hàng, số lượng kiểm kê |
| 24 | 2.5 | E2 Nhân viên bán hàng | Tồn kho, giá mua, lịch sử nhập |
| 25 | D13 Nhà cung cấp | 2.5 | Nhà cung cấp đang hợp tác |
| 26 | D14 Kho hàng | 2.5 | Dữ liệu tồn kho, phiếu nhập |
| 27 | 2.5 | D14 Kho hàng | Tồn kho, giá mua, phiếu nhập mới |
| 28 | D3 Hàng hóa | 2.5 | Cách tính giá của biến thể |
| 29 | 2.5 | D3 Hàng hóa | Giá bán tính lại theo giá mua |

## 6.3. Phân rã tiến trình 3.0 – Đặt hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P3_1("3.1<br/>Quản lý giỏ hàng"):::proc
  D3[["D3 | Hàng hóa"]]:::store
  D6[["D6 | Đơn hàng"]]:::store
  D5[["D5 | Giỏ hàng"]]:::store
  P3_2("3.2<br/>Kiểm tra<br/>thông tin đặt hàng"):::proc
  D1[["D1 | Người dùng"]]:::store
  D4[["D4 | Khuyến mãi"]]:::store
  P3_3("3.3<br/>Tạo đơn hàng"):::proc
  P5_1("5.1<br/>Khởi tạo thanh toán"):::proc
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Yêu cầu cập nhật giỏ hàng, mua lại"| P3_1
  P3_1 -->|"Thông tin giỏ hàng"| KH
  D6 -->|"Dòng hàng của đơn cũ"| P3_1
  D5 -->|"Giỏ hàng hiện tại"| P3_1
  P3_1 -->|"Giỏ hàng cập nhật"| D5
  KH -->|"Thông tin đặt hàng"| P3_2
  P3_2 -->|"Thông báo lỗi đặt hàng"| KH
  D5 -->|"Dòng hàng đặt mua"| P3_2
  D1 -->|"Địa chỉ giao hàng đã lưu"| P3_2
  D4 -->|"Điều kiện khuyến mãi"| P3_2
  P3_2 -->|"Đơn đặt hợp lệ"| P3_3
  P3_3 -->|"Đơn hàng mới chờ duyệt"| D6
  P3_3 -->|"Lượt sử dụng khuyến mãi"| D4
  P3_3 -->|"Xóa giỏ hàng đã đặt"| D5
  P3_3 -->|"Xác nhận đặt hàng"| KH
  P3_3 -->|"Yêu cầu khởi tạo thanh toán"| P5_1
  D3 -->|"Giá bán khi đặt"| P3_1
  D3 -->|"Giá bán khi đặt"| P3_2
  D14 -->|"Tồn kho khi đặt"| P3_1
  D14 -->|"Tồn kho khi đặt"| P3_2
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

3.2 chỉ **kiểm tra** tồn kho (D14), giá (D3) và điều kiện khuyến mãi, không ghi vào kho. 3.3 tạo đơn ở trạng thái chờ duyệt, ghi nhận lượt dùng khuyến mãi, xóa giỏ và yêu cầu khởi tạo thanh toán. **Đặt hàng không làm giảm tồn kho.**

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 3.1 | Yêu cầu cập nhật giỏ hàng, mua lại |
| 2 | 3.1 | E1 Khách hàng | Thông tin giỏ hàng |
| 3 | D6 Đơn hàng | 3.1 | Dòng hàng của đơn cũ |
| 4 | D5 Giỏ hàng | 3.1 | Giỏ hàng hiện tại |
| 5 | 3.1 | D5 Giỏ hàng | Giỏ hàng cập nhật |
| 6 | D3 Hàng hóa | 3.1 | Giá bán khi đặt |
| 7 | D14 Kho hàng | 3.1 | Tồn kho khi đặt |
| 8 | E1 Khách hàng | 3.2 | Thông tin đặt hàng |
| 9 | 3.2 | E1 Khách hàng | Thông báo lỗi đặt hàng |
| 10 | D5 Giỏ hàng | 3.2 | Dòng hàng đặt mua |
| 11 | D1 Người dùng | 3.2 | Địa chỉ giao hàng đã lưu |
| 12 | D4 Khuyến mãi | 3.2 | Điều kiện khuyến mãi |
| 13 | 3.2 | 3.3 | Đơn đặt hợp lệ |
| 14 | D3 Hàng hóa | 3.2 | Giá bán khi đặt |
| 15 | D14 Kho hàng | 3.2 | Tồn kho khi đặt |
| 16 | 3.3 | D6 Đơn hàng | Đơn hàng mới chờ duyệt |
| 17 | 3.3 | D4 Khuyến mãi | Lượt sử dụng khuyến mãi |
| 18 | 3.3 | D5 Giỏ hàng | Xóa giỏ hàng đã đặt |
| 19 | 3.3 | E1 Khách hàng | Xác nhận đặt hàng |
| 20 | 3.3 | 5.1 | Yêu cầu khởi tạo thanh toán |

## 6.4. Phân rã tiến trình 4.0 – Xử lý đơn hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P4_1("4.1<br/>Tra cứu đơn hàng"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  D6[["D6 | Đơn hàng"]]:::store
  P4_2("4.2<br/>Duyệt đơn hàng"):::proc
  P6_1("6.1<br/>Lập hóa đơn"):::proc
  P5_2("5.2<br/>Tiếp nhận kết quả<br/>từ cổng thanh toán"):::proc
  P5_3("5.3<br/>Xác nhận chuyển khoản,<br/>hoàn tiền, tra cứu"):::proc
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Yêu cầu xem đơn của tôi"| P4_1
  P4_1 -->|"Thông tin, trạng thái đơn hàng"| KH
  NV -->|"Tiêu chí tra cứu đơn"| P4_1
  P4_1 -->|"Danh sách đơn hàng"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4_1
  NV -->|"Yêu cầu duyệt đơn"| P4_2
  P4_2 -->|"Kết quả duyệt đơn"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4_2
  P4_2 -->|"Trạng thái, lịch sử đơn"| D6
  P4_2 -->|"Yêu cầu lập hóa đơn"| P6_1
  P5_2 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4_2
  P5_3 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4_2
  D14 -->|"Số lượng tồn khi duyệt"| P4_2
  P4_2 -->|"Tồn kho đã trừ"| D14
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  D6[["D6 | Đơn hàng"]]:::store
  P4_3("4.3<br/>Hủy đơn hàng"):::proc
  P6_2("6.2<br/>Hủy hóa đơn"):::proc
  P4_4("4.4<br/>Cập nhật<br/>trạng thái giao hàng"):::proc
  D14[["D14 | Kho hàng"]]:::store
  KH -->|"Yêu cầu hủy đơn của khách"| P4_3
  P4_3 -->|"Kết quả hủy đơn cho khách"| KH
  NV -->|"Yêu cầu hủy đơn của nhân viên"| P4_3
  P4_3 -->|"Kết quả hủy đơn cho nhân viên"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4_3
  P4_3 -->|"Trạng thái, lịch sử đơn"| D6
  P4_3 -->|"Yêu cầu hủy hóa đơn"| P6_2
  NV -->|"Trạng thái giao hàng"| P4_4
  P4_4 -->|"Kết quả cập nhật trạng thái"| NV
  D6 -->|"Dữ liệu đơn hàng"| P4_4
  P4_4 -->|"Trạng thái, lịch sử đơn"| D6
  P4_3 -->|"Tồn kho hoàn lại"| D14
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

4.2 được kích hoạt bởi nhân viên, hoặc tự động từ 5.2, 5.3 khi đơn đang chờ duyệt được ghi nhận đã thanh toán. Hệ thống kiểm tra lại tồn kho: đủ mọi dòng thì trừ kho, đổi trạng thái đơn và yêu cầu 6.1 lập hóa đơn; thiếu bất kỳ dòng nào thì không thay đổi kho và đơn vẫn chờ duyệt. 4.3 chỉ ghi "Tồn kho hoàn lại" nếu đơn đang được đánh dấu đã trừ kho. 4.3 luôn gửi yêu cầu 6.2; chỉ đơn đã có hóa đơn mới bị đổi trạng thái hóa đơn. Khách chỉ hủy được đơn của mình khi đơn chờ duyệt hoặc đã duyệt. 4.4 khi ghi "đã giao" cũng đặt đơn là đã thanh toán. Duyệt, hủy, chuyển trạng thái được thực hiện trong giao dịch CSDL có khóa đơn hàng.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 4.1 | Yêu cầu xem đơn của tôi |
| 2 | 4.1 | E1 Khách hàng | Thông tin, trạng thái đơn hàng |
| 3 | E2 Nhân viên bán hàng | 4.1 | Tiêu chí tra cứu đơn |
| 4 | 4.1 | E2 Nhân viên bán hàng | Danh sách đơn hàng |
| 5 | D6 Đơn hàng | 4.1 | Dữ liệu đơn hàng |
| 6 | E2 Nhân viên bán hàng | 4.2 | Yêu cầu duyệt đơn |
| 7 | 4.2 | E2 Nhân viên bán hàng | Kết quả duyệt đơn |
| 8 | D6 Đơn hàng | 4.2 | Dữ liệu đơn hàng |
| 9 | 4.2 | D6 Đơn hàng | Trạng thái, lịch sử đơn |
| 10 | 4.2 | 6.1 | Yêu cầu lập hóa đơn |
| 11 | E1 Khách hàng | 4.3 | Yêu cầu hủy đơn của khách |
| 12 | 4.3 | E1 Khách hàng | Kết quả hủy đơn cho khách |
| 13 | E2 Nhân viên bán hàng | 4.3 | Yêu cầu hủy đơn của nhân viên |
| 14 | 4.3 | E2 Nhân viên bán hàng | Kết quả hủy đơn cho nhân viên |
| 15 | D6 Đơn hàng | 4.3 | Dữ liệu đơn hàng |
| 16 | 4.3 | D6 Đơn hàng | Trạng thái, lịch sử đơn |
| 17 | 4.3 | 6.2 | Yêu cầu hủy hóa đơn |
| 18 | 4.3 | D14 Kho hàng | Tồn kho hoàn lại |
| 19 | E2 Nhân viên bán hàng | 4.4 | Trạng thái giao hàng |
| 20 | 4.4 | E2 Nhân viên bán hàng | Kết quả cập nhật trạng thái |
| 21 | D6 Đơn hàng | 4.4 | Dữ liệu đơn hàng |
| 22 | 4.4 | D6 Đơn hàng | Trạng thái, lịch sử đơn |
| 23 | 5.2 | 4.2 | Yêu cầu duyệt tự động đơn đã thanh toán |
| 24 | 5.3 | 4.2 | Yêu cầu duyệt tự động đơn đã thanh toán |
| 25 | D14 Kho hàng | 4.2 | Số lượng tồn khi duyệt |
| 26 | 4.2 | D14 Kho hàng | Tồn kho đã trừ |

## 6.5. Phân rã tiến trình 5.0 – Thanh toán

```mermaid
flowchart LR
  P3_3("3.3<br/>Tạo đơn hàng"):::proc
  P5_1("5.1<br/>Khởi tạo thanh toán"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D7[["D7 | Thanh toán"]]:::store
  CTT["E4<br/>Cổng thanh toán<br/>(VNPay, MoMo)"]:::ent
  KH["E1<br/>Khách hàng"]:::ent
  P5_2("5.2<br/>Tiếp nhận kết quả<br/>từ cổng thanh toán"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P5_3("5.3<br/>Xác nhận chuyển khoản,<br/>hoàn tiền, tra cứu"):::proc
  P4_2("4.2<br/>Duyệt đơn hàng"):::proc
  P3_3 -->|"Yêu cầu khởi tạo thanh toán"| P5_1
  D6 -->|"Đơn cần thanh toán"| P5_1
  P5_1 -->|"Giao dịch, lịch sử thanh toán"| D7
  D7 -->|"Dữ liệu giao dịch"| P5_1
  P5_1 -->|"Trạng thái thanh toán của đơn"| D6
  P5_1 -->|"Yêu cầu thanh toán"| CTT
  P5_1 -->|"Hướng dẫn thanh toán"| KH
  CTT -->|"Kết quả giao dịch (return, IPN)"| P5_2
  P5_2 -->|"Phản hồi nhận IPN"| CTT
  D7 -->|"Dữ liệu giao dịch"| P5_2
  P5_2 -->|"Giao dịch, lịch sử thanh toán"| D7
  P5_2 -->|"Trạng thái thanh toán của đơn"| D6
  P5_2 -->|"Kết quả thanh toán"| KH
  NV -->|"Xác nhận chuyển khoản, yêu cầu hoàn tiền"| P5_3
  P5_3 -->|"Danh sách, trạng thái thanh toán"| NV
  D7 -->|"Dữ liệu giao dịch"| P5_3
  P5_3 -->|"Giao dịch, lịch sử thanh toán"| D7
  P5_3 -->|"Trạng thái thanh toán của đơn"| D6
  P5_2 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4_2
  P5_3 -->|"Yêu cầu duyệt tự động đơn đã thanh toán"| P4_2
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Hỗ trợ thanh toán khi nhận hàng (COD), chuyển khoản, VNPay, MoMo. Khi cổng báo thành công (5.2) hoặc nhân viên xác nhận đã nhận chuyển khoản (5.3), đơn đang chờ duyệt được **duyệt tự động** qua 4.2, nên vẫn trừ kho và lập hóa đơn theo cùng một quy trình. Nếu không đủ hàng, tiền vẫn được ghi nhận, đơn chờ duyệt kèm cảnh báo; nếu đơn đã hủy, hệ thống cảnh báo cần hoàn tiền. Giao dịch thất bại không đụng đến kho.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | 3.3 | 5.1 | Yêu cầu khởi tạo thanh toán |
| 2 | D6 Đơn hàng | 5.1 | Đơn cần thanh toán |
| 3 | 5.1 | D7 Thanh toán | Giao dịch, lịch sử thanh toán |
| 4 | D7 Thanh toán | 5.1 | Dữ liệu giao dịch |
| 5 | 5.1 | D6 Đơn hàng | Trạng thái thanh toán của đơn |
| 6 | 5.1 | E4 Cổng thanh toán (VNPay, MoMo) | Yêu cầu thanh toán |
| 7 | 5.1 | E1 Khách hàng | Hướng dẫn thanh toán |
| 8 | E4 Cổng thanh toán (VNPay, MoMo) | 5.2 | Kết quả giao dịch (return, IPN) |
| 9 | 5.2 | E4 Cổng thanh toán (VNPay, MoMo) | Phản hồi nhận IPN |
| 10 | D7 Thanh toán | 5.2 | Dữ liệu giao dịch |
| 11 | 5.2 | D7 Thanh toán | Giao dịch, lịch sử thanh toán |
| 12 | 5.2 | D6 Đơn hàng | Trạng thái thanh toán của đơn |
| 13 | 5.2 | E1 Khách hàng | Kết quả thanh toán |
| 14 | E2 Nhân viên bán hàng | 5.3 | Xác nhận chuyển khoản, yêu cầu hoàn tiền |
| 15 | 5.3 | E2 Nhân viên bán hàng | Danh sách, trạng thái thanh toán |
| 16 | D7 Thanh toán | 5.3 | Dữ liệu giao dịch |
| 17 | 5.3 | D7 Thanh toán | Giao dịch, lịch sử thanh toán |
| 18 | 5.3 | D6 Đơn hàng | Trạng thái thanh toán của đơn |
| 19 | 5.2 | 4.2 | Yêu cầu duyệt tự động đơn đã thanh toán |
| 20 | 5.3 | 4.2 | Yêu cầu duyệt tự động đơn đã thanh toán |

## 6.6. Phân rã tiến trình 6.0 – Quản lý hóa đơn

```mermaid
flowchart LR
  P4_2("4.2<br/>Duyệt đơn hàng"):::proc
  P6_1("6.1<br/>Lập hóa đơn"):::proc
  P4_3("4.3<br/>Hủy đơn hàng"):::proc
  P6_2("6.2<br/>Hủy hóa đơn"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  D1[["D1 | Người dùng"]]:::store
  D8[["D8 | Hóa đơn"]]:::store
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P6_3("6.3<br/>Xem hóa đơn<br/>theo thời gian"):::proc
  P6_4("6.4<br/>In hóa đơn"):::proc
  P4_2 -->|"Yêu cầu lập hóa đơn"| P6_1
  P4_3 -->|"Yêu cầu hủy hóa đơn"| P6_2
  D6 -->|"Chi tiết đơn được duyệt"| P6_1
  D1 -->|"Thông tin người mua, người duyệt"| P6_1
  P6_1 -->|"Hóa đơn mới"| D8
  D8 -->|"Hóa đơn của đơn bị hủy"| P6_2
  P6_2 -->|"Trạng thái hủy hóa đơn"| D8
  NV -->|"Khoảng thời gian cần xem"| P6_3
  P6_3 -->|"Danh sách hóa đơn"| NV
  D8 -->|"Dữ liệu hóa đơn"| P6_3
  NV -->|"Yêu cầu in hóa đơn"| P6_4
  P6_4 -->|"Hóa đơn bán hàng để in"| NV
  D8 -->|"Dữ liệu hóa đơn"| P6_4
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Hóa đơn được lập khi đơn được duyệt và lưu trong D8 dưới dạng bản chụp (người mua, dòng hàng, số tiền), nên xem và in không phụ thuộc dữ liệu đã đổi về sau. Hóa đơn không bị xóa; đơn bị hủy thì hóa đơn chuyển sang đã hủy. Nhân viên xem danh sách theo khoảng ngày lập, tìm theo số hóa đơn, mã đơn, tên hoặc điện thoại khách, và in hóa đơn.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | 4.2 | 6.1 | Yêu cầu lập hóa đơn |
| 2 | 4.3 | 6.2 | Yêu cầu hủy hóa đơn |
| 3 | D6 Đơn hàng | 6.1 | Chi tiết đơn được duyệt |
| 4 | D1 Người dùng | 6.1 | Thông tin người mua, người duyệt |
| 5 | 6.1 | D8 Hóa đơn | Hóa đơn mới |
| 6 | D8 Hóa đơn | 6.2 | Hóa đơn của đơn bị hủy |
| 7 | 6.2 | D8 Hóa đơn | Trạng thái hủy hóa đơn |
| 8 | E2 Nhân viên bán hàng | 6.3 | Khoảng thời gian cần xem |
| 9 | 6.3 | E2 Nhân viên bán hàng | Danh sách hóa đơn |
| 10 | D8 Hóa đơn | 6.3 | Dữ liệu hóa đơn |
| 11 | E2 Nhân viên bán hàng | 6.4 | Yêu cầu in hóa đơn |
| 12 | 6.4 | E2 Nhân viên bán hàng | Hóa đơn bán hàng để in |
| 13 | D8 Hóa đơn | 6.4 | Dữ liệu hóa đơn |

## 6.7. Phân rã tiến trình 7.0 – Thống kê, báo cáo bán hàng

```mermaid
flowchart LR
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  P7_1("7.1<br/>Báo cáo<br/>doanh thu"):::proc
  D6[["D6 | Đơn hàng"]]:::store
  P7_2("7.2<br/>Thống kê<br/>hàng bán chạy"):::proc
  P7_3("7.3<br/>Thống kê<br/>tồn kho"):::proc
  D14[["D14 | Kho hàng"]]:::store
  NV -->|"Kỳ báo cáo doanh thu"| P7_1
  P7_1 -->|"Báo cáo doanh thu"| NV
  D6 -->|"Đơn, dòng hàng trong kỳ"| P7_1
  NV -->|"Kỳ thống kê hàng bán"| P7_2
  P7_2 -->|"Thống kê hàng bán chạy"| NV
  D6 -->|"Đơn, dòng hàng trong kỳ"| P7_2
  NV -->|"Yêu cầu thống kê tồn kho"| P7_3
  P7_3 -->|"Thống kê tồn kho"| NV
  D14 -->|"Số liệu tồn kho"| P7_3
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Nhân viên chọn khoảng ngày (tối đa 5 năm), kể cả trọn một tháng hoặc một năm; khoảng đến 92 ngày được trình bày theo ngày, dài hơn theo tháng. Đơn được xếp vào kỳ theo **ngày đặt**. Doanh thu là tổng tiền các đơn đã duyệt và chưa bị hủy (`confirmed`, `processing`, `shipped`, `delivered`), lấy từ D6; số tiền đã thu được thống kê riêng. Thống kê hàng bán chạy tính trên các đơn không bị hủy.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E2 Nhân viên bán hàng | 7.1 | Kỳ báo cáo doanh thu |
| 2 | 7.1 | E2 Nhân viên bán hàng | Báo cáo doanh thu |
| 3 | D6 Đơn hàng | 7.1 | Đơn, dòng hàng trong kỳ |
| 4 | E2 Nhân viên bán hàng | 7.2 | Kỳ thống kê hàng bán |
| 5 | 7.2 | E2 Nhân viên bán hàng | Thống kê hàng bán chạy |
| 6 | D6 Đơn hàng | 7.2 | Đơn, dòng hàng trong kỳ |
| 7 | E2 Nhân viên bán hàng | 7.3 | Yêu cầu thống kê tồn kho |
| 8 | 7.3 | E2 Nhân viên bán hàng | Thống kê tồn kho |
| 9 | D14 Kho hàng | 7.3 | Số liệu tồn kho |

## 6.8. Phân rã tiến trình 8.0 – Chăm sóc khách hàng

```mermaid
flowchart LR
  KH["E1<br/>Khách hàng"]:::ent
  P8_1("8.1<br/>Quản lý đánh giá"):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  D3[["D3 | Hàng hóa"]]:::store
  D9[["D9 | Đánh giá"]]:::store
  P8_2("8.2<br/>Hỗ trợ trực tuyến"):::proc
  D10[["D10 | Hội thoại"]]:::store
  P8_3("8.3<br/>Quản lý thông báo"):::proc
  D11[["D11 | Thông báo"]]:::store
  KH -->|"Đánh giá của khách"| P8_1
  P8_1 -->|"Đánh giá sản phẩm hiển thị"| KH
  NV -->|"Yêu cầu duyệt, xóa đánh giá"| P8_1
  P8_1 -->|"Danh sách đánh giá"| NV
  D3 -->|"Thông tin sản phẩm liên quan"| P8_1
  D9 -->|"Dữ liệu đánh giá"| P8_1
  P8_1 -->|"Đánh giá cập nhật"| D9
  KH -->|"Tin nhắn cần hỗ trợ"| P8_2
  P8_2 -->|"Tin nhắn trả lời"| KH
  NV -->|"Nội dung trả lời"| P8_2
  P8_2 -->|"Danh sách hội thoại, tin nhắn"| NV
  D3 -->|"Thông tin sản phẩm liên quan"| P8_2
  D10 -->|"Lịch sử hội thoại"| P8_2
  P8_2 -->|"Hội thoại, tin nhắn mới"| D10
  KH -->|"Yêu cầu xem, đánh dấu đã đọc"| P8_3
  P8_3 -->|"Danh sách thông báo"| KH
  NV -->|"Nội dung thông báo cần gửi"| P8_3
  P8_3 -->|"Kết quả gửi thông báo"| NV
  D11 -->|"Dữ liệu thông báo"| P8_3
  P8_3 -->|"Thông báo cập nhật"| D11
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

Các chức năng bổ sung: đánh giá sản phẩm, trò chuyện trực tuyến (kể cả khách chưa đăng nhập) và thông báo trong ứng dụng.

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 8.1 | Đánh giá của khách |
| 2 | 8.1 | E1 Khách hàng | Đánh giá sản phẩm hiển thị |
| 3 | E2 Nhân viên bán hàng | 8.1 | Yêu cầu duyệt, xóa đánh giá |
| 4 | 8.1 | E2 Nhân viên bán hàng | Danh sách đánh giá |
| 5 | D3 Hàng hóa | 8.1 | Thông tin sản phẩm liên quan |
| 6 | D9 Đánh giá | 8.1 | Dữ liệu đánh giá |
| 7 | 8.1 | D9 Đánh giá | Đánh giá cập nhật |
| 8 | E1 Khách hàng | 8.2 | Tin nhắn cần hỗ trợ |
| 9 | 8.2 | E1 Khách hàng | Tin nhắn trả lời |
| 10 | E2 Nhân viên bán hàng | 8.2 | Nội dung trả lời |
| 11 | 8.2 | E2 Nhân viên bán hàng | Danh sách hội thoại, tin nhắn |
| 12 | D3 Hàng hóa | 8.2 | Thông tin sản phẩm liên quan |
| 13 | D10 Hội thoại | 8.2 | Lịch sử hội thoại |
| 14 | 8.2 | D10 Hội thoại | Hội thoại, tin nhắn mới |
| 15 | E1 Khách hàng | 8.3 | Yêu cầu xem, đánh dấu đã đọc |
| 16 | 8.3 | E1 Khách hàng | Danh sách thông báo |
| 17 | E2 Nhân viên bán hàng | 8.3 | Nội dung thông báo cần gửi |
| 18 | 8.3 | E2 Nhân viên bán hàng | Kết quả gửi thông báo |
| 19 | D11 Thông báo | 8.3 | Dữ liệu thông báo |
| 20 | 8.3 | D11 Thông báo | Thông báo cập nhật |
