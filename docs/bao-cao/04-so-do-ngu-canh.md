# 4. Sơ đồ ngữ cảnh

Sơ đồ ngữ cảnh xem toàn bộ hệ thống là một tiến trình duy nhất (số 0), trao đổi dữ liệu với bốn tác nhân ngoài. Không vẽ kho dữ liệu ở mức này.

## Quy ước ký hiệu

| Thành phần | Hình trong sơ đồ | Mã |
|---|---|---|
| Tác nhân ngoài | Chữ nhật, nền vàng | E1–E4 |
| Tiến trình (xử lý) | Chữ nhật bo góc, nền xanh (sơ đồ ngữ cảnh dùng hình tròn) | 0; 1.0–8.0; x.y |
| Kho dữ liệu | Hộp có hai vạch dọc, nền trắng. Mermaid không có hình chữ nhật hở cạnh, nên hộp này thay cho ký hiệu kho chuẩn; khi vẽ lại bằng draw.io hãy dùng hình "Data store" | D1–D14 |
| Dòng dữ liệu | Mũi tên có tên. Nhiều dòng cùng nguồn, cùng đích được gộp trên một mũi tên, mỗi dòng một hàng chữ | |

Quy tắc áp dụng: mọi dòng dữ liệu có ít nhất một đầu là tiến trình (không nối trực tiếp tác nhân với kho, tác nhân với tác nhân, kho với kho); mỗi tiến trình có cả dòng vào và dòng ra; mức dưới giữ nguyên tên và chiều mọi dòng đi qua biên của tiến trình mức trên (cân bằng mức).

## Tác nhân ngoài

| Mã | Tác nhân | Vai trò |
|---|---|---|
| E1 | Khách hàng | Xem, tìm, lọc hàng; mua hàng; theo dõi, hủy đơn; đánh giá, trò chuyện. Gồm cả khách chưa đăng nhập đối với việc xem hàng và gửi tin nhắn |
| E2 | Nhân viên bán hàng (`staff`) | Quản lý hàng hóa; xem khuyến mãi, khách hàng; duyệt, hủy đơn; thanh toán; hóa đơn; báo cáo; chăm sóc khách |
| E3 | Quản trị viên (`admin`) | Người dùng, phân quyền, cấu hình; khuyến mãi, thương hiệu. `admin` cũng vào được khu bán hàng; khi đó đóng vai E2 |
| E4 | Cổng thanh toán VNPay, MoMo | Nhận yêu cầu thanh toán, trả kết quả giao dịch (môi trường thử nghiệm/sandbox) |

## Sơ đồ

```mermaid
flowchart TB
  KH["E1<br/>Khách hàng"]:::ent
  P0(("0<br/>Hệ thống bán<br/>nước hoa trực tuyến")):::proc
  NV["E2<br/>Nhân viên bán hàng"]:::ent
  QT["E3<br/>Quản trị viên"]:::ent
  CTT["E4<br/>Cổng thanh toán<br/>(VNPay, MoMo)"]:::ent
  KH -->|"Thông tin đăng ký, đăng nhập<br/>Thông tin hồ sơ, địa chỉ, mật khẩu<br/>Từ khóa, tiêu chí lọc<br/>Yêu cầu cập nhật giỏ hàng, mua lại<br/>Thông tin đặt hàng<br/>Yêu cầu xem đơn của tôi<br/>Yêu cầu hủy đơn của khách<br/>Đánh giá của khách<br/>Tin nhắn cần hỗ trợ<br/>Yêu cầu xem, đánh dấu đã đọc"| P0
  P0 -->|"Kết quả xác thực khách hàng<br/>Hồ sơ, địa chỉ đã lưu<br/>Thông tin hàng hóa, số lượng tồn<br/>Thông tin giỏ hàng<br/>Thông báo lỗi đặt hàng<br/>Xác nhận đặt hàng<br/>Thông tin, trạng thái đơn hàng<br/>Kết quả hủy đơn cho khách<br/>Hướng dẫn thanh toán<br/>Kết quả thanh toán<br/>Đánh giá sản phẩm hiển thị<br/>Tin nhắn trả lời<br/>Danh sách thông báo"| KH
  NV -->|"Thông tin đăng nhập nhân viên<br/>Yêu cầu xem khách hàng<br/>Hàng hóa cần thêm, sửa, xóa<br/>Yêu cầu xem khuyến mãi<br/>Tiêu chí tra cứu đơn<br/>Yêu cầu duyệt đơn<br/>Yêu cầu hủy đơn của nhân viên<br/>Trạng thái giao hàng<br/>Xác nhận chuyển khoản, yêu cầu hoàn tiền<br/>Khoảng thời gian cần xem<br/>Yêu cầu in hóa đơn<br/>Kỳ báo cáo doanh thu<br/>Kỳ thống kê hàng bán<br/>Yêu cầu thống kê tồn kho<br/>Yêu cầu duyệt, xóa đánh giá<br/>Nội dung trả lời<br/>Nội dung thông báo cần gửi<br/>Thông tin nhà cung cấp<br/>Phiếu nhập hàng, số lượng kiểm kê"| P0
  P0 -->|"Kết quả đăng nhập nhân viên<br/>Danh sách khách hàng<br/>Danh sách hàng hóa, tồn kho<br/>Danh sách khuyến mãi<br/>Danh sách đơn hàng<br/>Kết quả duyệt đơn<br/>Kết quả hủy đơn cho nhân viên<br/>Kết quả cập nhật trạng thái<br/>Danh sách, trạng thái thanh toán<br/>Danh sách hóa đơn<br/>Hóa đơn bán hàng để in<br/>Báo cáo doanh thu<br/>Thống kê hàng bán chạy<br/>Thống kê tồn kho<br/>Danh sách đánh giá<br/>Danh sách hội thoại, tin nhắn<br/>Kết quả gửi thông báo<br/>Danh sách nhà cung cấp<br/>Tồn kho, giá mua, lịch sử nhập"| NV
  QT -->|"Thông tin đăng nhập quản trị<br/>Yêu cầu quản lý người dùng, phân quyền<br/>Thông tin cấu hình<br/>Thương hiệu cần thêm, xóa; danh mục cần xóa<br/>Thông tin khuyến mãi cần cập nhật"| P0
  P0 -->|"Kết quả đăng nhập quản trị<br/>Danh sách người dùng, vai trò<br/>Cấu hình hiện hành<br/>Kết quả quản trị thương hiệu, danh mục<br/>Kết quả cập nhật khuyến mãi"| QT
  P0 -->|"Yêu cầu thanh toán<br/>Phản hồi nhận IPN"| CTT
  CTT -->|"Kết quả giao dịch (return, IPN)"| P0
  classDef ent fill:#fff2cc,stroke:#7f6000,stroke-width:2px,color:#000
  classDef proc fill:#deebf7,stroke:#1f4e79,color:#000
  classDef store fill:#ffffff,stroke:#385723,color:#000
```

