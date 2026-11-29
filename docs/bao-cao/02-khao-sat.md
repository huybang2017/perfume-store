# 2. Khảo sát

> **LƯU Ý – KHẢO SÁT GIẢ ĐỊNH.** Toàn bộ mục này mô tả một **cửa hàng giả định** do nhóm đặt ra để phân tích. Chưa có cuộc khảo sát, phỏng vấn hay số liệu thực tế nào. Trước khi nộp, nhóm phải chọn một trong hai cách: (a) xác nhận dùng giả định và **giữ nguyên lưu ý này** trong báo cáo; hoặc (b) khảo sát một cửa hàng thật rồi thay nội dung bên dưới.

## 2.1. Đối tượng khảo sát (giả định)

| Mục | Nội dung |
|---|---|
| Đơn vị | Một cửa hàng nhỏ bán nước hoa chai nguyên và chiết (giả định, chưa đặt tên) |
| Địa chỉ, người liên hệ | [bỏ trống nếu giữ giả định] |
| Bộ phận | Chủ cửa hàng (quản trị), nhân viên bán hàng, khách mua |
| Kênh bán hiện tại (giả định) | Bán tại chỗ và nhận đơn qua tin nhắn mạng xã hội |

## 2.2. Phương pháp

Vì đây là giả định, nhóm chỉ nêu phương pháp **dự kiến áp dụng** nếu khảo sát thật: phỏng vấn chủ cửa hàng và nhân viên, quan sát quy trình bán hàng, thu thập mẫu biểu (sổ bán hàng, hóa đơn, bảng tồn kho), tham khảo website bán nước hoa khác.

| STT | Câu hỏi dự kiến | Trả lời giả định |
|---|---|---|
| 1 | Đơn hàng được nhận và ghi lại thế nào? | Nhận qua tin nhắn, nhân viên chép vào bảng tính |
| 2 | Làm sao biết còn hàng? | Kiểm kệ hoặc xem bảng tính, có lúc chưa cập nhật |
| 3 | Khi khách hủy đơn thì làm gì? | Sửa tay số lượng trong bảng tính |
| 4 | Hóa đơn được lập và lưu ra sao? | Viết tay hoặc soạn riêng từng đơn, lưu rời rạc |
| 5 | Doanh thu được tổng hợp thế nào? | Cộng thủ công cuối kỳ |
| 6 | Ai được sửa giá, sửa tồn kho? | Dùng chung tệp, không phân quyền |

## 2.3. Quy trình hiện tại (giả định)

```mermaid
flowchart TD
  A["Khách nhắn tin hỏi hàng"] --> B["Nhân viên kiểm tra kệ hoặc bảng tính"]
  B --> C{"Còn hàng?"}
  C -- "Không" --> D["Báo hết hàng"]
  C -- "Có" --> E["Báo giá, ghi đơn thủ công"]
  E --> F["Thu tiền hoặc giao thu hộ"]
  F --> G["Viết hóa đơn, đóng gói, giao hàng"]
  G --> H["Sửa tay số tồn trong bảng tính"]
  H --> I["Cuối kỳ cộng doanh thu thủ công"]
```

## 2.4. Hạn chế của quy trình hiện tại (theo giả định)

- Đơn dễ bị sót hoặc ghi trùng khi nhiều khách nhắn cùng lúc.
- Số tồn chậm cập nhật, có thể nhận đơn khi đã hết hàng.
- Khách không tự xem được giá và số lượng theo dung tích.
- Hóa đơn khó tìm lại theo ngày.
- Báo cáo tốn công, dễ sai.
- Không kiểm soát được ai sửa dữ liệu.

## 2.5. Biểu mẫu liên quan (đề xuất)

| Biểu mẫu | Thông tin chính |
|---|---|
| Đơn đặt hàng | Mã đơn, ngày, người nhận, điện thoại, địa chỉ, các dòng hàng, giảm giá, phí giao, tổng tiền, phương thức thanh toán |
| Hóa đơn bán hàng | Số hóa đơn, ngày lập, thông tin cửa hàng, người mua, các dòng hàng, tổng tiền, trạng thái, người lập |
| Báo cáo bán hàng | Kỳ báo cáo, số đơn, doanh thu, hàng bán chạy |
| Bảng tồn kho | Mã hàng, tên, dung tích, số lượng tồn |

[Chèn ảnh mẫu biểu thu thập được nếu khảo sát thật.]

## 2.6. Yêu cầu rút ra

**Yêu cầu chức năng:** như [mục 1.3](01-gioi-thieu.md#13-chức-năng); trong đó bắt buộc theo hướng A của đề bài:

| Người dùng | Yêu cầu của đề bài | Tiến trình |
|---|---|---|
| Người mua hàng | Xem thông tin hàng hóa, số lượng | 2.1 |
| Người mua hàng | Tìm kiếm; lọc theo giá bán, tên | 2.1 |
| Người mua hàng | Thực hiện mua hàng | 3.0, 5.0 |
| Nhân viên bán hàng | Duyệt, hủy đơn (duyệt giảm kho, hủy trả kho) | 4.2, 4.3 |
| Nhân viên bán hàng | In, lưu trữ hóa đơn; xem theo thời gian tùy chọn | 6.0 |
| Nhân viên bán hàng | Thống kê, báo cáo bán hàng | 7.0 |
| Nhân viên bán hàng | Thêm, sửa, xóa sản phẩm | 2.2 |
| Quản trị viên | Giao diện tách biệt; thêm, xóa, sửa, phân quyền người dùng | 1.3 |

**Yêu cầu phi chức năng:** mật khẩu được băm; kiểm tra quyền ở máy chủ cho các chức năng quản lý; giao diện web tiếng Việt, dùng được trên trình duyệt phổ biến; dữ liệu lưu trên hệ quản trị CSDL quan hệ; cài đặt được trên một máy tính cá nhân để trình diễn.
