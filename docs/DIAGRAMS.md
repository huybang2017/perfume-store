# Sơ đồ hệ thống Perfume Store

Dán từng khối mã vào https://mermaid.live hoặc draw.io (Arrange → Insert → Advanced → Mermaid) để xuất PNG/SVG.

Các sơ đồ mô tả **thiết kế mục tiêu**: duyệt đơn mới trừ kho và lập hóa đơn. Bảng `invoices` lấy từ mã đang phát triển; những điểm phải kiểm tra lại với mã nguồn cuối xem tại [bao-cao/99-checklist-doi-chieu.md](bao-cao/99-checklist-doi-chieu.md). Sơ đồ chức năng, ngữ cảnh, DFD và mô tả bảng nằm trong [bao-cao/](bao-cao/README.md).

## 1. ERD toàn hệ thống

Khóa ngoại (FK) trong hình được khai báo trong CSDL; quy tắc khi xóa xem [mục 7.4](bao-cao/07-thiet-ke-csdl.md). Riêng liên hệ mã khuyến mãi – đơn hàng chỉ là quan hệ logic.

```mermaid
erDiagram
  categories |o--o{ categories : "danh mục con"
  categories |o--o{ products : "phân loại"
  brands |o--o{ products : "sản xuất"
  products ||--o{ product_variants : "có biến thể"
  products ||--o{ product_options : "có thuộc tính"
  product_options ||--o{ product_option_values : "gồm giá trị"
  product_variants ||--o{ variant_option_values : "mang"
  product_option_values ||--o{ variant_option_values : "được gắn"
  products ||--o{ product_images : "có ảnh"
  product_variants |o--o{ product_images : "có ảnh riêng"
  users ||--o{ user_addresses : "lưu"
  users ||--o{ refresh_tokens : "đăng nhập"
  users ||--o| carts : "có"
  carts ||--o{ cart_items : "chứa"
  products ||--o{ cart_items : "được chọn"
  product_variants ||--o{ cart_items : "được thêm"
  users ||--o{ orders : "đặt"
  vouchers |o--o{ orders : "áp dụng"
  orders ||--|{ order_items : "gồm"
  products ||--o{ order_items : "được mua"
  product_variants |o--o{ order_items : "biến thể mua"
  orders ||--o{ order_status_history : "có lịch sử"
  orders ||--o{ payments : "được thanh toán"
  payments ||--o{ payment_history : "có lịch sử"
  orders ||--o| invoices : "được lập hóa đơn"
  users ||--o{ invoices : "là người mua"
  users |o--o{ invoices : "duyệt, lập"
  users ||--o{ reviews : "viết"
  products ||--o{ reviews : "được đánh giá"
  users ||--o{ notifications : "nhận"
  users |o--o{ conversations : "khách mở"
  users |o--o{ conversations : "nhân viên phụ trách"
  conversations ||--o{ chat_messages : "gồm"
  products |o--o{ chat_messages : "gửi kèm"
  suppliers |o--o{ inventories : "cung cấp gần nhất"
  product_variants ||--o| inventories : "tồn kho"
  product_variants ||--o{ inventory_receipts : "được nhập"
  suppliers ||--o{ inventory_receipts : "giao hàng"
  users |o--o{ inventory_receipts : "lập phiếu"
  staff_roles |o--o{ users : "cấp quyền"
  settings
  brands {
    varchar id PK
    varchar name
    varchar slug UK
    text description
    varchar logo
    boolean is_active
    timestamp created_at
    timestamp updated_at
  }
  carts {
    varchar id PK
    varchar user_id FK, UK
    timestamp created_at
    timestamp updated_at
  }
  cart_items {
    varchar id PK
    varchar cart_id FK
    varchar product_id FK
    varchar variant_id FK
    integer quantity
    timestamp created_at
  }
  categories {
    varchar id PK
    varchar name
    varchar slug UK
    text description
    varchar image
    varchar parent_id FK
    integer sort_order
    boolean is_active
    timestamp created_at
    timestamp updated_at
  }
  conversations {
    varchar id PK
    varchar customer_id FK
    varchar guest_id
    varchar assigned_staff_id FK
    enum status
    timestamp last_message_at
    timestamp created_at
  }
  chat_messages {
    varchar id PK
    varchar conversation_id FK
    varchar sender_id
    enum sender_role
    text content
    varchar image_url
    varchar product_id FK
    boolean is_read
    timestamp created_at
  }
  invoices {
    varchar id PK
    varchar invoice_number UK
    varchar order_id FK, UK
    varchar order_number
    varchar customer_id FK
    varchar customer_name
    varchar customer_phone
    varchar customer_email
    text customer_address
    json items
    numeric subtotal
    numeric discount
    numeric shipping_fee
    numeric total
    varchar voucher_code
    varchar payment_method
    varchar payment_status
    enum status
    varchar issued_by FK
    varchar issued_by_name
    timestamp issued_at
    timestamp voided_at
    text void_reason
  }
  notifications {
    varchar id PK
    varchar user_id FK
    varchar title
    text body
    boolean is_read
    timestamp created_at
  }
  orders {
    varchar id PK
    varchar order_number UK
    varchar user_id FK
    enum status
    numeric subtotal
    numeric discount
    numeric shipping_fee
    numeric total
    json shipping_address
    text note
    varchar voucher_code
    varchar payment_method
    enum payment_status
    text cancel_reason
    boolean stock_deducted
    timestamp created_at
    timestamp updated_at
  }
  order_status_history {
    varchar id PK
    varchar order_id FK
    enum status
    text note
    timestamp created_at
  }
  order_items {
    varchar id PK
    varchar order_id FK
    varchar product_id FK
    varchar variant_id FK
    varchar variant_name
    varchar sku
    varchar product_name
    varchar product_image
    numeric quantity
    numeric unit_price
    numeric total_price
  }
  payments {
    varchar id PK
    varchar order_id FK
    varchar payment_method
    enum payment_status
    numeric amount
    varchar transaction_id
    varchar gateway_transaction_id
    json gateway_response
    varchar idempotency_key
    timestamp paid_at
    timestamp created_at
    timestamp updated_at
  }
  payment_history {
    varchar id PK
    varchar payment_id FK
    enum status
    text message
    timestamp created_at
  }
  product_variants {
    varchar id PK
    varchar product_id FK
    varchar sku UK
    numeric price
    numeric compare_price
    varchar price_mode
    numeric markup_percent
    numeric weight
    boolean is_active
    varchar image_url
    timestamp created_at
    timestamp updated_at
  }
  product_options {
    varchar id PK
    varchar product_id FK
    varchar name
    integer sort_order
    timestamp created_at
  }
  product_option_values {
    varchar id PK
    varchar option_id FK
    varchar value
    integer sort_order
    timestamp created_at
  }
  variant_option_values {
    varchar id PK
    varchar variant_id FK
    varchar option_value_id FK
  }
  product_images {
    varchar id PK
    varchar product_id FK
    varchar variant_id FK
    varchar image_url
    integer sort_order
    timestamp created_at
  }
  products {
    varchar id PK
    varchar name
    varchar slug UK
    text description
    numeric price
    numeric compare_price
    varchar sku UK
    json images
    varchar thumbnail_url
    varchar category_id FK
    varchar brand_id FK
    boolean is_featured
    boolean is_active
    varchar status
    timestamp created_at
    timestamp updated_at
  }
  refresh_tokens {
    varchar id PK
    varchar user_id FK
    varchar token_hash
    timestamp expires_at
    timestamp revoked_at
    timestamp created_at
  }
  reviews {
    varchar id PK
    varchar product_id FK
    varchar user_id FK
    integer rating
    text comment
    enum status
    timestamp created_at
  }
  settings {
    varchar id PK
    varchar key UK
    text value
    timestamp updated_at
  }
  user_addresses {
    varchar id PK
    varchar user_id FK
    varchar label
    varchar full_name
    varchar phone
    varchar province
    varchar district
    varchar ward
    varchar street
    boolean is_default
    timestamp created_at
    timestamp updated_at
  }
  users {
    varchar staff_role_id FK
    varchar id PK
    varchar email UK
    varchar password
    varchar full_name
    varchar phone
    varchar avatar
    enum role
    boolean is_active
    timestamp created_at
    timestamp updated_at
  }
  vouchers {
    varchar id PK
    varchar code UK
    varchar description
    enum type
    numeric value
    numeric min_order_amount
    numeric max_discount
    integer usage_limit
    integer used_count
    timestamp starts_at
    timestamp expires_at
    boolean is_active
    timestamp created_at
  }
  suppliers {
    varchar id PK
    varchar name UK
    varchar contact_name
    varchar phone
    varchar email
    text address
    text note
    boolean is_active
    timestamp created_at
    timestamp updated_at
  }
  inventories {
    varchar variant_id PK, FK
    varchar supplier_id FK
    integer quantity
    numeric purchase_price
    timestamp updated_at
  }
  inventory_receipts {
    varchar id PK
    varchar variant_id FK
    varchar supplier_id FK
    integer quantity
    numeric purchase_price
    text note
    varchar created_by FK
    timestamp created_at
  }
  staff_roles {
    varchar id PK
    varchar name UK
    text description
    json permissions
    timestamp created_at
    timestamp updated_at
  }
```

