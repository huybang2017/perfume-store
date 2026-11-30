# Phụ lục. Kết quả kiểm thử theo yêu cầu đề bài

Kiểm thử ngày 30/11/2026 trên máy cá nhân (Windows 11, Node.js 24): backend và frontend bản build, PostgreSQL 16 trong container dùng một lần, dữ liệu nạp từ `database/perfume_store.sql`. Thao tác được thực hiện trên giao diện bằng trình duyệt Microsoft Edge điều khiển tự động (Playwright, chế độ không hiện cửa sổ); kết quả được đối chiếu bằng truy vấn CSDL. **Đạt** nghĩa là đúng yêu cầu trong phạm vi đã thử.

## Người mua hàng

| STT | Yêu cầu | Cách thử | Kết quả |
|---|---|---|---|
| 1 | Xem thông tin hàng hóa | Mở trang cửa hàng và trang chi tiết | Đạt |
| 2 | Xem số lượng | Chọn dung tích 5ml của Dior Sauvage EDP: hiện "Còn 43 sản phẩm", đúng với CSDL | Đạt |
| 3 | Tìm kiếm hàng hóa | "dior" ra 3 kết quả, "SAUVAGE" ra 1, từ khóa vô nghĩa báo không tìm thấy | Đạt (sau khi sửa) |
| 4 | Lọc theo giá bán | Khoảng 1.000.000 – 2.000.000 ₫ ra 4 sản phẩm; giá tối thiểu lớn hơn tối đa thì báo lỗi | Đạt (sau khi sửa) |
| 5 | Lọc theo tên | "versace" kết hợp khoảng giá trên ra 1 sản phẩm | Đạt |
| 6 | Mua hàng, thanh toán khi nhận | Thêm giỏ, nhập địa chỉ, đặt hàng; đơn chờ duyệt, tồn kho chưa đổi | Đạt |
| 7 | Mua hàng, chuyển khoản | Đặt hàng, hiện thông tin chuyển khoản | Đạt |
| 8 | Mua hàng, VNPay giả lập | Xác nhận demo: đơn tự duyệt, trừ kho, có hóa đơn | Đạt (chỉ chế độ giả lập) |
| 9 | Theo dõi, hủy đơn, mua lại | Xem danh sách, chi tiết; hủy đơn chờ duyệt; mua lại đơn đã giao | Đạt |
| 10 | Đăng ký | Tạo tài khoản mới, nhận vai trò khách hàng | Đạt |

## Nhân viên bán hàng

| STT | Yêu cầu | Cách thử | Kết quả |
|---|---|---|---|
| 11 | Duyệt đơn hàng | Duyệt một đơn và duyệt hàng loạt các đơn chờ | Đạt |
| 12 | Duyệt thì tồn kho giảm | Tồn ba biến thể 43, 8, 25 giảm còn 42, 7, 23 đúng theo số lượng đặt | Đạt |
| 13 | Thiếu tồn thì không duyệt | Đặt tồn một biến thể về 0 trong CSDL tạm rồi duyệt: bị từ chối, nêu tên hàng thiếu, không lập hóa đơn | Đạt |
| 14 | Hủy đơn hàng | Hủy đơn đã duyệt | Đạt |
| 15 | Hủy thì hàng được trả lại | Tồn trở lại 43, 8, 25; hóa đơn chuyển sang đã hủy | Đạt |
| 16 | In hóa đơn bán hàng | Nút **In hóa đơn** gọi lệnh in của trình duyệt; xuất PDF kiểu in ra một trang A4, không lẫn menu | Đạt (sau khi sửa địa chỉ lặp). **Chưa** thử hộp thoại in và máy in giấy |
| 17 | Lưu trữ hóa đơn | Hóa đơn lưu trong CSDL, hóa đơn hủy vẫn xem được | Đạt |
| 18 | Xem hóa đơn trong thời gian tùy chọn | Từ 01/09 đến 30/09/2026 ra 2 hóa đơn, khớp CSDL; kỳ nhanh hôm nay, tháng này, tháng trước | Đạt |
| 19 | Thống kê, báo cáo bán hàng | Theo tháng, theo năm, khoảng tùy chọn; doanh thu 44.265.000 ₫ và 24 đơn khớp CSDL tại lúc thử | Đạt |
| 20 | Thêm sản phẩm | Thêm sản phẩm hai biến thể | Đạt |
| 21 | Sửa sản phẩm | Đổi tên và tồn kho | Đạt |
| 22 | Xóa sản phẩm | Sản phẩm chưa có đơn bị xóa; sản phẩm đã có đơn được lưu trữ | Đạt |
| 23 | Xác nhận chuyển khoản | Xác nhận: đơn tự duyệt, hóa đơn ghi người xác nhận | Đạt |

