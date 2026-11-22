# Sơ đồ hệ thống Perfume Store

Dán từng khối mã vào https://mermaid.live hoặc draw.io (Arrange → Insert → Advanced → Mermaid) để xuất PNG/SVG.

## 1. ERD toàn hệ thống

```mermaid
erDiagram
  %% ===== Sản phẩm =====
  CATEGORIES ||--o{ CATEGORIES : "danh mục con"
  CATEGORIES ||--o{ PRODUCTS : "chứa"
  BRANDS ||--o{ PRODUCTS : "sở hữu"
  PRODUCTS ||--|{ PRODUCT_VARIANTS : "có biến thể"
  PRODUCTS ||--o{ PRODUCT_OPTIONS : "có thuộc tính"
  PRODUCT_OPTIONS ||--|{ PRODUCT_OPTION_VALUES : "gồm"
  PRODUCT_VARIANTS ||--|{ VARIANT_OPTION_VALUES : "gắn"
  PRODUCT_OPTION_VALUES ||--o{ VARIANT_OPTION_VALUES : "được chọn"
  PRODUCTS ||--o{ PRODUCT_IMAGES : "có ảnh"

  %% ===== Giỏ hàng, đơn hàng, thanh toán =====
  USERS ||--o{ USER_ADDRESSES : "lưu"
  USERS ||--o| CARTS : "có"
  CARTS ||--o{ CART_ITEMS : "chứa"
  PRODUCT_VARIANTS ||--o{ CART_ITEMS : "được thêm"
  USERS ||--o{ ORDERS : "đặt"
  VOUCHERS |o--o{ ORDERS : "áp dụng"
  ORDERS ||--|{ ORDER_ITEMS : "gồm"
  PRODUCT_VARIANTS ||--o{ ORDER_ITEMS : "được mua"
  ORDERS ||--o{ ORDER_STATUS_HISTORY : "ghi lịch sử"
  ORDERS ||--o{ PAYMENTS : "thanh toán"
  PAYMENTS ||--o{ PAYMENT_HISTORY : "ghi lịch sử"

  %% ===== Tài khoản & tương tác =====
  USERS ||--o{ REFRESH_TOKENS : "đăng nhập"
  USERS ||--o{ NOTIFICATIONS : "nhận"
  USERS ||--o{ REVIEWS : "viết"
  PRODUCTS ||--o{ REVIEWS : "được đánh giá"
  USERS |o--o{ CONVERSATIONS : "khách mở"
  USERS |o--o{ CONVERSATIONS : "nhân viên phụ trách"
  CONVERSATIONS ||--o{ CHAT_MESSAGES : "gồm"
  PRODUCTS |o--o{ CHAT_MESSAGES : "gửi kèm"

  USERS {
    varchar id PK
    varchar email UK
    varchar password
    varchar full_name
    varchar phone
    varchar avatar
    enum role "admin/staff/customer"
    bool is_active
    timestamp created_at
  }
  USER_ADDRESSES {
    varchar id PK
    varchar user_id FK
    varchar label
    varchar full_name
    varchar phone
    varchar province
    varchar district
    varchar ward
    varchar street
    bool is_default
  }
  REFRESH_TOKENS {
    varchar id PK
    varchar user_id FK
    varchar token_hash
    timestamp expires_at
    timestamp revoked_at
  }
  CATEGORIES {
    varchar id PK
    varchar parent_id FK
    varchar name
    varchar slug UK
    text description
    varchar image
    int sort_order
    bool is_active
  }
  BRANDS {
    varchar id PK
    varchar name
    varchar slug UK
    text description
    varchar logo
    bool is_active
  }
  PRODUCTS {
    varchar id PK
    varchar category_id FK
    varchar brand_id FK
    varchar name
    varchar slug UK
    text description
    decimal price
    decimal compare_price
    varchar sku UK
    json images
    varchar thumbnail_url
    int stock
    bool is_featured
    bool is_active
    varchar status "draft/active/out_of_stock/archived"
  }
  PRODUCT_VARIANTS {
    varchar id PK
    varchar product_id FK
    varchar sku UK
    decimal price
    decimal compare_price
    int stock
    decimal weight
    bool is_active
    varchar image_url
  }
  PRODUCT_OPTIONS {
    varchar id PK
    varchar product_id FK
    varchar name "vd: Dung tích"
    int sort_order
  }
  PRODUCT_OPTION_VALUES {
    varchar id PK
    varchar option_id FK
    varchar value "vd: 5ml, 100ml"
    int sort_order
  }
  VARIANT_OPTION_VALUES {
    varchar id PK
    varchar variant_id FK
    varchar option_value_id FK
  }
  PRODUCT_IMAGES {
    varchar id PK
    varchar product_id FK
    varchar variant_id FK
    varchar image_url
    int sort_order
  }
  CARTS {
    varchar id PK
    varchar user_id FK, UK
  }
  CART_ITEMS {
    varchar id PK
    varchar cart_id FK
    varchar product_id FK
    varchar variant_id FK
    int quantity
  }
  VOUCHERS {
    varchar id PK
    varchar code UK
    varchar description
    enum type "percentage/fixed"
    decimal value
    decimal min_order_amount
    decimal max_discount
    int usage_limit
    int used_count
    timestamp starts_at
    timestamp expires_at
    bool is_active
  }
  ORDERS {
    varchar id PK
    varchar order_number UK
    varchar user_id FK
    enum status "pending/confirmed/processing/shipped/delivered/cancelled"
    decimal subtotal
    decimal discount
    decimal shipping_fee
    decimal total
    json shipping_address
    text note
    varchar voucher_code "tham chiếu VOUCHERS.code"
    varchar payment_method
    enum payment_status "unpaid/pending/processing/paid/failed/cancelled/refunded"
    text cancel_reason
    timestamp created_at
  }
  ORDER_ITEMS {
    varchar id PK
    varchar order_id FK
    varchar product_id FK
    varchar variant_id FK
    varchar variant_name
    varchar sku
    varchar product_name
    varchar product_image
    int quantity
    decimal unit_price
    decimal total_price
  }
  ORDER_STATUS_HISTORY {
    varchar id PK
    varchar order_id FK
    enum status
    text note
    timestamp created_at
  }
  PAYMENTS {
    varchar id PK
    varchar order_id FK
    varchar payment_method "COD/BANK_TRANSFER/VNPAY/MOMO"
    enum payment_status "PENDING/PROCESSING/PAID/FAILED/CANCELLED/REFUNDED"
    decimal amount
    varchar transaction_id
    varchar gateway_transaction_id
    json gateway_response
    varchar idempotency_key
    timestamp paid_at
  }
  PAYMENT_HISTORY {
    varchar id PK
    varchar payment_id FK
    enum status
    text message
    timestamp created_at
  }
  REVIEWS {
    varchar id PK
    varchar product_id FK
    varchar user_id FK
    int rating "1-5"
    text comment
    enum status "pending/approved/rejected"
  }
  NOTIFICATIONS {
    varchar id PK
    varchar user_id FK
    varchar title
    text body
    bool is_read
  }
  CONVERSATIONS {
    varchar id PK
    varchar customer_id FK
    varchar guest_id
    varchar assigned_staff_id FK
    enum status "open/closed"
    timestamp last_message_at
  }
  CHAT_MESSAGES {
    varchar id PK
    varchar conversation_id FK
    varchar sender_id
    enum sender_role "customer/admin/staff"
    text content
    varchar image_url
    varchar product_id FK
    bool is_read
  }
  SETTINGS {
    varchar id PK
    varchar key UK
    text value
    timestamp updated_at
  }
```

