# 10. Hướng dẫn sử dụng

Chương này hướng dẫn theo từng vai trò. Cách cài đặt và chạy phần mềm nằm ở [chương 9](09-cai-dat.md). Hình minh họa nằm ở [chương 8](08-thiet-ke-giao-dien.md); số thứ tự trong cột "Màn hình" là số mục của chương 8.

Địa chỉ khi chạy trên máy cá nhân: `http://localhost:3000`. Tài khoản dùng thử (chỉ dùng để chấm bài và chạy thử):

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Quản trị viên | `admin@perfume.test` | `Admin@123` |
| Nhân viên bán hàng | `nhanvien1@perfume.test` | `Staff@123` |
| Khách hàng | `khach1@perfume.test` | `Customer@123` |

## 10.1. Đăng nhập, đăng ký, đăng xuất

1. Mở `http://localhost:3000/auth/login`, nhập email, mật khẩu rồi bấm **Đăng nhập**.
2. Sau khi đăng nhập, khách hàng về trang chủ, nhân viên vào khu bán hàng (`/staff/dashboard`), quản trị viên vào khu quản trị (`/admin/dashboard`).
3. Khách chưa có tài khoản bấm **Đăng ký**, nhập họ tên, email, mật khẩu (tối thiểu 8 ký tự) và nhập lại mật khẩu. Tài khoản tự đăng ký luôn là khách hàng.
4. Đăng xuất bằng biểu tượng đăng xuất ở góc trên bên phải.

Nhập sai email, sai mật khẩu hoặc dùng tài khoản đã bị khóa đều nhận thông báo "Email hoặc mật khẩu không đúng".

## 10.2. Khách hàng

| Việc cần làm | Các bước | Màn hình |
|---|---|---|
| Xem hàng hóa | Chọn **Cửa hàng** trên thanh menu. Mỗi sản phẩm hiện tên và khoảng giá. | 8.3 |
| Tìm theo tên, mã | Gõ vào ô **Tìm kiếm** (tên hoặc mã SKU gốc, không phân biệt chữ hoa, chữ thường; phải gõ đúng dấu). Kết quả tự cập nhật. | 8.4 |
| Lọc theo giá | Ở **Bộ lọc**, nhập **Giá tối thiểu**, **Giá tối đa** (đơn vị đồng). Sản phẩm được giữ lại khi có ít nhất một dung tích có giá trong khoảng. Có thể kết hợp với từ khóa tên, danh mục, thương hiệu, tình trạng kho. Bấm **Xóa tất cả** để bỏ lọc. | 8.5 |
| Xem số lượng còn | Bấm vào sản phẩm, chọn dung tích. Trang hiện giá, mã SKU và dòng "Còn … sản phẩm" của dung tích đó. | 8.6 |
| Thêm vào giỏ | Chọn dung tích rồi bấm **Thêm vào giỏ hàng**. Nút bị mờ khi chưa chọn dung tích hoặc đã hết hàng. | 8.6 |
| Sửa giỏ | Mở **Giỏ hàng**: tăng, giảm số lượng, bỏ dòng hàng, hoặc xóa cả giỏ. Bấm **Tiến hành thanh toán**. | 8.7 |
| Đặt hàng | Nhập họ tên, số điện thoại, số nhà và tên đường, phường/xã, quận/huyện, tỉnh/thành phố; ghi chú nếu cần. Nhập mã giảm giá rồi bấm **Áp dụng** nếu có. Chọn phương thức thanh toán, bấm **Đặt hàng**. Ô nhập thiếu được báo lỗi ngay bên dưới. | 8.8 |
| Theo dõi đơn | Mở **Đơn hàng của tôi**, lọc theo trạng thái hoặc tìm mã đơn, bấm **Xem chi tiết**. | 8.9 |
| Hủy đơn | Ở chi tiết đơn, bấm **Hủy đơn hàng**, chọn lý do rồi **Xác nhận hủy**. Chỉ hủy được khi đơn đang chờ duyệt hoặc đã xác nhận. | 8.11 |
| Hồ sơ, địa chỉ, mật khẩu | Trong khu tài khoản chọn **Thông tin cá nhân**, **Sổ địa chỉ** hoặc **Đổi mật khẩu**. Sổ địa chỉ chưa tự điền vào trang đặt hàng. | 8.13 |
| Đánh giá, hỏi cửa hàng | Ở trang sản phẩm bấm **Viết đánh giá**. Bấm nút tròn ở góc dưới bên phải để trò chuyện với cửa hàng. | 8.6, 8.23 |

