# 11. Ưu điểm, nhược điểm, hướng phát triển

## 11.1. Ưu điểm

- Đáp ứng chuỗi nghiệp vụ mua hàng: tìm, lọc, đặt hàng, duyệt, hủy, hóa đơn, báo cáo.
- Tồn kho gắn với việc duyệt đơn: trừ khi duyệt, chỉ hoàn khi đơn đã bị trừ; đơn chưa duyệt không giữ hàng. Duyệt và hủy chạy trong giao dịch CSDL có khóa đơn hàng, tránh trừ hoặc hoàn kho hai lần.
- Hóa đơn được lưu trữ, hóa đơn hủy vẫn còn để tra cứu.
- Quản lý được biến thể theo dung tích, phù hợp bán nước hoa chiết và nguyên chai.
- Ba vai trò, kiểm tra quyền ở máy chủ; giao diện quản trị tách khỏi giao diện bán hàng.
- Dòng hàng của đơn lưu bản chụp tên và giá, đơn cũ không đổi khi sản phẩm đổi giá.
- Mật khẩu băm bằng bcrypt; có mã truy cập ngắn hạn và phiên làm mới thu hồi được; kiểm tra dữ liệu đầu vào; giới hạn tần suất gọi API.
- Tách lớp rõ (giao diện, API, truy cập dữ liệu), dễ bảo trì.
- Giao diện tiếng Việt, một tên cửa hàng thống nhất; tìm kiếm không phân biệt chữ hoa, chữ thường.
- Có thêm khuyến mãi, đánh giá, trò chuyện trực tuyến, nhiều phương thức thanh toán.

## 11.2. Nhược điểm và hạn chế

- Không giữ hàng cho đơn chờ duyệt: nhiều đơn có thể cùng đặt số hàng cuối cùng, đơn duyệt sau bị thiếu hàng.
- Đơn COD phải duyệt thủ công, bị chậm khi không có nhân viên.
- Khách đã trả tiền vẫn có thể gặp trường hợp hết hàng, khi đó phải xử lý hoặc hoàn tiền thủ công.
- Thanh toán trực tuyến thành công hoặc xác nhận chuyển khoản làm đơn **tự duyệt**, không qua bước nhân viên duyệt riêng (xem [mục 1.6](01-gioi-thieu.md#16-các-xử-lý-chính)).
- Ở chế độ giả lập VNPay, MoMo (chưa cấu hình khóa, không phải production), khách tự bấm xác nhận được đơn của mình, làm đơn tự duyệt và trừ kho dù chưa có tiền thật.
- Báo cáo xếp doanh thu theo ngày đặt đơn, không theo ngày thu tiền hay ngày lập hóa đơn, nên có thể lệch với danh sách hóa đơn cùng kỳ.
- CSDL mới ràng buộc tồn kho không âm và số lượng nhập lớn hơn 0; các quy tắc khác (ví dụ số sao 1–5) phụ thuộc mã ứng dụng.
- Mỗi phiếu nhập chỉ gồm một biến thể, chưa có chức năng in phiếu nhập; giá mua dùng để tính lãi là của lần nhập gần nhất, chưa tính giá vốn bình quân.
- Các bước ghi khi đặt hàng và một phần xử lý thanh toán chưa nằm chung một giao dịch CSDL; lỗi giữa chừng có thể làm lệch dữ liệu.
- Phí vận chuyển do phía giao diện gửi lên, máy chủ chưa tự tính.
- Máy chủ cho phép mọi nguồn gọi API (CORS), cần thu hẹp trước khi triển khai thật.
- Tìm kiếm chưa bỏ dấu tiếng Việt: gõ không dấu không khớp tên có dấu.
- Thanh toán VNPay, MoMo mới ở môi trường thử nghiệm; nhận kết quả tự động cần địa chỉ công khai. Hoàn tiền chỉ ghi nhận trạng thái, không gọi cổng thanh toán.
- Thông báo do nhân viên tạo thủ công; chưa gửi email tự động.
- Chưa liên kết đơn vị vận chuyển; chưa quản lý nhà cung cấp và phiếu nhập kho (thuộc hướng B của đề bài).
- Giá trị ở trang **Cài đặt** (tên cửa hàng, phí vận chuyển, ngưỡng miễn phí, bật tắt phương thức thanh toán, SEO) được lưu nhưng chưa được áp dụng; phí vận chuyển cố định 30.000 ₫ và thông tin trên hóa đơn đặt trong mã giao diện.
- Sổ địa chỉ chưa tự điền vào trang đặt hàng; trang đặt hàng ghi lỗi hydration của React (#418) trong bảng điều khiển trình duyệt, trang vẫn dùng được.
- Còn lỗi giao diện nhỏ: thẻ "Hoạt động" ở trang Thương hiệu chỉ đếm một phần danh sách; chân trang vẫn hiện liên kết đăng nhập khi đã đăng nhập.
- API `auth/make-admin` được mở công khai, chỉ bảo vệ bằng `ADMIN_SETUP_SECRET`; tệp cấu hình mẫu có sẵn một giá trị, phải đổi hoặc xóa khi triển khai thật.
- Phụ thuộc Cloudinary: thiếu cấu hình thì backend không khởi động.
- Kiểm thử tự động mới có cho nghiệp vụ bán hàng và phân quyền, phải chạy thủ công với CSDL dùng một lần.
- Chưa kiểm thử với cổng thanh toán thật, chưa in thử trên máy in giấy, chưa kiểm chứng phương án triển khai bằng Docker Compose.

## 11.3. Hướng phát triển

1. Đưa đặt hàng, thanh toán vào giao dịch CSDL; thêm ràng buộc tồn không âm.
2. Giữ hàng tạm có thời hạn cho đơn chờ duyệt hoặc đã thanh toán trực tuyến.
3. Tính phí vận chuyển ở máy chủ và liên kết đơn vị vận chuyển.
4. Thông báo, email tự động khi đơn đổi trạng thái.
5. Tìm kiếm không phân biệt dấu tiếng Việt, gợi ý khi gõ.
6. Bổ sung quản lý nhà cung cấp, nhập kho, thẻ kho.
7. Xuất hóa đơn, báo cáo ra PDF, Excel; tích hợp hóa đơn điện tử theo quy định.
8. Phân quyền chi tiết theo từng chức năng, nhật ký thao tác.
9. Đăng ký tài khoản thanh toán chính thức, sao lưu tự động, giám sát hệ thống.
10. Mở rộng kiểm thử tự động và chạy tự động khi cập nhật mã.
