# 7. Thiết kế cơ sở dữ liệu

Hệ quản trị CSDL: **PostgreSQL** (bản 16 trong Docker Compose). Lược đồ khai báo bằng Drizzle ORM tại `backend/src/database/schema/`. Tổng cộng **29 bảng** và **39 khóa ngoại**.

## 7.1. Từ kho dữ liệu đến bảng

Mỗi kho dữ liệu trong [DFD mức đỉnh](05-dfd-muc-dinh.md) được chuẩn hóa thành một hoặc nhiều bảng: thuộc tính lặp (dòng hàng, địa chỉ, tin nhắn, lịch sử) tách thành bảng con; quan hệ nhiều–nhiều (biến thể – giá trị thuộc tính) tách qua bảng trung gian.

| Kho dữ liệu | Bảng |
|---|---|
| D1 Người dùng | `users`, `user_addresses`, `staff_roles` |
| D2 Phiên đăng nhập | `refresh_tokens` |
| D3 Hàng hóa | `categories`, `brands`, `products`, `product_variants`, `product_options`, `product_option_values`, `variant_option_values`, `product_images` |
| D4 Khuyến mãi | `vouchers` |
| D5 Giỏ hàng | `carts`, `cart_items` |
| D6 Đơn hàng | `orders`, `order_items`, `order_status_history` |
| D7 Thanh toán | `payments`, `payment_history` |
| D8 Hóa đơn | `invoices` |
| D9 Đánh giá | `reviews` |
| D10 Hội thoại | `conversations`, `chat_messages` |
| D11 Thông báo | `notifications` |
| D12 Cấu hình | `settings` |
| D13 Nhà cung cấp | `suppliers` |
| D14 Kho hàng | `inventories`, `inventory_receipts` |

## 7.2. Lược đồ quan hệ tổng thể

Hình dưới chỉ vẽ bảng và quan hệ; thuộc tính xem ở các hình theo nhóm và mục 7.5.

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
```

## 7.3. Lược đồ theo nhóm

### Hàng hóa (D3)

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
```

### Kho hàng và nhà cung cấp (D13, D14)

```mermaid
erDiagram
  suppliers |o--o{ inventories : "cung cấp gần nhất"
  product_variants ||--o| inventories : "tồn kho"
  product_variants ||--o{ inventory_receipts : "được nhập"
  suppliers ||--o{ inventory_receipts : "giao hàng"
  users |o--o{ inventory_receipts : "lập phiếu"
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
```

### Giỏ hàng, đơn hàng, hóa đơn, thanh toán (D4–D8)

```mermaid
erDiagram
  users ||--o| carts : "có"
  carts ||--o{ cart_items : "chứa"
  users ||--o{ orders : "đặt"
  vouchers |o--o{ orders : "áp dụng"
  orders ||--|{ order_items : "gồm"
  orders ||--o{ order_status_history : "có lịch sử"
  orders ||--o{ payments : "được thanh toán"
  payments ||--o{ payment_history : "có lịch sử"
  orders ||--o| invoices : "được lập hóa đơn"
  users ||--o{ invoices : "là người mua"
  users |o--o{ invoices : "duyệt, lập"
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
  users {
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
```

### Tài khoản và chăm sóc khách hàng (D1, D2, D9–D12)

```mermaid
erDiagram
  users ||--o{ user_addresses : "lưu"
  users ||--o{ refresh_tokens : "đăng nhập"
  users ||--o{ reviews : "viết"
  users ||--o{ notifications : "nhận"
  users |o--o{ conversations : "khách mở"
  users |o--o{ conversations : "nhân viên phụ trách"
  conversations ||--o{ chat_messages : "gồm"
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
  notifications {
    varchar id PK
    varchar user_id FK
    varchar title
    text body
    boolean is_read
    timestamp created_at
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
```

## 7.4. Quy ước và ràng buộc

- **PK**: khóa chính, đều là chuỗi UUID do ứng dụng sinh. **UK**: giá trị duy nhất, được CSDL ràng buộc.
- **FK**: khóa ngoại được khai báo trong CSDL (39 khóa, liệt kê ở mục dưới).
- Hai liên hệ **không** khai báo khóa ngoại:
  - `orders.voucher_code` ghi lại mã khuyến mãi đã dùng (liên hệ logic với `vouchers.code`). Đây là bản chụp: quản trị viên vẫn xóa được mã cũ và đơn vẫn giữ nguyên. `invoices.voucher_code` cũng vậy.
  - `chat_messages.sender_id` có thể là mã người dùng, mã khách vãng lai hoặc `system-auto-reply` (tin trả lời tự động).
