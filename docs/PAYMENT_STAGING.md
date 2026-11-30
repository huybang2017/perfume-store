# Staging: VNPay & MoMo

Hướng dẫn kiểm thử thanh toán với credential sandbox. **Luồng với cổng sandbox thật chưa được chạy thử trong đồ án này**; mới chạy chế độ giả lập (mục 3).

## 1. Biến môi trường (backend/.env)

```env
FRONTEND_URL=https://your-staging-domain.com

# VNPay Sandbox — lấy từ https://sandbox.vnpayment.vn/
VNPAY_TMN_CODE=your_tmn_code
VNPAY_HASH_SECRET=your_hash_secret
VNPAY_URL=https://sandbox.vnpayment.vn/paymentv2/vpcpay.html
VNPAY_RETURN_URL=https://your-staging-domain.com/thanh-toan/ket-qua
VNPAY_IPN_URL=https://your-api-domain.com/api/v1/payments/vnpay/ipn

# MoMo Test — lấy từ https://developers.momo.vn/
MOMO_PARTNER_CODE=your_partner_code
MOMO_ACCESS_KEY=your_access_key
MOMO_SECRET_KEY=your_secret_key
MOMO_ENDPOINT=https://test-payment.momo.vn/v2/gateway/api/create
MOMO_RETURN_URL=https://your-staging-domain.com/thanh-toan/ket-qua
MOMO_IPN_URL=https://your-api-domain.com/api/v1/payments/momo/ipn
```

**Lưu ý IPN:** cổng gọi IPN từ internet. `localhost` không nhận được IPN: dùng tunnel hoặc staging có URL công khai.

## 2. Đơn hàng, tồn kho và duyệt đơn

- **Đặt hàng chỉ kiểm tra tồn kho, không trừ kho.** Đơn mới ở trạng thái `pending`.
- Kho bị trừ khi đơn được **duyệt**. Việc duyệt cũng lập hóa đơn.
- Khi cổng báo thành công, hoặc nhân viên xác nhận đã nhận chuyển khoản, đơn đang `pending` được **duyệt tự động** (hóa đơn không ghi người lập với cổng thanh toán; ghi tên nhân viên với chuyển khoản). Nếu không đủ tồn, đơn không được duyệt tự động và phải xử lý thủ công.
- Hủy đơn đã duyệt thì hàng được trả về kho và hóa đơn bị đánh dấu hủy. Tiền không tự hoàn.

> **Cần nhóm xác nhận với giảng viên:** đề bài yêu cầu nhân viên bán hàng duyệt đơn; việc tự duyệt sau khi thanh toán là hành vi được giữ nguyên có chủ ý, chưa được giảng viên xác nhận.

## 3. Dev không có credential (chế độ giả lập)

Khi chưa cấu hình khóa VNPay hoặc MoMo, đặt hàng bằng phương thức đó chuyển đến trang `/thanh-toan/ket-qua?...&demo=1`. Bấm **Xác nhận thanh toán demo**, trang gọi:

```http
POST /api/v1/payments/demo-confirm/:orderId
Authorization: Bearer <token của khách đã đặt đơn>
```

- Chỉ chủ đơn gọi được; chỉ nhận đơn VNPay/MoMo khi cổng tương ứng chưa cấu hình.
- Bị tắt khi `NODE_ENV=production`.
- Vì gọi thành công làm đơn tự duyệt và trừ kho, **không** để chế độ này trên môi trường có người dùng thật.

## 4. Luồng kiểm thử với sandbox

1. Tạo CSDL rỗng và nạp dữ liệu theo `readme.txt`.
2. Đăng nhập khách hàng, thêm sản phẩm (chọn dung tích), đặt hàng.
3. Chọn **VNPay** hoặc **MoMo**; trình duyệt chuyển sang cổng sandbox.
4. Thanh toán bằng thông tin thử do cổng cung cấp.
5. Kiểm tra trang quay về `/thanh-toan/ket-qua`.
6. Nhân viên mở `/staff/payments`, `/staff/orders`, `/staff/invoices` để đối chiếu.

## 5. Checklist staging

- [ ] Return URL khớp domain frontend staging
- [ ] IPN URL công khai, HTTPS, trỏ đúng `/api/v1/payments/vnpay/ipn` và `/momo/ipn`
- [ ] Đồng hồ máy chủ đúng (VNPay kiểm tra `vnp_CreateDate`)
- [ ] Sau khi đặt: đơn `pending`, tồn kho **chưa** đổi
- [ ] Sau IPN thành công: thanh toán `PAID`, đơn `confirmed`, tồn kho giảm đúng một lần, có một hóa đơn
- [ ] Gửi lại IPN: tồn kho không giảm thêm
- [ ] IPN thất bại: đơn và tồn kho xử lý đúng

## 6. Thẻ thử

Dùng thông tin thử mới nhất trong tài liệu của VNPay Sandbox và MoMo Developer.
