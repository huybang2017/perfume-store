# 1. Giới thiệu hệ thống thông tin

## 1.1. Mô tả công việc của hệ thống

Hệ thống phục vụ một cửa hàng bán nước hoa theo hai dạng: chai nguyên (full size) và chiết nhỏ. Mỗi sản phẩm có thể có nhiều **biến thể** theo dung tích, mỗi biến thể có mã hàng, giá và số lượng tồn riêng.

Khách hàng xem, tìm, lọc hàng trên website, bỏ hàng vào giỏ và đặt đơn. Đơn mới ở trạng thái **chờ duyệt**. Nhân viên bán hàng kiểm tra rồi duyệt hoặc hủy đơn; đơn đã được ghi nhận thanh toán trực tuyến hoặc chuyển khoản được duyệt tự động. Khi duyệt, hệ thống trừ tồn kho và lập hóa đơn lưu trong cơ sở dữ liệu. Khi hủy một đơn đã trừ kho, hệ thống trả hàng về kho và đánh dấu hủy hóa đơn. Quản trị viên quản lý người dùng, vai trò và cấu hình hệ thống trên giao diện riêng; có thể tạo vai trò nhân viên và tick từng quyền. Hàng được nhập từ nhà cung cấp vào kho hàng: kho là nơi duy nhất lưu số lượng tồn và giá mua gần nhất. Giá bán của mỗi biến thể được nhập tay (kèm dòng ghi chú lãi hoặc lỗ so với giá mua) hoặc tính bằng giá mua cộng phần trăm lãi.

## 1.2. Người sử dụng

| Vai trò | Mã trong hệ thống | Giao diện | Công việc chính |
|---|---|---|---|
| Khách hàng | `customer` | Website mua hàng | Mua hàng, theo dõi đơn, đánh giá, trò chuyện hỗ trợ |
| Nhân viên bán hàng | `staff` | Khu bán hàng (`/staff`) | Sản phẩm, đơn hàng, thanh toán, hóa đơn, báo cáo, chăm sóc khách; xem khuyến mãi và khách hàng |
| Quản trị viên | `admin` | Khu quản trị (`/admin`), tách biệt khu bán hàng; được vào cả khu bán hàng | Người dùng, phân quyền, cấu hình; quản lý khuyến mãi; thêm, xóa thương hiệu; xóa danh mục |

Khách chưa đăng nhập xem được hàng hóa và gửi tin nhắn hỗ trợ, nhưng phải đăng nhập để dùng giỏ hàng và đặt hàng.

## 1.3. Chức năng

| Nhóm chức năng | Nội dung |
|---|---|
| Quản trị tài khoản và hệ thống | Đăng ký, đăng nhập, đăng xuất, đổi mật khẩu, hồ sơ, sổ địa chỉ; thêm, sửa, khóa, xóa người dùng, phân quyền; cấu hình cửa hàng |
| Hàng hóa và khuyến mãi | Xem thông tin và số lượng; tìm theo tên, mã; lọc theo giá, danh mục, thương hiệu; thêm, sửa, xóa sản phẩm, biến thể, ảnh; quản lý danh mục, thương hiệu, mã giảm giá |
| Đặt hàng | Giỏ hàng, mua lại đơn cũ, áp mã giảm giá, nhập địa chỉ, chọn phương thức thanh toán, đặt hàng |
| Xử lý đơn hàng | Tra cứu, duyệt, hủy, cập nhật trạng thái giao hàng; trừ và hoàn tồn kho |
| Thanh toán | Khi nhận hàng (COD), chuyển khoản, VNPay, MoMo (môi trường thử nghiệm); xác nhận chuyển khoản, hoàn tiền |
| Hóa đơn | Lập khi duyệt đơn, lưu trữ, hủy theo đơn, xem theo thời gian tùy chọn, in |
| Nhà cung cấp, nhập kho | Thêm, sửa, xóa nhà cung cấp; lập phiếu nhập; kiểm kê; xem lịch sử nhập; tính giá bán theo giá mua |
| Thống kê, báo cáo | Doanh thu theo khoảng ngày tùy chọn, theo tháng, theo năm; hàng bán chạy; tồn kho |
| Chăm sóc khách hàng | Đánh giá sản phẩm, trò chuyện trực tuyến, thông báo trong ứng dụng |

## 1.4. Mục tiêu và vấn đề cần giải quyết

| Vấn đề | Cách hệ thống giải quyết |
|---|---|
| Khách khó biết còn hàng hay không, giá từng dung tích | Hiển thị giá và số lượng theo biến thể |
| Tìm hàng mất thời gian khi mặt hàng nhiều | Tìm kiếm và bộ lọc |
| Nhận đơn qua tin nhắn dễ sót, khó theo dõi | Đơn hàng lưu tập trung, có trạng thái và lịch sử |
| Số tồn trên sổ lệch thực tế | Trừ kho khi duyệt, hoàn kho khi hủy đơn đã duyệt |
| Hóa đơn viết tay khó tra cứu lại | Hóa đơn lưu trong CSDL, xem theo thời gian và in lại được |
| Tổng hợp doanh thu thủ công chậm, dễ sai | Báo cáo theo khoảng ngày, tháng, năm |
| Mọi người dùng chung quyền | Phân quyền ba vai trò, tách giao diện quản trị |

