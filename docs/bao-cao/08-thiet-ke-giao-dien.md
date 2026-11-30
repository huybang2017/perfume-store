# 8. Thiết kế giao diện

Ảnh trong chương này chụp từ phần mềm đang chạy trên máy cá nhân với dữ liệu demo nạp từ `database/perfume_store.sql`, cộng thêm vài giao dịch tạo trong lúc chạy thử. Ảnh sản phẩm là ảnh giữ chỗ mang tên sản phẩm.

## 8.1. Nguyên tắc tổ chức

- Giao diện dùng tiếng Việt, một tên cửa hàng là **Perfume Store**, số tiền viết theo kiểu Việt Nam (`180.000 ₫`), ngày dạng ngày/tháng/năm.
- Có ba khu tách biệt theo vai trò. **Website mua hàng** có thanh menu ngang. **Khu bán hàng** (`/staff`) dành cho `staff` và `admin`. **Khu quản trị** (`/admin`) chỉ dành cho `admin`. Hai khu sau có menu dọc bên trái và nhãn khu vực ở đầu trang ("Bán hàng & kho" hoặc "Quản trị hệ thống").
- Người không đủ quyền mở địa chỉ của khu khác sẽ bị chuyển về trang của mình. Máy chủ kiểm tra quyền lại ở từng API.
- Trang quản lý thường gồm: tiêu đề, thẻ số liệu, thanh tìm kiếm và bộ lọc, bảng dữ liệu, phân trang. Thao tác làm thay đổi dữ liệu quan trọng (hủy, xóa, khóa) có hộp xác nhận.

| Mục | Người dùng | Màn hình | Tiến trình |
|---|---|---|---|
| 8.2 | Chung | Đăng nhập, đăng ký | 1.1 |
| 8.3 – 8.5 | Khách | Trang chủ, danh sách hàng, tìm kiếm, lọc | 2.1 |
| 8.6 | Khách | Chi tiết sản phẩm, đánh giá | 2.1, 8.1 |
| 8.7 – 8.8 | Khách | Giỏ hàng, đặt hàng | 3.1 – 3.3 |
| 8.9 – 8.13 | Khách | Đơn hàng, thanh toán, hủy đơn, tài khoản | 1.2, 4.1, 4.3, 5.0 |
| 8.14 – 8.16 | Bán hàng | Sản phẩm, biến thể, tồn kho | 2.2, 7.3 |
| 8.17 – 8.18 | Bán hàng | Duyệt, hủy, cập nhật đơn | 4.0 |
| 8.19 – 8.20 | Bán hàng | Hóa đơn: xem, in, tra cứu theo thời gian | 6.0 |
| 8.21 | Bán hàng | Báo cáo bán hàng | 7.1, 7.2 |
| 8.22 – 8.23 | Bán hàng | Thanh toán, khuyến mãi, đánh giá, trò chuyện | 2.3, 5.3, 8.0 |
| 8.24 – 8.28 | Quản trị | Tổng quan, người dùng, phân quyền, cấu hình | 1.3, 1.4 |

## 8.2. Đăng nhập và đăng ký

![Màn hình đăng nhập](hinh/01-dang-nhap.png)

![Màn hình đăng ký](hinh/01b-dang-ky.png)

- **Thành phần:** đăng nhập gồm email, mật khẩu, nút **Đăng nhập**, liên kết **Tạo tài khoản**; đăng ký gồm họ tên, email, mật khẩu, xác nhận mật khẩu.
- **Hoạt động:** đăng nhập thành công thì chuyển đến khu theo vai trò. Tài khoản tự đăng ký luôn là khách hàng.
- **Kiểm tra, báo lỗi:** email sai định dạng, mật khẩu ngắn, hai mật khẩu không khớp được báo tại ô nhập. Sai thông tin hoặc tài khoản bị khóa đều báo "Email hoặc mật khẩu không đúng".

## 8.3. Trang chủ và danh sách hàng hóa

![Trang chủ](hinh/02-trang-chu.png)

![Trang cửa hàng với danh sách sản phẩm và bộ lọc](hinh/03a-danh-sach.png)