### Thanh toán

| Phương thức | Điều xảy ra sau khi đặt |
|---|---|
| Thanh toán khi nhận hàng (COD) | Đơn **chờ xác nhận**; nhân viên duyệt. |
| Chuyển khoản ngân hàng | Trang chi tiết đơn hiện tên ngân hàng, số tài khoản, chủ tài khoản và nội dung chuyển khoản (là mã đơn). Khi nhân viên xác nhận đã nhận tiền, đơn được **duyệt tự động**. |
| VNPay, MoMo | Khi đã cấu hình khóa thử nghiệm, trình duyệt chuyển sang trang của cổng. Khi chưa cấu hình (mặc định của bản nộp), hệ thống chạy **giả lập**: bấm **Xác nhận thanh toán demo**. Thanh toán thành công thì đơn được **duyệt tự động**. |

> **Lưu ý về chế độ giả lập:** nút xác nhận demo cho chính khách đặt hàng ghi nhận "đã thanh toán" mà không có tiền thật, kéo theo duyệt đơn và trừ kho. Chế độ này chỉ để trình diễn và bị tắt khi chạy ở chế độ production.

## 10.3. Nhân viên bán hàng

Khu bán hàng có menu bên trái: Tổng quan, Sản phẩm, Biến thể, Danh mục, Thương hiệu, Kho hàng, Đơn hàng, Hóa đơn, Thanh toán, Khách hàng, Đánh giá, Mã giảm giá, Hỗ trợ trực tuyến.

### 10.3.1. Thêm, sửa, xóa sản phẩm

1. **Thêm:** vào **Sản phẩm**, bấm **Thêm mới**. Nhập tên, đường dẫn (slug), mô tả, danh mục, thương hiệu, mã SKU gốc, giá cơ bản; chọn trạng thái **Đang bán** nếu muốn bán ngay.
2. Ở phần **Biến thể sản phẩm**, để thuộc tính "Dung tích" và nhập các giá trị cách nhau bởi dấu phẩy (ví dụ `5ml, 100ml`), bấm **Tạo biến thể**. Nhập mã SKU cho từng dòng và chọn **Cách tính giá**: nhập tay giá bán (dòng ghi chú bên dưới cho biết lãi hoặc lỗ so với giá mua), hoặc nhập phần trăm lãi trên giá mua. Trang sản phẩm không nhập số lượng; số tồn lấy từ **Kho hàng**. Bấm **Lưu sản phẩm**.
3. **Sửa:** bấm **Chỉnh sửa** ở dòng sản phẩm, đổi thông tin rồi bấm **Lưu sản phẩm**.
4. **Xóa:** bấm biểu tượng thùng rác, đọc thông báo rồi **Xác nhận xóa**. Sản phẩm đã có đơn hàng được chuyển sang **Ngưng kinh doanh** (lưu trữ) để giữ lịch sử; sản phẩm chưa có đơn bị xóa hẳn.

Tải ảnh lên cần tài khoản Cloudinary thật; với cấu hình mẫu, nút **Tải ảnh** báo lỗi, các chức năng khác vẫn chạy.

### 10.3.2. Duyệt đơn