## 1.5. Dữ liệu vào, dữ liệu ra

| Nguồn | Dữ liệu vào | Dữ liệu ra tương ứng |
|---|---|---|
| Khách hàng | Thông tin đăng ký, đăng nhập, hồ sơ, địa chỉ | Kết quả xác thực, hồ sơ đã lưu |
| Khách hàng | Từ khóa, tiêu chí lọc | Danh sách, chi tiết hàng hóa, số lượng tồn |
| Khách hàng | Yêu cầu giỏ hàng, thông tin đặt hàng | Giỏ hàng, xác nhận đặt hàng hoặc báo lỗi, hướng dẫn thanh toán |
| Khách hàng | Yêu cầu xem, hủy đơn; đánh giá; tin nhắn | Trạng thái đơn, kết quả hủy, đánh giá hiển thị, tin trả lời, thông báo |
| Nhân viên bán hàng | Thông tin hàng hóa, khuyến mãi | Danh sách hàng hóa, tồn kho, khuyến mãi |
| Nhân viên bán hàng | Yêu cầu duyệt, hủy đơn; trạng thái giao; xác nhận tiền | Danh sách đơn, kết quả xử lý, trạng thái thanh toán |
| Nhân viên bán hàng | Khoảng thời gian, kỳ báo cáo, yêu cầu in | Danh sách hóa đơn, hóa đơn in, báo cáo và thống kê |
| Quản trị viên | Thông tin người dùng, vai trò, cấu hình | Danh sách người dùng, cấu hình hiện hành |
| Cổng thanh toán | Kết quả giao dịch | (Hệ thống gửi) yêu cầu thanh toán, phản hồi nhận kết quả |

## 1.6. Các xử lý chính

1. **Kiểm tra đơn đặt:** giỏ không rỗng; biến thể còn kinh doanh; tồn kho đủ; mã giảm giá còn hiệu lực, còn lượt và đạt giá trị tối thiểu.
2. **Tính tiền:** `Thành tiền dòng = đơn giá biến thể × số lượng`; `Tạm tính = tổng thành tiền các dòng`; `Tổng thanh toán = Tạm tính − Giảm giá + Phí vận chuyển`. Mã loại phần trăm giảm `Tạm tính × giá trị / 100`, mã loại cố định giảm đúng giá trị; mức giảm không vượt mức tối đa của mã (nếu có) và không vượt tạm tính.
3. **Đặt hàng:** tạo đơn chờ duyệt, lưu lại tên, mã và giá hàng tại thời điểm đặt, xóa giỏ. Chỉ kiểm tra, **không trừ** tồn kho.
4. **Duyệt đơn** (nhân viên duyệt, hoặc tự động khi đơn chờ duyệt được ghi nhận đã thanh toán): kiểm tra lại tồn kho; trừ kho; chuyển đơn sang đã xác nhận; lập hóa đơn. Thiếu bất kỳ dòng hàng nào thì không duyệt.
5. **Hủy đơn:** nếu đơn đã trừ kho thì hoàn kho và hủy hóa đơn; nếu chưa thì chỉ đổi trạng thái, ghi lý do.
6. **Thanh toán:** khởi tạo giao dịch theo phương thức; kiểm tra chữ ký kết quả từ cổng; cập nhật trạng thái thanh toán và lịch sử.
7. **Báo cáo:** theo khoảng ngày được chọn (kể cả trọn tháng, trọn năm), xếp đơn theo ngày đặt. `Doanh thu = tổng tiền các đơn đã duyệt và chưa hủy`; giá trị đơn trung bình = doanh thu / số đơn đã duyệt.

## 1.7. Vòng đời đơn hàng

```mermaid
stateDiagram-v2
  state "pending: Chờ duyệt" as pending
  state "confirmed: Đã duyệt" as confirmed
  state "processing: Đang đóng gói" as processing
  state "shipped: Đang giao" as shipped
  state "delivered: Đã giao" as delivered
  state "cancelled: Đã hủy" as cancelled
  [*] --> pending : Đặt hàng (chỉ kiểm tra tồn)
  pending --> confirmed : Duyệt thủ công hoặc tự động khi đã thanh toán (trừ kho, lập hóa đơn)
  confirmed --> processing : Đóng gói
  processing --> shipped : Giao vận chuyển
  shipped --> delivered : Giao thành công
  pending --> cancelled : Hủy (không đổi kho)
  confirmed --> cancelled : Hủy (hoàn kho, hủy hóa đơn)
  processing --> cancelled : Nhân viên hủy (hoàn kho, hủy hóa đơn)
  shipped --> cancelled : Nhân viên hủy (hoàn kho, hủy hóa đơn)
  delivered --> [*]
  cancelled --> [*]
```