- `invoices` lưu bản chụp người mua, người duyệt và dòng hàng (cột `items` kiểu JSON) để hóa đơn không đổi sau khi lập; sau đó ứng dụng chỉ cập nhật `status`, `voided_at`, `void_reason`. Mã sản phẩm, biến thể trong `items` không phải khóa ngoại. Ngoại lệ duy nhất: khi tài khoản người duyệt bị xóa, CSDL đặt `issued_by` về trống, còn `issued_by_name` giữ nguyên.
- `order_items` lưu lại tên, mã, giá tại thời điểm đặt để đơn cũ không đổi khi sản phẩm bị sửa; vì vậy đây là dư thừa có chủ đích. `products.price` cũng tồn tại song song với giá của biến thể; số liệu bán hàng lấy theo biến thể. Số lượng tồn **không** lưu ở `products` hay `product_variants` mà chỉ ở `inventories`.
- CSDL ràng buộc số tồn không âm và số lượng nhập lớn hơn 0. Các quy tắc còn lại, như số sao 1–5, được kiểm tra ở ứng dụng.
- Cột "Mặc định" ghi giá trị mặc định khai báo trong lược đồ; `updated_at` được ứng dụng cập nhật khi sửa bản ghi.
- Cột thời gian lưu giờ UTC (CSDL đặt múi giờ UTC); giao diện và báo cáo tính ngày theo giờ Việt Nam.

### Khóa ngoại và quy tắc khi xóa

- **CASCADE**: bản ghi con thuộc hẳn về bản ghi cha nên bị xóa cùng.
- **SET NULL**: bản ghi con được giữ, cột tham chiếu để trống.
- **RESTRICT**: CSDL từ chối xóa bản ghi cha khi còn bản ghi con; dùng cho dữ liệu lịch sử bán hàng.

| Cột | Tham chiếu | Khi xóa |
|---|---|---|
| `categories.parent_id` | `categories.id` | SET NULL |
| `products.category_id` | `categories.id` | SET NULL |
| `products.brand_id` | `brands.id` | SET NULL |
| `product_variants.product_id` | `products.id` | CASCADE |
| `product_options.product_id` | `products.id` | CASCADE |
| `product_option_values.option_id` | `product_options.id` | CASCADE |
| `variant_option_values.variant_id` | `product_variants.id` | CASCADE |
| `variant_option_values.option_value_id` | `product_option_values.id` | CASCADE |
| `product_images.product_id` | `products.id` | CASCADE |
| `product_images.variant_id` | `product_variants.id` | CASCADE |
| `user_addresses.user_id` | `users.id` | CASCADE |
| `refresh_tokens.user_id` | `users.id` | CASCADE |
| `carts.user_id` | `users.id` | CASCADE |
| `cart_items.cart_id` | `carts.id` | CASCADE |
| `cart_items.product_id` | `products.id` | CASCADE |
| `cart_items.variant_id` | `product_variants.id` | CASCADE |
| `orders.user_id` | `users.id` | RESTRICT |
| `order_items.order_id` | `orders.id` | CASCADE |
| `order_items.product_id` | `products.id` | RESTRICT |
| `order_items.variant_id` | `product_variants.id` | SET NULL |
| `order_status_history.order_id` | `orders.id` | CASCADE |
| `payments.order_id` | `orders.id` | RESTRICT |
| `payment_history.payment_id` | `payments.id` | CASCADE |
| `invoices.order_id` | `orders.id` | RESTRICT |
| `invoices.customer_id` | `users.id` | RESTRICT |
| `invoices.issued_by` | `users.id` | SET NULL |
| `reviews.product_id` | `products.id` | CASCADE |
| `reviews.user_id` | `users.id` | RESTRICT |
| `notifications.user_id` | `users.id` | CASCADE |
| `conversations.customer_id` | `users.id` | CASCADE |
| `conversations.assigned_staff_id` | `users.id` | SET NULL |
| `chat_messages.conversation_id` | `conversations.id` | CASCADE |
| `chat_messages.product_id` | `products.id` | SET NULL |
| `users.staff_role_id` | `staff_roles.id` | RESTRICT |
| `inventories.variant_id` | `product_variants.id` | CASCADE |
| `inventories.supplier_id` | `suppliers.id` | RESTRICT |
| `inventory_receipts.variant_id` | `product_variants.id` | CASCADE |
| `inventory_receipts.supplier_id` | `suppliers.id` | RESTRICT |
| `inventory_receipts.created_by` | `users.id` | SET NULL |

