# 11. Ưu điểm, nhược điểm, hướng phát triển

> **Cần đối chiếu:** nhược điểm được ghi theo mã nguồn tại thời điểm viết và có thể đã được sửa. Xem [checklist](99-checklist-doi-chieu.md).

## 11.1. Ưu điểm

- Đáp ứng chuỗi nghiệp vụ mua hàng: tìm, lọc, đặt hàng, duyệt, hủy, hóa đơn, báo cáo.
- Tồn kho gắn với việc duyệt đơn: trừ khi duyệt, chỉ hoàn khi đơn đã bị trừ; đơn chưa duyệt không giữ hàng. Duyệt và hủy chạy trong giao dịch CSDL có khóa đơn hàng, tránh trừ hoặc hoàn kho hai lần.
- Hóa đơn được lưu trữ, hóa đơn hủy vẫn còn để tra cứu.
- Quản lý được biến thể theo dung tích, phù hợp bán nước hoa chiết và nguyên chai.
- Ba vai trò, kiểm tra quyền ở máy chủ; giao diện quản trị tách khỏi giao diện bán hàng.
- Dòng hàng của đơn lưu bản chụp tên và giá, đơn cũ không đổi khi sản phẩm đổi giá.
- Mật khẩu băm bằng bcrypt; có mã truy cập ngắn hạn và phiên làm mới thu hồi được; kiểm tra dữ liệu đầu vào; giới hạn tần suất gọi API.
- Tách lớp rõ (giao diện, API, truy cập dữ liệu), dễ bảo trì.
- Có thêm khuyến mãi, đánh giá, trò chuyện trực tuyến, nhiều phương thức thanh toán.

## 11.2. Nhược điểm và hạn chế

- Không giữ hàng cho đơn chờ duyệt: nhiều đơn có thể cùng đặt số hàng cuối cùng, đơn duyệt sau bị thiếu hàng.
- Đơn COD phải duyệt thủ công, bị chậm khi không có nhân viên.
- Khách đã trả tiền vẫn có thể gặp trường hợp hết hàng, khi đó phải xử lý hoặc hoàn tiền thủ công.
- Báo cáo xếp doanh thu theo ngày đặt đơn, không theo ngày thu tiền hay ngày lập hóa đơn, nên có thể lệch với danh sách hóa đơn cùng kỳ.
- CSDL có khóa ngoại nhưng chưa có ràng buộc kiểm tra (tồn kho không âm, số sao 1–5); các quy tắc này phụ thuộc mã ứng dụng.
- Các bước ghi khi đặt hàng và một phần xử lý thanh toán chưa nằm chung một giao dịch CSDL; lỗi giữa chừng có thể làm lệch dữ liệu.
- Phí vận chuyển do phía giao diện gửi lên, máy chủ chưa tự tính.
- Máy chủ cho phép mọi nguồn gọi API (CORS), cần thu hẹp trước khi triển khai thật.
- Tìm kiếm hàng dùng so khớp `LIKE`, trong PostgreSQL phân biệt chữ hoa, chữ thường và không bỏ dấu tiếng Việt.
- Thanh toán VNPay, MoMo mới ở môi trường thử nghiệm; nhận kết quả tự động cần địa chỉ công khai. Hoàn tiền chỉ ghi nhận trạng thái, không gọi cổng thanh toán.
- Thông báo do nhân viên tạo thủ công; chưa gửi email tự động.
- Chưa liên kết đơn vị vận chuyển; chưa quản lý nhà cung cấp và phiếu nhập kho (thuộc hướng B của đề bài).
- Phụ thuộc Cloudinary: thiếu cấu hình thì backend không khởi động.
- Kiểm thử tự động mới có cho nghiệp vụ bán hàng và phân quyền, phải chạy thủ công với CSDL dùng một lần.

## 11.3. Hướng phát triển

1. Đưa đặt hàng, thanh toán vào giao dịch CSDL; thêm ràng buộc tồn không âm.
2. Giữ hàng tạm có thời hạn cho đơn chờ duyệt hoặc đã thanh toán trực tuyến.
3. Tính phí vận chuyển ở máy chủ và liên kết đơn vị vận chuyển.
4. Thông báo, email tự động khi đơn đổi trạng thái.
5. Tìm kiếm không phân biệt hoa thường, dấu.
6. Bổ sung quản lý nhà cung cấp, nhập kho, thẻ kho.
7. Xuất hóa đơn, báo cáo ra PDF, Excel; tích hợp hóa đơn điện tử theo quy định.
8. Phân quyền chi tiết theo từng chức năng, nhật ký thao tác.
9. Đăng ký tài khoản thanh toán chính thức, sao lưu tự động, giám sát hệ thống.
10. Mở rộng kiểm thử tự động và chạy tự động khi cập nhật mã.