## Bảng dòng dữ liệu

| STT | Nguồn | Đích | Dòng dữ liệu |
|---|---|---|---|
| 1 | E1 Khách hàng | 0 Hệ thống | Thông tin đăng ký, đăng nhập |
| 2 | 0 Hệ thống | E1 Khách hàng | Kết quả xác thực khách hàng |
| 3 | E2 Nhân viên bán hàng | 0 Hệ thống | Thông tin đăng nhập nhân viên |
| 4 | 0 Hệ thống | E2 Nhân viên bán hàng | Kết quả đăng nhập nhân viên |
| 5 | E3 Quản trị viên | 0 Hệ thống | Thông tin đăng nhập quản trị |
| 6 | 0 Hệ thống | E3 Quản trị viên | Kết quả đăng nhập quản trị |
| 7 | E1 Khách hàng | 0 Hệ thống | Thông tin hồ sơ, địa chỉ, mật khẩu |
| 8 | 0 Hệ thống | E1 Khách hàng | Hồ sơ, địa chỉ đã lưu |
| 9 | E3 Quản trị viên | 0 Hệ thống | Yêu cầu quản lý người dùng, phân quyền |
| 10 | 0 Hệ thống | E3 Quản trị viên | Danh sách người dùng, vai trò |
| 11 | E3 Quản trị viên | 0 Hệ thống | Thông tin cấu hình |
| 12 | 0 Hệ thống | E3 Quản trị viên | Cấu hình hiện hành |
| 13 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu xem khách hàng |
| 14 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách khách hàng |
| 15 | E1 Khách hàng | 0 Hệ thống | Từ khóa, tiêu chí lọc |
| 16 | 0 Hệ thống | E1 Khách hàng | Thông tin hàng hóa, số lượng tồn |
| 17 | E2 Nhân viên bán hàng | 0 Hệ thống | Hàng hóa cần thêm, sửa, xóa |
| 18 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách hàng hóa, tồn kho |
| 19 | E3 Quản trị viên | 0 Hệ thống | Thương hiệu cần thêm, xóa; danh mục cần xóa |
| 20 | 0 Hệ thống | E3 Quản trị viên | Kết quả quản trị thương hiệu, danh mục |
| 21 | E3 Quản trị viên | 0 Hệ thống | Thông tin khuyến mãi cần cập nhật |
| 22 | 0 Hệ thống | E3 Quản trị viên | Kết quả cập nhật khuyến mãi |
| 23 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu xem khuyến mãi |
| 24 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách khuyến mãi |
| 25 | E1 Khách hàng | 0 Hệ thống | Yêu cầu cập nhật giỏ hàng, mua lại |
| 26 | 0 Hệ thống | E1 Khách hàng | Thông tin giỏ hàng |
| 27 | E1 Khách hàng | 0 Hệ thống | Thông tin đặt hàng |
| 28 | 0 Hệ thống | E1 Khách hàng | Thông báo lỗi đặt hàng |
| 29 | 0 Hệ thống | E1 Khách hàng | Xác nhận đặt hàng |
| 30 | E1 Khách hàng | 0 Hệ thống | Yêu cầu xem đơn của tôi |
| 31 | 0 Hệ thống | E1 Khách hàng | Thông tin, trạng thái đơn hàng |
| 32 | E2 Nhân viên bán hàng | 0 Hệ thống | Tiêu chí tra cứu đơn |
| 33 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách đơn hàng |
| 34 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu duyệt đơn |
| 35 | 0 Hệ thống | E2 Nhân viên bán hàng | Kết quả duyệt đơn |
| 36 | E1 Khách hàng | 0 Hệ thống | Yêu cầu hủy đơn của khách |
| 37 | 0 Hệ thống | E1 Khách hàng | Kết quả hủy đơn cho khách |
| 38 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu hủy đơn của nhân viên |
| 39 | 0 Hệ thống | E2 Nhân viên bán hàng | Kết quả hủy đơn cho nhân viên |
| 40 | E2 Nhân viên bán hàng | 0 Hệ thống | Trạng thái giao hàng |
| 41 | 0 Hệ thống | E2 Nhân viên bán hàng | Kết quả cập nhật trạng thái |
| 42 | 0 Hệ thống | E4 Cổng thanh toán (VNPay, MoMo) | Yêu cầu thanh toán |
| 43 | 0 Hệ thống | E1 Khách hàng | Hướng dẫn thanh toán |
| 44 | E4 Cổng thanh toán (VNPay, MoMo) | 0 Hệ thống | Kết quả giao dịch (return, IPN) |
| 45 | 0 Hệ thống | E4 Cổng thanh toán (VNPay, MoMo) | Phản hồi nhận IPN |
| 46 | 0 Hệ thống | E1 Khách hàng | Kết quả thanh toán |
| 47 | E2 Nhân viên bán hàng | 0 Hệ thống | Xác nhận chuyển khoản, yêu cầu hoàn tiền |
| 48 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách, trạng thái thanh toán |
| 49 | E2 Nhân viên bán hàng | 0 Hệ thống | Khoảng thời gian cần xem |
| 50 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách hóa đơn |
| 51 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu in hóa đơn |
| 52 | 0 Hệ thống | E2 Nhân viên bán hàng | Hóa đơn bán hàng để in |
| 53 | E2 Nhân viên bán hàng | 0 Hệ thống | Kỳ báo cáo doanh thu |
| 54 | 0 Hệ thống | E2 Nhân viên bán hàng | Báo cáo doanh thu |
| 55 | E2 Nhân viên bán hàng | 0 Hệ thống | Kỳ thống kê hàng bán |
| 56 | 0 Hệ thống | E2 Nhân viên bán hàng | Thống kê hàng bán chạy |
| 57 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu thống kê tồn kho |
| 58 | 0 Hệ thống | E2 Nhân viên bán hàng | Thống kê tồn kho |
| 59 | E1 Khách hàng | 0 Hệ thống | Đánh giá của khách |
| 60 | 0 Hệ thống | E1 Khách hàng | Đánh giá sản phẩm hiển thị |
| 61 | E2 Nhân viên bán hàng | 0 Hệ thống | Yêu cầu duyệt, xóa đánh giá |
| 62 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách đánh giá |
| 63 | E1 Khách hàng | 0 Hệ thống | Tin nhắn cần hỗ trợ |
| 64 | 0 Hệ thống | E1 Khách hàng | Tin nhắn trả lời |
| 65 | E2 Nhân viên bán hàng | 0 Hệ thống | Nội dung trả lời |
| 66 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách hội thoại, tin nhắn |
| 67 | E1 Khách hàng | 0 Hệ thống | Yêu cầu xem, đánh dấu đã đọc |
| 68 | 0 Hệ thống | E1 Khách hàng | Danh sách thông báo |
| 69 | E2 Nhân viên bán hàng | 0 Hệ thống | Nội dung thông báo cần gửi |
| 70 | 0 Hệ thống | E2 Nhân viên bán hàng | Kết quả gửi thông báo |
| 71 | E2 Nhân viên bán hàng | 0 Hệ thống | Thông tin nhà cung cấp |
| 72 | E2 Nhân viên bán hàng | 0 Hệ thống | Phiếu nhập hàng, số lượng kiểm kê |
| 73 | 0 Hệ thống | E2 Nhân viên bán hàng | Danh sách nhà cung cấp |
| 74 | 0 Hệ thống | E2 Nhân viên bán hàng | Tồn kho, giá mua, lịch sử nhập |