Ứng dụng xử lý trước để người dùng không gặp lỗi của CSDL:

- **Xóa người dùng:** tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn chỉ bị vô hiệu hóa.
- **Xóa sản phẩm:** sản phẩm đã có trong đơn hàng chỉ chuyển sang trạng thái lưu trữ (`archived`); sản phẩm chưa có đơn mới bị xóa cùng biến thể, ảnh, đánh giá.
- **Sửa sản phẩm:** biến thể còn trong biểu mẫu giữ nguyên mã nên giỏ hàng và đơn cũ không mất liên kết. Biến thể bị bỏ thì dòng đơn cũ có `variant_id` trống nhưng còn tên và SKU; đơn chờ duyệt chứa dòng này không duyệt được (coi như hết hàng), và khi hủy đơn đã duyệt thì phần hàng đó không được hoàn vào kho.

## 7.5. Mô tả bảng và thuộc tính

### 7.5.1. `users` – Tài khoản người dùng (kho D1)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `email` | varchar(255) | UK | Có |  | Email đăng nhập |
| `password` | varchar(255) |  | Có |  | Mật khẩu đã băm (bcrypt) |
| `full_name` | varchar(255) |  | Có |  | Họ tên |
| `phone` | varchar(20) |  | Không |  | Số điện thoại |
| `avatar` | varchar(500) |  | Không |  | Đường dẫn ảnh đại diện |
| `role` | enum: admin, staff, customer |  | Có | 'customer' | Vai trò, quyết định quyền và giao diện |
| `staff_role_id` | varchar(36) | FK → `staff_roles.id` (không cho xóa vai trò đang dùng) | Không |  | Vai trò nhân viên tự tạo; để trống là toàn quyền bán hàng |
| `is_active` | boolean |  | Có | true | Tài khoản còn được đăng nhập (false là bị khóa) |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.2. `user_addresses` – Sổ địa chỉ giao hàng của người dùng (kho D1)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `user_id` | varchar(36) | FK → users.id | Có |  | Chủ địa chỉ |
| `label` | varchar(50) |  | Không |  | Nhãn gợi nhớ (nhà, cơ quan…) |
| `full_name` | varchar(255) |  | Có |  | Họ tên người nhận |
| `phone` | varchar(20) |  | Có |  | Điện thoại người nhận |
| `province` | varchar(100) |  | Có |  | Tỉnh/thành |
| `district` | varchar(100) |  | Có |  | Quận/huyện |
| `ward` | varchar(100) |  | Có |  | Phường/xã |
| `street` | varchar(255) |  | Có |  | Số nhà, đường |
| `is_default` | boolean |  | Có | false | Là địa chỉ mặc định |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.3. `refresh_tokens` – Phiên làm mới đăng nhập (kho D2)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `user_id` | varchar(36) | FK → users.id | Có |  | Người dùng sở hữu phiên |
| `token_hash` | varchar(64) |  | Có |  | Giá trị băm SHA-256 của mã làm mới |
| `expires_at` | timestamp |  | Có |  | Thời điểm hết hạn |
| `revoked_at` | timestamp |  | Không |  | Thời điểm bị thu hồi (trống là chưa) |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.4. `categories` – Danh mục hàng, có thể phân cấp (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `name` | varchar(255) |  | Có |  | Tên danh mục |
| `slug` | varchar(255) | UK | Có |  | Chuỗi định danh trên đường dẫn |
| `description` | text |  | Không |  | Mô tả |
| `image` | varchar(500) |  | Không |  | Ảnh danh mục |
| `parent_id` | varchar(36) | FK → categories.id | Không |  | Danh mục cha |
| `sort_order` | integer |  | Không | 0 | Thứ tự hiển thị |
| `is_active` | boolean |  | Có | true | Đang sử dụng |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.5. `brands` – Thương hiệu (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `name` | varchar(255) |  | Có |  | Tên thương hiệu |
| `slug` | varchar(255) | UK | Có |  | Chuỗi định danh trên đường dẫn |
| `description` | text |  | Không |  | Mô tả |
| `logo` | varchar(500) |  | Không |  | Đường dẫn logo |
| `is_active` | boolean |  | Có | true | Đang sử dụng |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.6. `products` – Sản phẩm nước hoa (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `name` | varchar(255) |  | Có |  | Tên sản phẩm |
| `slug` | varchar(255) | UK | Có |  | Chuỗi định danh trên đường dẫn |
| `description` | text |  | Không |  | Mô tả |
| `price` | numeric(12,2) |  | Có |  | Giá bán chung của sản phẩm (giá khi mua lấy theo biến thể) |
| `compare_price` | numeric(12,2) |  | Không |  | Giá niêm yết để so sánh |
| `sku` | varchar(100) | UK | Không |  | Mã hàng của sản phẩm |
| `images` | json |  | Không | [] | Danh sách đường dẫn ảnh |
| `thumbnail_url` | varchar(500) |  | Không |  | Ảnh đại diện |
| `category_id` | varchar(36) | FK → categories.id | Không |  | Danh mục |
| `brand_id` | varchar(36) | FK → brands.id | Không |  | Thương hiệu |
| `is_featured` | boolean |  | Không | false | Sản phẩm nổi bật |
| `is_active` | boolean |  | Có | true | Đang kinh doanh |
| `status` | varchar(20) |  | Có | 'active' | Trạng thái: draft, active, out_of_stock, archived |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.7. `product_variants` – Biến thể bán thực tế (ví dụ từng dung tích) (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm |
| `sku` | varchar(100) | UK | Có |  | Mã hàng của biến thể |
| `price` | numeric(12,2) |  | Có |  | Giá bán |
| `compare_price` | numeric(12,2) |  | Không |  | Giá so sánh |
| `price_mode` | varchar(10) |  | Có | 'manual' | Cách tính giá bán: `manual` (nhập tay) hoặc `percent` (giá mua cộng phần trăm lãi) |
| `markup_percent` | numeric(7,2) |  | Không |  | Phần trăm lãi trên giá mua, dùng khi `price_mode` là `percent` |
| `weight` | numeric(10,2) |  | Không |  | Khối lượng |
| `is_active` | boolean |  | Có | true | Đang bán |
| `image_url` | varchar(500) |  | Không |  | Ảnh biến thể |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.8. `product_options` – Thuộc tính tạo biến thể (ví dụ Dung tích) (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm |
| `name` | varchar(100) |  | Có |  | Tên thuộc tính |
| `sort_order` | integer |  | Có | 0 | Thứ tự hiển thị |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.9. `product_option_values` – Giá trị của thuộc tính (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `option_id` | varchar(36) | FK → product_options.id | Có |  | Thuộc tính |
| `value` | varchar(100) |  | Có |  | Giá trị |
| `sort_order` | integer |  | Có | 0 | Thứ tự hiển thị |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.10. `variant_option_values` – Gắn biến thể với giá trị thuộc tính (quan hệ nhiều–nhiều) (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `variant_id` | varchar(36) | FK → product_variants.id | Có |  | Biến thể |
| `option_value_id` | varchar(36) | FK → product_option_values.id | Có |  | Giá trị thuộc tính |

Ràng buộc duy nhất trên cặp (`variant_id`, `option_value_id`).

### 7.5.11. `product_images` – Ảnh của sản phẩm, biến thể (kho D3)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm |
| `variant_id` | varchar(36) | FK → product_variants.id | Không |  | Biến thể (nếu ảnh riêng) |
| `image_url` | varchar(500) |  | Có |  | Đường dẫn ảnh |
| `sort_order` | integer |  | Có | 0 | Thứ tự hiển thị |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.12. `vouchers` – Mã khuyến mãi (kho D4)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `code` | varchar(50) | UK | Có |  | Mã khách nhập |
| `description` | varchar(500) |  | Không |  | Mô tả |
| `type` | enum: percentage, fixed |  | Có |  | Kiểu giảm: phần trăm hoặc số tiền cố định |
| `value` | numeric(12,2) |  | Có |  | Giá trị giảm |
| `min_order_amount` | numeric(12,2) |  | Không |  | Giá trị đơn tối thiểu |
| `max_discount` | numeric(12,2) |  | Không |  | Mức giảm tối đa |
| `usage_limit` | integer |  | Không |  | Số lượt dùng tối đa |
| `used_count` | integer |  | Không | 0 | Số lượt đã dùng |
| `starts_at` | timestamp |  | Không |  | Bắt đầu hiệu lực |
| `expires_at` | timestamp |  | Không |  | Hết hiệu lực |
| `is_active` | boolean |  | Có | true | Đang áp dụng |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.13. `carts` – Giỏ hàng, mỗi người dùng một giỏ (kho D5)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `user_id` | varchar(36) | FK → users.id, UK | Có |  | Chủ giỏ hàng |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.14. `cart_items` – Dòng hàng trong giỏ (kho D5)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `cart_id` | varchar(36) | FK → carts.id | Có |  | Giỏ hàng |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm |
| `variant_id` | varchar(36) | FK → product_variants.id | Có |  | Biến thể |
| `quantity` | integer |  | Có | 1 | Số lượng |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.15. `orders` – Đơn hàng (kho D6)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `order_number` | varchar(50) | UK | Có |  | Mã đơn hiển thị |
| `user_id` | varchar(36) | FK → users.id | Có |  | Khách đặt hàng |
| `status` | enum: pending, confirmed, processing, shipped, delivered, cancelled |  | Có | 'pending' | Trạng thái đơn |
| `subtotal` | numeric(12,2) |  | Có |  | Tạm tính |
| `discount` | numeric(12,2) |  | Không | '0' | Số tiền giảm |
| `shipping_fee` | numeric(12,2) |  | Không | '0' | Phí vận chuyển |
| `total` | numeric(12,2) |  | Có |  | Tổng thanh toán |
| `shipping_address` | json |  | Không |  | Thông tin người nhận và địa chỉ tại thời điểm đặt |
| `note` | text |  | Không |  | Ghi chú của khách |
| `voucher_code` | varchar(50) |  | Không |  | Mã khuyến mãi đã dùng (bản chụp, không có khóa ngoại) |
| `payment_method` | varchar(50) |  | Không | 'cod' | Phương thức: cod, bank_transfer, vnpay, momo |
| `payment_status` | enum: unpaid, pending, processing, paid, failed, cancelled, refunded |  | Có | 'unpaid' | Trạng thái thanh toán của đơn |
| `cancel_reason` | text |  | Không |  | Lý do hủy |
| `stock_deducted` | boolean |  | Có | false | Đúng khi hàng của đơn đang được trừ khỏi kho |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.16. `order_items` – Dòng hàng của đơn; lưu bản chụp tên, mã, giá tại thời điểm đặt (kho D6)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `order_id` | varchar(36) | FK → orders.id | Có |  | Đơn hàng |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm |
| `variant_id` | varchar(36) | FK → product_variants.id | Không |  | Biến thể |
| `variant_name` | varchar(255) |  | Không |  | Tên biến thể |
| `sku` | varchar(100) |  | Không |  | Mã hàng |
| `product_name` | varchar(255) |  | Có |  | Tên sản phẩm |
| `product_image` | varchar(500) |  | Không |  | Ảnh sản phẩm |
| `quantity` | numeric(10,0) |  | Có |  | Số lượng |
| `unit_price` | numeric(12,2) |  | Có |  | Đơn giá |
| `total_price` | numeric(12,2) |  | Có |  | Thành tiền |

### 7.5.17. `order_status_history` – Lịch sử trạng thái đơn (kho D6)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `order_id` | varchar(36) | FK → orders.id | Có |  | Đơn hàng |
| `status` | enum: pending, confirmed, processing, shipped, delivered, cancelled |  | Có |  | Trạng thái được ghi nhận |
| `note` | text |  | Không |  | Ghi chú |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.18. `payments` – Giao dịch thanh toán (kho D7)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `order_id` | varchar(36) | FK → orders.id | Có |  | Đơn hàng |
| `payment_method` | varchar(32) |  | Có |  | Phương thức: COD, BANK_TRANSFER, VNPAY, MOMO |
| `payment_status` | enum: PENDING, PROCESSING, PAID, FAILED, CANCELLED, REFUNDED |  | Có | 'PENDING' | Trạng thái giao dịch |
| `amount` | numeric(12,2) |  | Có |  | Số tiền |
| `transaction_id` | varchar(100) |  | Không |  | Mã tham chiếu giao dịch của hệ thống |
| `gateway_transaction_id` | varchar(255) |  | Không |  | Mã giao dịch phía cổng thanh toán |
| `gateway_response` | json |  | Không |  | Dữ liệu cổng trả về |
| `idempotency_key` | varchar(64) |  | Không |  | Khóa chống khởi tạo trùng |
| `paid_at` | timestamp |  | Không |  | Thời điểm thanh toán |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.19. `payment_history` – Lịch sử trạng thái giao dịch (kho D7)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `payment_id` | varchar(36) | FK → payments.id | Có |  | Giao dịch |
| `status` | enum: PENDING, PROCESSING, PAID, FAILED, CANCELLED, REFUNDED |  | Có |  | Trạng thái |
| `message` | text |  | Không |  | Diễn giải |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.20. `invoices` – Hóa đơn bán hàng; bản chụp tại thời điểm duyệt đơn (kho D8)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `invoice_number` | varchar(50) | UK | Có |  | Số hóa đơn (HD kèm phần số của mã đơn) |
| `order_id` | varchar(36) | FK → orders.id, UK | Có |  | Đơn hàng được lập hóa đơn |
| `order_number` | varchar(50) |  | Có |  | Mã đơn (bản chụp) |
| `customer_id` | varchar(36) | FK → users.id | Có |  | Khách mua |
| `customer_name` | varchar(255) |  | Không |  | Tên người mua |
| `customer_phone` | varchar(50) |  | Không |  | Điện thoại người mua |
| `customer_email` | varchar(255) |  | Không |  | Email người mua |
| `customer_address` | text |  | Không |  | Địa chỉ nhận hàng |
| `items` | json |  | Có |  | Mảng dòng hàng: mã sản phẩm, biến thể, tên, SKU, số lượng, đơn giá, thành tiền |
| `subtotal` | numeric(12,2) |  | Có |  | Tạm tính |
| `discount` | numeric(12,2) |  | Có | '0' | Số tiền giảm |
| `shipping_fee` | numeric(12,2) |  | Có | '0' | Phí vận chuyển |
| `total` | numeric(12,2) |  | Có |  | Tổng tiền |
| `voucher_code` | varchar(50) |  | Không |  | Mã khuyến mãi đã dùng |
| `payment_method` | varchar(50) |  | Không |  | Phương thức thanh toán |
| `payment_status` | varchar(20) |  | Không |  | Trạng thái thanh toán lúc lập |
| `status` | enum: issued, void |  | Có | 'issued' | Còn hiệu lực (issued) hoặc đã hủy (void) |
| `issued_by` | varchar(36) | FK → users.id | Không |  | Người duyệt đơn; trống nếu duyệt tự động sau thanh toán |
| `issued_by_name` | varchar(255) |  | Không |  | Tên người duyệt (bản chụp) |
| `issued_at` | timestamp |  | Có | now() | Thời điểm lập; dùng để lọc hóa đơn |
| `voided_at` | timestamp |  | Không |  | Thời điểm hủy hóa đơn |
| `void_reason` | text |  | Không |  | Lý do hủy |

### 7.5.21. `reviews` – Đánh giá sản phẩm (kho D9)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `product_id` | varchar(36) | FK → products.id | Có |  | Sản phẩm được đánh giá |
| `user_id` | varchar(36) | FK → users.id | Có |  | Người đánh giá |
| `rating` | integer |  | Có |  | Số sao 1–5 (kiểm tra ở tầng ứng dụng) |
| `comment` | text |  | Không |  | Nội dung |
| `status` | enum: pending, approved, rejected |  | Có | 'approved' | Trạng thái duyệt |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.22. `conversations` – Cuộc trò chuyện hỗ trợ (kho D10)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `customer_id` | varchar(36) | FK → users.id | Không |  | Khách đã đăng nhập (trống nếu khách vãng lai) |
| `guest_id` | varchar(36) |  | Không |  | Mã nhận diện khách vãng lai |
| `assigned_staff_id` | varchar(36) | FK → users.id | Không |  | Nhân viên phụ trách |
| `status` | enum: open, closed |  | Không | 'open' | Đang mở hoặc đã đóng |
| `last_message_at` | timestamp |  | Không |  | Thời điểm tin nhắn cuối |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.23. `chat_messages` – Tin nhắn (kho D10)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `conversation_id` | varchar(36) | FK → conversations.id | Có |  | Cuộc trò chuyện |
| `sender_id` | varchar(36) |  | Có |  | Mã người gửi (người dùng hoặc khách vãng lai) |
| `sender_role` | enum: customer, admin, staff |  | Có |  | Vai trò người gửi |
| `content` | text |  | Không |  | Nội dung |
| `image_url` | varchar(500) |  | Không |  | Ảnh gửi kèm |
| `product_id` | varchar(36) | FK → products.id | Không |  | Sản phẩm gửi kèm |
| `is_read` | boolean |  | Không | false | Đã đọc |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.24. `notifications` – Thông báo trong ứng dụng (kho D11)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `user_id` | varchar(36) | FK → users.id | Có |  | Người nhận |
| `title` | varchar(255) |  | Có |  | Tiêu đề |
| `body` | text |  | Không |  | Nội dung |
| `is_read` | boolean |  | Không | false | Đã đọc |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |

### 7.5.25. `settings` – Cấu hình dạng khóa – giá trị (kho D12)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `key` | varchar(100) | UK | Có |  | Tên cấu hình |
| `value` | text |  | Không |  | Giá trị |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.26. `staff_roles` – Vai trò nhân viên và quyền được cấp (kho D1)

Bảng `users` tham chiếu bảng này qua `staff_role_id` (một vai trò gán cho nhiều tài khoản).

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `name` | varchar(100) | UK | Có |  | Tên vai trò |
| `description` | text |  | Không |  | Mô tả |
| `permissions` | json |  | Có | [] | Danh sách mã quyền được tick |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.27. `suppliers` – Nhà cung cấp (kho D13)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `name` | varchar(255) | UK | Có |  | Tên nhà cung cấp |
| `contact_name` | varchar(150) |  | Không |  | Người liên hệ |
| `phone` | varchar(30) |  | Không |  | Số điện thoại |
| `email` | varchar(255) |  | Không |  | Email |
| `address` | text |  | Không |  | Địa chỉ |
| `note` | text |  | Không |  | Ghi chú |
| `is_active` | boolean |  | Có | true | Còn hợp tác |
| `created_at` | timestamp |  | Có | now() | Thời điểm tạo |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.28. `inventories` – Kho hàng: nơi duy nhất lưu số lượng tồn, mỗi biến thể một dòng (kho D14)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `variant_id` | varchar(36) | PK, FK → product_variants.id | Có |  | Biến thể |
| `supplier_id` | varchar(36) | FK → suppliers.id | Không |  | Nhà cung cấp của lần nhập gần nhất |
| `quantity` | integer |  | Có | 0 | Số lượng tồn, ràng buộc không âm |
| `purchase_price` | numeric(12,2) |  | Không |  | Giá mua của lần nhập gần nhất |
| `updated_at` | timestamp |  | Có | now() | Thời điểm cập nhật gần nhất |

### 7.5.29. `inventory_receipts` – Phiếu nhập hàng, mỗi lần nhập một biến thể (kho D14)

| Thuộc tính | Kiểu | Khóa | Bắt buộc | Mặc định | Ý nghĩa |
|---|---|---|---|---|---|
| `id` | varchar(36) | PK | Có |  | Mã định danh (UUID) |
| `variant_id` | varchar(36) | FK → product_variants.id | Có |  | Biến thể được nhập |
| `supplier_id` | varchar(36) | FK → suppliers.id | Có |  | Nhà cung cấp |
| `quantity` | integer |  | Có |  | Số lượng nhập, ràng buộc lớn hơn 0 |
| `purchase_price` | numeric(12,2) |  | Có |  | Giá mua một đơn vị |
| `note` | text |  | Không |  | Ghi chú |
| `created_by` | varchar(36) | FK → users.id | Không |  | Người lập phiếu |
| `created_at` | timestamp |  | Có | now() | Thời điểm nhập |

## 7.6. Script SQL

| Tệp | Nội dung |
|---|---|
| `database/perfume_store.sql` | **Tệp nộp:** cấu trúc đầy đủ (29 bảng, kiểu enum, khóa, ràng buộc) và dữ liệu demo cho mọi bảng |
| `backend/src/database/migrations/0000_init.sql` | Chỉ cấu trúc; lệnh `db:migrate` dùng tệp này |

Cả hai chỉ chạy trên CSDL rỗng. Cách nạp xem [mục 9.4](09-cai-dat.md#94-hướng-dẫn-cài-đặt-windows-powershell), cách xuất lại xem [mục 9.6](09-cai-dat.md#96-xuất-lại-script-sql).