## 2. Flowchart: luồng đặt hàng

```mermaid
flowchart TD
  A["Chọn sản phẩm, thêm giỏ<br/>(khách đã đăng nhập)"] --> B["Tiến hành checkout<br/>Địa chỉ, voucher, phương thức TT"]
  B --> C{"Hàng và voucher hợp lệ?"}
  C -- Không --> E["Báo lỗi<br/>Hết hàng / voucher sai"]
  C -- Có --> D["Tính tổng tiền<br/>Tạm tính − giảm giá + phí ship"]
  D --> F["Tạo đơn hàng (pending)<br/>Trừ kho, cộng lượt voucher, xóa giỏ"]
  F --> G["Khởi tạo thanh toán"]
```

## 3. Flowchart: luồng thanh toán

```mermaid
flowchart TD
  A["Đơn hàng mới (pending)"] --> B{"Phương thức?"}
  B -- COD --> C1["Chờ giao hàng<br/>TT: unpaid"]
  B -- Chuyển khoản --> C2["Hiện thông tin CK<br/>TT: pending"]
  B -- VNPay / MoMo --> C3["Chuyển sang cổng TT<br/>TT: processing"]
  C1 --> D1["Giao & thu tiền<br/>Admin cập nhật: đã giao"]
  C2 --> D2["Admin đối soát<br/>Xác nhận đã nhận tiền"]
  C3 --> D3["Nhận callback / IPN<br/>Kiểm tra chữ ký"]
  D3 --> E{"Thành công?"}
  D1 --> P["Đã thanh toán (paid)<br/>Lưu lịch sử, cập nhật trạng thái đơn"]
  D2 --> P
  E -- Có --> P
  E -- Không --> F["Thanh toán thất bại<br/>Hoàn lại tồn kho"]
```

## 4. Vòng đời trạng thái đơn hàng

```mermaid
stateDiagram-v2
  [*] --> pending : Tạo đơn
  pending --> confirmed : Xác nhận / thanh toán thành công
  confirmed --> processing : Đóng gói
  processing --> shipped : Giao cho vận chuyển
  shipped --> delivered : Giao thành công
  delivered --> [*]
  pending --> cancelled : Khách / admin hủy
  confirmed --> cancelled : Khách / admin hủy
  processing --> cancelled : Chỉ admin/staff
  shipped --> cancelled : Chỉ admin/staff
  cancelled --> [*] : Hoàn kho
```