## Quản trị viên

| STT | Yêu cầu | Cách thử | Kết quả |
|---|---|---|---|
| 24 | Giao diện quản trị tách biệt | Khu `/admin` có menu riêng; nhân viên, khách hàng bị chuyển ra khi mở địa chỉ quản trị | Đạt |
| 25 | Thêm người dùng | Tạo tài khoản mới | Đạt |
| 26 | Sửa người dùng | Đổi họ tên | Đạt |
| 27 | Phân quyền | Đổi vai trò khách hàng thành nhân viên | Đạt |
| 28 | Khóa, mở khóa | Tài khoản bị khóa không đăng nhập được; mở khóa | Đạt |
| 29 | Xóa người dùng | Tài khoản chưa có dữ liệu bị xóa; tài khoản có lịch sử bị vô hiệu hóa | Đạt |

## Kiểm thử tự động và build

| Hạng mục | Kết quả |
|---|---|
| Build backend, build frontend | Đạt (frontend còn một cảnh báo lint có từ trước) |
| Nghiệp vụ bán hàng (`test/sales-staff.e2e-spec.ts`, PostgreSQL thật) | 26/26 đạt |
| Phân quyền và quản lý người dùng (`scripts/test-user-roles.mjs`, API thật) | 83/83 đạt |

## Lỗi phát hiện khi kiểm thử và đã sửa

| STT | Lỗi |
|---|---|
| 1 | `GET /products/stats` trả lỗi 500, bốn thẻ số liệu sản phẩm để trống |
| 2 | Tìm kiếm phân biệt chữ hoa, chữ thường ("dior" không ra kết quả) |
| 3 | Lọc theo giá chỉ nhận sản phẩm có **mọi** dung tích nằm trong khoảng nên thường ra rỗng; sắp xếp bán chạy kèm lọc tồn kho thiếu liên kết bảng |
| 4 | API đơn hàng trả nhãn tiếng Anh thay cho mã, giao diện so sánh mã nên sai |
| 5 | Hóa đơn in lặp địa chỉ giao hàng |
| 6 | Thẻ "Tổng khách hàng" đếm cả nhân viên và quản trị viên |
| 7 | API dừng hẳn khi PostgreSQL ngắt kết nối |
| 8 | Giao diện lẫn tiếng Anh, còn nội dung cửa hàng quần áo và nhiều tên cửa hàng; trang biến thể có cột màu, kích thước |

## Chưa kiểm thử

- Cổng VNPay, MoMo sandbox thật và việc nhận kết quả (IPN).
- In ra giấy bằng máy in thật; trình duyệt khác Edge; màn hình điện thoại.
- Tải ảnh lên (cần tài khoản Cloudinary thật); gửi email.
- Gửi tin nhắn trò chuyện, gửi đánh giá, tạo thông báo, sửa mã giảm giá, danh mục, thương hiệu trên giao diện; đổi mật khẩu, sửa hồ sơ và sổ địa chỉ trên giao diện (các màn hình đã mở được).
- Cài đặt trên máy hoàn toàn mới; PostgreSQL cài trực tiếp; triển khai bằng Docker Compose.