## 2. Flowchart: đặt hàng

```mermaid
flowchart TD
  A["Chọn biến thể, thêm giỏ<br/>(khách đã đăng nhập)"] --> B["Checkout: địa chỉ, voucher,<br/>phương thức thanh toán"]
  B --> C{"Hàng, tồn kho,<br/>voucher hợp lệ?"}
  C -- "Không" --> E["Báo lỗi"]
  C -- "Có" --> D["Tổng = tạm tính − giảm giá + phí ship"]
  D --> F["Tạo đơn pending<br/>ghi lượt voucher, xóa giỏ<br/>KHÔNG trừ kho"]
  F --> G["Khởi tạo thanh toán"]
```

## 3. Flowchart: duyệt đơn

```mermaid
flowchart TD
  A["Đơn pending"] --> B["Nhân viên duyệt, hoặc tự động<br/>khi thanh toán thành công"]
  B --> C{"Mọi biến thể còn đủ tồn?"}
  C -- "Không" --> D["Từ chối duyệt,<br/>giữ nguyên dữ liệu"]
  C -- "Có" --> E["Trừ tồn kho"]
  E --> F["Đơn chuyển confirmed,<br/>ghi lịch sử"]
  F --> G["Lập và lưu hóa đơn"]
  G --> H["Xem, in hóa đơn"]
```