- **Thành phần:** trang chủ có lời giới thiệu, khối mua theo danh mục (Nữ, Nam, Unisex) và sản phẩm nổi bật. Trang **Cửa hàng** có ô tìm kiếm, ô **Sắp xếp** (mới nhất, giá tăng, giá giảm, bán chạy, nổi bật), cột **Bộ lọc**, lưới sản phẩm, số kết quả và phân trang.
- **Hoạt động:** mỗi thẻ sản phẩm hiện tên và khoảng giá từ dung tích rẻ nhất đến đắt nhất. Bấm thẻ để xem chi tiết. Khách chưa đăng nhập vẫn xem được.

## 8.4. Tìm kiếm hàng hóa

![Kết quả tìm với từ khóa "dior"](hinh/03-tim-kiem.png)

- **Hoạt động:** gõ từ khóa, kết quả tự cập nhật sau một khoảng ngắn. Tìm theo tên hoặc mã SKU gốc, **không phân biệt chữ hoa, chữ thường**; tiếng Việt phải gõ đúng dấu. Từ khóa đang áp dụng hiện thành nhãn có nút bỏ; địa chỉ trang lưu từ khóa nên có thể gửi lại liên kết.
- **Không có kết quả:** hiện "Không tìm thấy sản phẩm phù hợp" kèm nút **Xóa bộ lọc**.

## 8.5. Lọc theo giá bán và tên

![Kết hợp từ khóa tên "versace" và khoảng giá 1.000.000 – 2.000.000 ₫](hinh/04-loc-gia-ten.png)

- **Thành phần:** danh mục, thương hiệu, giá tối thiểu, giá tối đa, tình trạng kho, sản phẩm nổi bật.
- **Quy tắc lọc giá:** giữ sản phẩm có **ít nhất một dung tích đang bán** có giá nằm trong khoảng. Trong hình, Versace Bright Crystal được giữ vì chai full thuộc khoảng giá, dù thẻ vẫn hiện cả giá bản chiết.
- **Kết hợp:** lọc giá dùng cùng từ khóa tên và các tiêu chí khác; sắp xếp theo tên chỉ có ở khu bán hàng.
- **Báo lỗi:** giá tối thiểu lớn hơn giá tối đa thì báo "Giá tối thiểu không được lớn hơn giá tối đa" và không tải lại danh sách.

## 8.6. Chi tiết sản phẩm và đánh giá

![Chi tiết sản phẩm sau khi chọn dung tích 5ml](hinh/05-chi-tiet-san-pham.png)

- **Thành phần:** ảnh, tên, giá, mô tả, nút chọn **Dung tích**, nút **Thêm vào giỏ hàng**, danh sách đánh giá, nút **Viết đánh giá**.
- **Hoạt động:** chọn dung tích thì trang hiện giá, mã SKU và **số lượng còn** ("Còn 43 sản phẩm") của biến thể đó. Nút thêm giỏ bị mờ khi chưa chọn dung tích hoặc đã hết hàng. Cần đăng nhập để thêm giỏ và viết đánh giá.

## 8.7. Giỏ hàng

![Giỏ hàng](hinh/06-gio-hang.png)

- **Thành phần:** mỗi dòng có tên, dung tích, SKU, đơn giá, nút giảm – tăng số lượng, thành tiền, nút bỏ dòng; khung **Tóm tắt đơn** có tạm tính và nút **Tiến hành thanh toán**; nút **Xóa giỏ hàng**.
- **Hoạt động:** đổi số lượng thì thành tiền và tạm tính cập nhật ngay. Giỏ lưu trong CSDL theo tài khoản.

## 8.8. Đặt hàng

![Trang đặt hàng đã nhập thông tin giao hàng](hinh/07-dat-hang.png)

- **Thành phần:** thông tin giao hàng, ghi chú, bốn phương thức thanh toán (khi nhận hàng, chuyển khoản, VNPay, MoMo), tóm tắt đơn, ô mã giảm giá, phí vận chuyển, tổng cộng, nút **Đặt hàng**.
- **Hoạt động:** bấm **Đặt hàng** thì hệ thống kiểm tra giỏ, tồn kho, mã giảm giá; tạo đơn **Chờ xác nhận**, lưu bản chụp tên và giá, xóa giỏ. **Tồn kho chưa bị trừ** ở bước này.
- **Báo lỗi:** ô còn thiếu hoặc sai được báo ngay bên dưới (ví dụ "Số điện thoại không hợp lệ").
- **Hạn chế:** phí vận chuyển cố định 30.000 ₫ ở giao diện; địa chỉ trong sổ địa chỉ chưa tự điền.

## 8.9. Đơn hàng của tôi