1. Vào **Đơn hàng**. Đơn chờ duyệt có nút **Duyệt đơn**.
2. Bấm **Xem chi tiết** nếu cần kiểm tra người nhận và hàng.
3. Bấm **Duyệt đơn**. Hệ thống kiểm tra tồn kho, trừ kho từng biến thể, chuyển đơn sang **Đã xác nhận** và lập hóa đơn. Nếu một dòng hàng không đủ tồn, đơn không được duyệt và kho không đổi.
4. Có thể đánh dấu nhiều đơn rồi chọn **Duyệt các đơn đã chọn**.
5. Cập nhật tiến độ giao ở chi tiết đơn: **Đang chuẩn bị hàng → Đang giao hàng → Giao thành công**.

### 10.3.3. Hủy đơn

1. Bấm **Hủy** ở dòng đơn (hoặc **Hủy đơn** trong chi tiết đơn), đọc thông báo rồi bấm **Xác nhận hủy**.
2. Nếu đơn đã duyệt, hệ thống trả hàng về kho và đánh dấu hóa đơn **Đã hủy**. Đơn chưa duyệt chưa trừ kho nên kho không đổi.
3. Đơn **Giao thành công** không hủy được. Hủy đơn đã thanh toán không tự hoàn tiền: vào **Thanh toán** để ghi nhận hoàn tiền.

### 10.3.4. Xác nhận chuyển khoản, hoàn tiền

Vào **Thanh toán**. Với giao dịch chuyển khoản đang chờ, kiểm tra tiền đã về tài khoản cửa hàng rồi bấm **Xác nhận CK**: giao dịch chuyển sang đã thanh toán và đơn chờ duyệt được **duyệt tự động**. Với giao dịch đã thanh toán, nút **Hoàn tiền** chỉ ghi nhận trạng thái; việc trả tiền thật phải làm ngoài hệ thống.

### 10.3.5. Xem, in và lưu trữ hóa đơn

1. Vào **Hóa đơn**. Mọi hóa đơn được lưu trong CSDL, kể cả hóa đơn đã hủy.
2. **Xem theo thời gian:** bấm **Hôm nay**, **Tháng này**, **Tháng trước**, **Tất cả thời gian**; chọn một tháng; hoặc chọn **Từ ngày** rồi **Đến ngày**. Có thể lọc thêm theo trạng thái, hoặc tìm theo số hóa đơn, mã đơn, tên, số điện thoại (nhấn Enter).
3. Bấm **Xem / In** để mở hóa đơn, bấm **In hóa đơn**. Trong hộp thoại in của trình duyệt chọn máy in, hoặc **Lưu dưới dạng PDF** để lưu tệp. Bản in chỉ gồm nội dung hóa đơn, khổ A4.

### 10.3.6. Thống kê, báo cáo bán hàng

1. Vào **Tổng quan**, kéo xuống mục **Báo cáo bán hàng**.
2. Chọn **Kiểu kỳ báo cáo**: **Theo tháng**, **Theo năm** hoặc **Khoảng tùy chọn** (tối đa 5 năm).
3. Báo cáo gồm doanh thu, tiền đã thu, giá trị trung bình mỗi đơn đã duyệt, số đơn theo trạng thái, biểu đồ theo ngày hoặc theo tháng, bảng số liệu và sản phẩm bán chạy.

Báo cáo xếp đơn theo **ngày đặt**. **Doanh thu** là tổng tiền các đơn đã duyệt và chưa hủy; **Đã thu tiền** chỉ tính phần đã ghi nhận thanh toán.

**Nhà cung cấp:** vào **Nhà cung cấp** để thêm, sửa, chuyển sang ngừng hợp tác hoặc xóa. Nhà cung cấp đã có hàng nhập thì không xóa được.

**Nhập hàng:** vào **Kho hàng**, bấm **Nhập hàng** ở biến thể, chọn nhà cung cấp, nhập số lượng, giá mua, ghi chú rồi bấm **Nhập kho**. Hộp thoại hiện trước giá bán sau khi nhập, dòng lãi hoặc lỗ và lịch sử nhập. Tồn kho tăng, giá mua gần nhất được cập nhật; biến thể tính giá theo phần trăm được tính lại giá bán.

**Kiểm kê:** bấm **Kiểm kê** để đặt lại số lượng thực tế; giá mua không đổi.