## 4. Flowchart: hủy đơn

```mermaid
flowchart TD
  A["Yêu cầu hủy"] --> B{"Người yêu cầu được phép hủy<br/>đơn ở trạng thái này?"}
  B -- "Không" --> X["Từ chối"]
  B -- "Có" --> C{"Đơn đã bị trừ kho?"}
  C -- "Đã trừ" --> D["Hoàn tồn kho"]
  D --> E["Đánh dấu hóa đơn đã hủy"]
  E --> F["Đơn chuyển cancelled,<br/>ghi lý do, lịch sử"]
  C -- "Chưa trừ" --> F
```

## 5. Flowchart: thanh toán

Thanh toán trực tuyến hoặc chuyển khoản được xác nhận sẽ gọi quy trình duyệt đơn ở mục 3. Thanh toán thất bại không đụng đến kho.

```mermaid
flowchart TD
  A["Đơn mới pending"] --> B{"Phương thức?"}
  B -- "COD" --> C1["unpaid, thu tiền khi giao"]
  B -- "Chuyển khoản" --> C2["Hiện thông tin chuyển khoản<br/>pending"]
  B -- "VNPay, MoMo" --> C3["Chuyển sang cổng thanh toán<br/>processing"]
  C1 --> D1["Nhân viên cập nhật đã giao"]
  C2 --> D2["Nhân viên đối soát, xác nhận"]
  C3 --> D3["Nhận return hoặc IPN,<br/>kiểm tra chữ ký và số tiền"]
  D3 --> E{"Thành công?"}
  D1 --> P["paid, ghi lịch sử"]
  D2 --> P
  E -- "Có" --> P
  E -- "Không" --> F["failed, ghi lịch sử"]
  D2 --> Q{"Đơn còn pending<br/>và đủ hàng?"}
  E -- "Có" --> Q
  Q -- "Có" --> R["Duyệt tự động: mục 3"]
  Q -- "Không" --> W["Giữ trạng thái đơn,<br/>cảnh báo nếu thiếu hàng hoặc đã hủy"]
```

## 6. Vòng đời trạng thái đơn hàng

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