![Danh sách đơn hàng của khách](hinh/08-don-cua-toi.png)

![Chi tiết đơn đang chờ xác nhận](hinh/09-chi-tiet-don.png)

- **Thành phần:** thẻ đếm đơn theo nhóm, ô tìm mã đơn hoặc tên hàng, thẻ lọc trạng thái, danh sách đơn. Trang chi tiết có trạng thái, phương thức và trạng thái thanh toán, dòng thời gian, người nhận, các dòng hàng và tổng tiền.
- **Hoạt động:** khách chỉ xem được đơn của mình. Đơn đã giao có nút **Mua lại** đưa hàng vào giỏ.

## 8.10. Thanh toán bằng chuyển khoản

![Chi tiết đơn chuyển khoản kèm thông tin tài khoản nhận tiền](hinh/10-chuyen-khoan.png)

- **Hoạt động:** đơn chuyển khoản hiện tên ngân hàng, số tài khoản, chủ tài khoản (lấy từ tệp cấu hình, trong bản demo là số giả), nội dung chuyển khoản là mã đơn và số tiền. Trạng thái thanh toán là "Chờ xác nhận" cho đến khi nhân viên xác nhận ([mục 8.22](#822-quản-lý-thanh-toán)).

## 8.11. Khách hủy đơn

![Hộp thoại hủy đơn của khách](hinh/11-khach-huy-don.png)

- **Hoạt động:** nút **Hủy đơn hàng** chỉ hiện khi đơn đang chờ xác nhận hoặc đã xác nhận. Khách chọn lý do rồi **Xác nhận hủy**. Đơn đã duyệt được trả hàng về kho và hủy hóa đơn.

## 8.12. Kết quả thanh toán trực tuyến

![Trang chờ xác nhận khi cổng VNPay chạy ở chế độ giả lập](hinh/12-ket-qua-thanh-toan.png)

- **Hoạt động:** khi chưa cấu hình khóa VNPay, MoMo, trang hiện nút **Xác nhận thanh toán demo**; bấm vào thì giao dịch thành công, trang chuyển sang "Thanh toán thành công", đơn **được duyệt tự động**, kho bị trừ và hóa đơn được lập (không có người lập). Khi đã cấu hình khóa, khách được chuyển sang trang của cổng. Luồng với cổng thật **chưa được kiểm thử**.

## 8.13. Tài khoản khách hàng

![Thông tin cá nhân](hinh/31-ho-so.png)

![Sổ địa chỉ](hinh/32-so-dia-chi.png)

- **Thành phần:** menu trái gồm đơn hàng, thông tin cá nhân, đổi mật khẩu, sổ địa chỉ.
- **Hoạt động:** sửa họ tên, số điện thoại (email không đổi được); thêm, sửa, xóa địa chỉ, đặt địa chỉ mặc định; đổi mật khẩu phải nhập đúng mật khẩu hiện tại.

## 8.14. Quản lý sản phẩm

![Danh sách sản phẩm của nhân viên bán hàng](hinh/13-quan-ly-san-pham.png)

- **Thành phần:** bốn thẻ số liệu (tổng, đang bán, hết hàng, nổi bật); tìm kiếm; sắp xếp (gồm theo tên, giá); lọc theo danh mục, thương hiệu, trạng thái, nổi bật, tồn kho; bảng sản phẩm với nút **Chỉnh sửa**, nhân bản, xóa; chọn nhiều để thao tác hàng loạt.
- **Xóa:** hộp xác nhận báo rõ sản phẩm đã có đơn hàng được **lưu trữ** (Ngưng kinh doanh), sản phẩm chưa có đơn bị xóa hẳn cùng biến thể và đánh giá.

## 8.15. Thêm và sửa sản phẩm

![Biểu mẫu thêm sản phẩm với hai biến thể dung tích](hinh/14-them-san-pham.png)

- **Thành phần:** thông tin cơ bản, ảnh, thuộc tính biến thể, bảng biến thể (ảnh, SKU, giá, giá khuyến mãi, tồn kho, bật hoặc tắt), cập nhật hàng loạt, nút **Lưu sản phẩm**.
- **Hoạt động:** nhập các giá trị dung tích cách nhau bởi dấu phẩy rồi **Tạo biến thể**, nhập giá và tồn từng dòng, lưu. Sửa sản phẩm dùng cùng biểu mẫu.
- **Hạn chế:** tải ảnh cần tài khoản Cloudinary thật; mã SKU tự sinh có thể bị cắt ngắn nên cần kiểm tra trước khi lưu.

## 8.16. Biến thể và tồn kho

![Danh sách biến thể](hinh/35-bien-the.png)

![Quản lý tồn kho](hinh/34-ton-kho.png)

- **Biến thể:** mỗi dòng một dung tích với SKU, phân loại, giá, tồn, trạng thái; lọc theo sản phẩm, tồn kho, trạng thái; đổi giá hoặc tồn hàng loạt.
- **Tồn kho:** thẻ tổng tồn, số sắp hết (từ 10 trở xuống), số đã hết; bảng xếp tồn tăng dần; sửa số tồn tại dòng rồi bấm **Lưu**.

## 8.17. Danh sách đơn hàng và duyệt đơn

![Thông báo sau khi duyệt đơn](hinh/15-duyet-don.png)

- **Thành phần:** thẻ số liệu; tìm theo mã đơn, tên, điện thoại; lọc theo trạng thái, thanh toán, phương thức, ngày; bảng đơn với nút **Xem chi tiết**, **Duyệt đơn**, **Hủy**; chọn nhiều đơn để duyệt hoặc hủy; liên kết **Danh sách hóa đơn**.
- **Hoạt động duyệt:** bấm **Duyệt đơn** ở đơn chờ xác nhận. Trong một giao dịch CSDL, hệ thống kiểm tra tồn, **trừ kho** từng biến thể, chuyển đơn sang **Đã xác nhận** và lập hóa đơn. Thông báo "Đã duyệt đơn: tồn kho đã được trừ và hóa đơn đã được lập".
- **Kết quả chạy thử:** đơn gồm 1 + 1 + 2 sản phẩm làm tồn của ba biến thể giảm từ 43, 8, 25 xuống 42, 7, 23.
- **Báo lỗi:** thiếu tồn ở bất kỳ dòng nào thì không duyệt, kho không đổi.

## 8.18. Chi tiết đơn, cập nhật trạng thái, hủy đơn

![Khung chi tiết đơn của nhân viên](hinh/16-chi-tiet-don-nv.png)

![Hộp xác nhận hủy đơn](hinh/17-huy-don.png)

- **Chi tiết:** người nhận, ô đổi **Trạng thái** (chỉ hiện bước hợp lệ), lịch sử đơn, hàng, thanh toán, nút **Xem hóa đơn** và **Hủy đơn**.
- **Hoạt động hủy:** xác nhận xong, đơn đã duyệt được **trả hàng về kho** và hóa đơn chuyển sang đã hủy. Chạy thử: ba biến thể trở lại đúng 43, 8, 25.
- **Giới hạn:** đơn đã giao không hủy được; hủy đơn đã thanh toán không tự hoàn tiền.

## 8.19. Xem và in hóa đơn

![Hóa đơn còn hiệu lực](hinh/18-hoa-don.png)

![Bản in hóa đơn xuất ra PDF khổ A4](hinh/18b-ban-in-pdf.png)

![Hóa đơn đã hủy theo đơn](hinh/19-hoa-don-vo-hieu.png)

- **Nội dung:** thông tin cửa hàng, số hóa đơn (`HD` cộng phần số của mã đơn), ngày lập, mã đơn, người mua, địa chỉ giao, bảng hàng, tiền hàng, giảm giá, phí vận chuyển, tổng thanh toán, phương thức, trạng thái thanh toán lúc lập, chỗ ký, người lập.
- **In:** nút **In hóa đơn** mở hộp in của trình duyệt. Bản in chỉ có nội dung hóa đơn, bỏ menu và nút. Có thể chọn "Lưu dưới dạng PDF". Hình thứ hai là tệp PDF do trình duyệt xuất theo kiểu trình bày khi in, vừa một trang A4. **Chưa in ra giấy bằng máy in thật.**
- **Lưu trữ:** hóa đơn là bản chụp lưu trong CSDL. Hóa đơn bị hủy vẫn xem được, có chữ "ĐÃ HỦY", thời điểm và lý do hủy.
- **Hạn chế:** thông tin cửa hàng trên hóa đơn đặt trong mã giao diện, chưa lấy từ trang Cài đặt.

## 8.20. Xem hóa đơn theo thời gian tùy chọn

![Danh sách hóa đơn từ 01/09/2026 đến 30/09/2026](hinh/20-hoa-don-theo-ky.png)

- **Thành phần:** thẻ số hóa đơn hiệu lực, đã hủy, tổng tiền; kỳ nhanh (hôm nay, tháng này, tháng trước, tất cả thời gian), chọn tháng, từ ngày, đến ngày, trạng thái; tìm theo số hóa đơn, mã đơn, tên, điện thoại.
- **Hoạt động:** lọc theo **ngày lập hóa đơn**, tính theo giờ Việt Nam. Các thẻ số liệu tính theo bộ lọc. Bấm **Xem / In** để mở hóa đơn.
- **Báo lỗi:** từ ngày sau đến ngày thì báo khoảng ngày không hợp lệ.

## 8.21. Thống kê, báo cáo bán hàng

![Báo cáo theo tháng 11/2026](hinh/21-bao-cao-thang.png)

![Báo cáo theo năm 2026](hinh/22-bao-cao-nam.png)

![Báo cáo theo khoảng tùy chọn 01/06/2026 – 30/11/2026](hinh/23-bao-cao-tuy-chon.png)

- **Thành phần:** kiểu kỳ (theo tháng, theo năm, khoảng tùy chọn tối đa 5 năm); doanh thu, đã thu tiền, giá trị trung bình mỗi đơn đã duyệt; tổng đơn đặt, đã duyệt, chờ duyệt, đã hủy; biểu đồ doanh thu và số đơn; bảng số liệu; sản phẩm bán chạy.
- **Quy tắc:** đơn được xếp theo **ngày đặt**; doanh thu gồm đơn đã duyệt và không bị hủy; sản phẩm bán chạy tính mọi đơn không bị hủy. Kỳ ngắn vẽ theo ngày, kỳ dài (trên 92 ngày) vẽ theo tháng.
- **Đối chiếu:** doanh thu khoảng 01/06 – 30/11/2026 trong lúc chạy thử là 44.265.000 ₫ với 24 đơn đặt, trùng với truy vấn trực tiếp trên CSDL.

## 8.22. Quản lý thanh toán

![Danh sách giao dịch thanh toán](hinh/24-thanh-toan.png)

- **Thành phần:** thẻ số giao dịch theo kết quả; tìm theo mã giao dịch, mã đơn; lọc trạng thái, phương thức, ngày; nút **Xem chi tiết**, **Xác nhận CK**, **Hoàn tiền**, **Xuất báo cáo** (tệp CSV).
- **Hoạt động:** **Xác nhận CK** chuyển giao dịch chuyển khoản sang đã thanh toán; đơn đang chờ được **duyệt tự động**, hóa đơn ghi người lập là nhân viên đã xác nhận. **Hoàn tiền** chỉ ghi nhận trạng thái.

## 8.23. Khuyến mãi, đánh giá, trò chuyện hỗ trợ

![Mã giảm giá ở khu bán hàng](hinh/33-khuyen-mai.png)

![Duyệt đánh giá](hinh/36-danh-gia.png)

![Trò chuyện hỗ trợ khách hàng](hinh/37-tro-chuyen.png)

- **Mã giảm giá:** mã, loại (phần trăm hoặc số tiền cố định), giá trị, số lượt đã dùng, trạng thái. Nhân viên chỉ xem; thêm, sửa, xóa dành cho quản trị viên.
- **Đánh giá:** lọc theo trạng thái duyệt và số sao; **Duyệt**, **Từ chối**, **Xóa**.
- **Trò chuyện:** danh sách hội thoại (gồm khách chưa đăng nhập) và khung nhắn tin thời gian thực.
- Thông báo trong ứng dụng hiện ở biểu tượng chuông trên thanh đầu trang.

## 8.24. Giao diện quản trị

![Tổng quan của khu quản trị](hinh/25-quan-tri-tong-quan.png)

- **Tách biệt:** khu quản trị có menu riêng gồm **Tổng quan**, **Người dùng & phân quyền**, **Cài đặt** và nhãn "Quản trị hệ thống". Nhân viên mở `/admin/users` hoặc `/admin/settings` bị chuyển về `/staff/dashboard`; khách hàng bị chuyển về trang chủ.
- **Tổng quan:** tiền đã thu từ trước đến nay, tổng đơn, số khách hàng, số sản phẩm, thao tác nhanh và báo cáo bán hàng. Liên kết **Sang khu bán hàng** ở cuối menu.

## 8.25. Danh sách người dùng

![Quản lý người dùng và phân quyền](hinh/26-quan-ly-nguoi-dung.png)

- **Thành phần:** tìm theo tên, email, điện thoại; lọc theo vai trò, trạng thái; bảng người dùng với **Sửa**, **Khoá** hoặc **Mở khoá**, **Xoá**; phân trang. Dòng của chính mình có nhãn "Bạn".

## 8.26. Thêm người dùng và phân quyền

![Hộp thêm người dùng](hinh/27-them-nguoi-dung.png)

![Đổi vai trò của một người dùng](hinh/28-phan-quyen.png)

- **Thêm:** họ tên, email, số điện thoại, vai trò, mật khẩu tối thiểu 8 ký tự.
- **Sửa, phân quyền:** đổi thông tin, vai trò, đặt mật khẩu mới (để trống nếu không đổi). Đổi vai trò làm người đó phải đăng nhập lại.
- **Ràng buộc:** không tự đổi vai trò của mình; hệ thống luôn còn ít nhất một quản trị viên hoạt động; email không được trùng.

## 8.27. Khóa và xóa tài khoản

![Tài khoản đã bị khóa](hinh/29-khoa-tai-khoan.png)

- **Khóa:** sau khi xác nhận, tài khoản chuyển sang "Đã khoá" và không đăng nhập được; **Mở khoá** để dùng lại.
- **Xóa:** tài khoản chưa có dữ liệu bị xóa hẳn. Tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn chỉ bị vô hiệu hóa, kèm thông báo số lượng dữ liệu liên quan.
- Không tự khóa hoặc tự xóa được.

## 8.28. Cấu hình hệ thống

![Cấu hình cửa hàng](hinh/30-cau-hinh.png)

- **Thành phần:** thông tin cửa hàng, bật hoặc tắt phương thức thanh toán, phí vận chuyển và ngưỡng miễn phí, thông tin SEO; mỗi khung có nút **Lưu** riêng.
- **Hạn chế:** giá trị được lưu vào bảng `settings` nhưng **chưa được áp dụng** ở trang đặt hàng, hóa đơn và tiêu đề trang.

> Các ảnh ở mục 8.14–8.18 được chụp trước khi có phần nhà cung cấp, giá mua và vai trò tự tạo, nên cần chụp lại.

## 8.29. Vai trò và quyền

- **Người dùng:** quản trị viên.
- **Thành phần:** bảng vai trò (tên, mô tả, số quyền, số tài khoản); hộp thoại tạo, sửa vai trò gồm tên, mô tả và các ô tick quyền chia theo nhóm; ô **Chọn tất cả quyền**. Ở hộp thoại thêm, sửa người dùng, mỗi vai trò là một ô tick; mỗi tài khoản giữ đúng một vai trò.
- **Hoạt động:** API chặn nhân viên thiếu quyền; menu và nút duyệt, hủy đơn được ẩn theo quyền. Vai trò đang được gán thì không xóa được.
- **Ảnh minh họa:** [nhóm bổ sung]

## 8.30. Nhà cung cấp

- **Người dùng:** nhân viên có quyền quản lý tồn kho, quản trị viên.
- **Thành phần:** danh sách nhà cung cấp và biểu mẫu tên, người liên hệ, số điện thoại, email, địa chỉ, ghi chú, trạng thái đang hợp tác.
- **Hoạt động:** tên không được trùng; nhà cung cấp đã có hàng nhập chỉ được chuyển sang ngừng hợp tác.
- **Ảnh minh họa:** [nhóm bổ sung]

## 8.31. Nhập hàng, kiểm kê và giá bán

- **Người dùng:** nhân viên có quyền quản lý tồn kho, quản trị viên.
- **Thành phần:** bảng kho hàng gồm SKU, số tồn, giá mua, nhà cung cấp, giá bán kèm dòng lãi hoặc lỗ; nút **Nhập hàng** và **Kiểm kê**.
- **Hoạt động:** nhập hàng làm tăng tồn, ghi giá mua mới và lịch sử nhập. Giá theo phần trăm = giá mua × (1 + phần trăm lãi), làm tròn tới đồng; giá nhập tay giữ nguyên, có dòng ghi chú "Lãi" hoặc "Lỗ". Trang sản phẩm chỉ hiển thị số tồn lấy từ kho, không cho nhập.
- **Ảnh minh họa:** [nhóm bổ sung]