**Thống kê tồn kho:** vào **Kho hàng** để xem tổng tồn, số biến thể sắp hết và đã hết, danh sách theo số tồn tăng dần.

### 10.3.7. Việc khác

- **Danh mục, thương hiệu:** thêm danh mục, sửa danh mục và thương hiệu. Thêm hoặc xóa thương hiệu và xóa danh mục chỉ dành cho quản trị viên.
- **Mã giảm giá, khách hàng:** nhân viên chỉ xem.
- **Đánh giá:** bấm **Duyệt**, **Từ chối** hoặc **Xóa**.
- **Hỗ trợ trực tuyến:** chọn hội thoại, đọc và trả lời khách.

## 10.4. Quản trị viên

Khu quản trị (`/admin`) tách biệt với khu bán hàng, gồm **Tổng quan**, **Người dùng & phân quyền**, **Vai trò & quyền**, **Cài đặt**. Nhân viên và khách hàng mở địa chỉ `/admin/...` sẽ bị chuyển về trang của mình. Quản trị viên vào được khu bán hàng bằng liên kết **Sang khu bán hàng** ở cuối menu.

| Việc cần làm | Các bước |
|---|---|
| Tìm, lọc người dùng | Gõ tên, email, số điện thoại; lọc theo vai trò, trạng thái. |
| Thêm người dùng | Bấm **Thêm người dùng**, nhập họ tên, email, số điện thoại, tick một vai trò, nhập mật khẩu (tối thiểu 8 ký tự), bấm **Lưu**. |
| Sửa, phân quyền | Bấm **Sửa**, đổi thông tin hoặc tick **Vai trò** khác (Quản trị viên, Nhân viên bán hàng, Khách hàng hoặc vai trò tự tạo), có thể đặt mật khẩu mới, bấm **Lưu**. |
| Tạo vai trò | Vào **Vai trò & quyền**, bấm **Tạo vai trò**, nhập tên, tick các quyền, bấm **Lưu**. Sau đó gán vai trò khi thêm hoặc sửa người dùng. Vai trò đang được gán thì không xóa được. |
| Khóa, mở khóa | Bấm **Khoá** rồi xác nhận: người đó không đăng nhập được. Bấm **Mở khoá** để cho phép lại. |
| Xóa | Bấm **Xoá** rồi xác nhận. Tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn chỉ bị khóa để giữ lịch sử; tài khoản chưa có dữ liệu bị xóa hẳn. |
| Cấu hình cửa hàng | Vào **Cài đặt**: thông tin cửa hàng, phương thức thanh toán, phí vận chuyển, thông tin SEO; bấm **Lưu** ở từng khung. |

Quản trị viên không thể tự khóa, tự xóa hay tự đổi vai trò của mình, và hệ thống luôn còn ít nhất một quản trị viên đang hoạt động.

> Các thông số ở trang **Cài đặt** mới được lưu vào CSDL, **chưa** được trang mua hàng và hóa đơn đọc lại (phí vận chuyển hiện cố định 30.000 ₫) (xem [mục 11.2](11-ket-luan.md#112-nhược-điểm-và-hạn-chế)).

## 10.5. Lỗi thường gặp khi sử dụng

| Hiện tượng | Cách xử lý |
|---|---|
| Không đăng nhập được | Kiểm tra email, mật khẩu; nếu tài khoản bị khóa, nhờ quản trị viên mở khóa. |
| Không bấm được **Thêm vào giỏ hàng** | Chọn dung tích; nếu hiện "Hết hàng" thì chọn dung tích hoặc sản phẩm khác. |
| Duyệt đơn báo không đủ tồn kho | Lập phiếu nhập ở **Kho hàng** hoặc hủy đơn. |
| Không thấy nút **Hủy đơn hàng** | Đơn đã sang bước đóng gói trở đi; liên hệ cửa hàng. |
| Trang báo không kết nối được API | Kiểm tra backend ở cổng 4000 và PostgreSQL đang chạy. |
