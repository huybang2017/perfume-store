# 9. Phương án cài đặt và hướng dẫn cài đặt

> Các bước ở mục 9.4 đã được chạy thử ngày 30/11/2026 trên một bản clone mới, Windows 11, Node.js 24, pnpm 11, PostgreSQL 16 trong Docker (dùng tên container và cổng riêng để không đụng dữ liệu sẵn có). **Chưa thử** trên máy hoàn toàn mới và với PostgreSQL cài trực tiếp.

## 9.1. Kiến trúc cài đặt

```mermaid
flowchart LR
  U["Trình duyệt<br/>khách, nhân viên, quản trị"] --> F["Frontend Next.js 15<br/>cổng 3000"]
  F -->|"/api/v1 (chuyển tiếp)"| B["Backend NestJS 11<br/>cổng 4000"]
  U -.->|"WebSocket trò chuyện"| B
  B --> D[("PostgreSQL 16<br/>cổng 5432")]
  B -.->|"tùy chọn"| R[("Redis: bộ nhớ đệm")]
  B --> C["Cloudinary: lưu ảnh"]
  B <--> G["VNPay, MoMo (sandbox)"]
```

| Lớp | Công nghệ |
|---|---|
| Giao diện | Next.js 15, React 19, Redux Toolkit (RTK Query), Tailwind CSS 4 |
| Xử lý | NestJS 11, JWT, Socket.IO, Swagger |
| Truy cập dữ liệu | Drizzle ORM |
| Dữ liệu | PostgreSQL 16 |

## 9.2. Phương án cài đặt

| Phương án | Mô tả | Dùng cho |
|---|---|---|
| A. Máy cá nhân (đề xuất) | PostgreSQL chạy bằng Docker; backend và frontend chạy bằng Node.js | Phát triển, chấm đồ án |
| B. Máy chủ bằng Docker Compose | `docker-compose.prod.yml` gồm PostgreSQL, Redis, backend, frontend; xem `DEPLOYMENT.md` | Triển khai thật. **Chưa được kiểm chứng** (mới thử dựng được ảnh Docker của backend) |

**Phương án chuyển đổi khi đưa vào sử dụng (đề xuất, ứng với cửa hàng giả định):** chuyển đổi **song song** trong một thời gian ngắn.

1. Chuẩn bị máy, mạng, tài khoản dịch vụ (Cloudinary, cổng thanh toán).
2. Cài đặt, tạo CSDL; nhập danh mục, thương hiệu, sản phẩm và số tồn đã kiểm kê.
3. Tạo tài khoản, phân quyền; hướng dẫn nhân viên.
4. Chạy song song cách cũ và hệ thống mới, đối chiếu đơn, tồn kho, doanh thu cuối mỗi ngày.
5. Số liệu khớp ổn định thì bỏ cách cũ; sao lưu CSDL định kỳ.

Ưu điểm của song song là còn cách cũ để quay lại khi có lỗi; nhược điểm là nhân viên phải ghi hai nơi.

## 9.3. Yêu cầu phần mềm

- Node.js 22 trở lên (đã thử với Node.js 24).
- **pnpm 11** cho backend (`npm install -g pnpm@11`); frontend dùng npm đi kèm Node.js.
- Docker Desktop (để chạy PostgreSQL), hoặc PostgreSQL 16 cài sẵn.
- Git, trình duyệt web.
- Không cần Redis. Tài khoản Cloudinary chỉ cần khi tải ảnh lên.

## 9.4. Hướng dẫn cài đặt (Windows, PowerShell)

Tệp `readme.txt` ở thư mục gốc có cùng các bước, kèm tài khoản dùng thử. Chạy từ thư mục gốc của dự án. **CSDL phải rỗng**; CSDL tạo bằng phiên bản cũ (chưa có khóa ngoại) không nâng cấp được bằng các bước này.

**Bước 1 – Khởi động PostgreSQL.**

```powershell
docker compose up -d postgres
```

Nếu cổng 5432 đã bị chiếm, đặt `$env:POSTGRES_PORT = "5433"` trước lệnh trên và sửa cổng trong `DATABASE_URL`. Nếu máy đã có container `perfume-store-postgres` thì đó có thể là CSDL cũ có dữ liệu: sao lưu trước khi thay thế.

**Bước 2 – Tạo CSDL.** Chọn một trong hai cách.

Cách A – nạp script SQL (cấu trúc và dữ liệu demo). Chép tệp vào container rồi chạy để giữ đúng tiếng Việt:

```powershell
docker compose cp database/perfume_store.sql postgres:/tmp/perfume_store.sql
```

```powershell
docker compose exec postgres psql -v ON_ERROR_STOP=1 -U perfume -d perfume_store -f /tmp/perfume_store.sql
```

Cách B – dùng migration và seed: bỏ qua phần này, làm bước 3 và bước 4 đến sau lệnh cài thư viện, rồi chạy trong `backend/`:

```powershell
pnpm run db:migrate
```

```powershell
pnpm run db:seed
```

`db:seed` chỉ chạy khi chưa có người dùng nào và không chạy ở chế độ production. Ứng dụng lưu thời gian theo UTC: Docker đã đặt sẵn; với PostgreSQL cài trực tiếp dùng cách B, chạy thêm `ALTER DATABASE perfume_store SET timezone TO 'UTC';` (script ở cách A đã có lệnh này).

**Bước 3 – Tạo tệp cấu hình backend.**

```powershell
Copy-Item .env.example backend\.env
```

Tệp mẫu dùng được ngay với Docker ở bước 1.

| Biến | Ghi chú |
|---|---|
| `DATABASE_URL` | Mặc định `postgresql://perfume:perfume@localhost:5432/perfume_store`, khớp `docker-compose.yml` |
| `JWT_SECRET` | Bắt buộc, ít nhất 32 ký tự; đổi khi triển khai thật |
| `FRONTEND_URL` | Bắt buộc, `http://localhost:3000` khi chạy máy cá nhân |
| `CLOUDINARY_*` | Bắt buộc **không được để trống**. Giá trị mẫu là giả: ứng dụng chạy được, chỉ tải ảnh lên bị lỗi |
| `VNPAY_*`, `MOMO_*` | Tùy chọn; để trống thì thanh toán chạy ở chế độ giả lập. Xem `docs/PAYMENT_STAGING.md` (tệp đó còn mô tả việc trừ kho khi tạo đơn, theo thiết kế cũ) |
| `SMTP_*`, `STRIPE_*` | Tùy chọn |
| `BANK_NAME`, `BANK_ACCOUNT`, `BANK_HOLDER` | Thông tin hiển thị khi chọn chuyển khoản |

Không đưa tệp `.env` lên kho mã hoặc vào gói nộp bài nếu chứa khóa thật.

**Bước 4 – Cài và chạy backend.** Giữ cửa sổ này mở.

```powershell
cd backend
```

```powershell
pnpm install --frozen-lockfile
```

```powershell
pnpm run build
```

```powershell
pnpm run start:prod
```

Khi phát triển có thể dùng `pnpm run start:dev` thay cho hai lệnh cuối.

- API: `http://localhost:4000/api/v1`
- Kiểm tra hoạt động: `http://localhost:4000/api/v1/health`
- Tài liệu API (khi không ở chế độ production): `http://localhost:4000/api/docs`

Không có Redis, ứng dụng báo lỗi kết nối trong nhật ký rồi dùng bộ nhớ đệm trong tiến trình.

**Bước 5 – Cài và chạy frontend** ở cửa sổ PowerShell khác, từ thư mục gốc.

```powershell
cd frontend
```

```powershell
Copy-Item .env.local.example .env.local
```

```powershell
npm ci
```

```powershell
npm run dev
```

Mở `http://localhost:3000`; trang đăng nhập là `http://localhost:3000/auth/login`. Sau khi đăng nhập, quản trị viên vào `/admin/dashboard`, nhân viên bán hàng vào `/staff/dashboard`. Ảnh sản phẩm demo lấy từ `placehold.co` nên cần có mạng.

### Tài khoản và dữ liệu demo

Chỉ dùng để chấm bài và chạy thử trên máy cá nhân.

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Quản trị viên | `admin@perfume.test` | `Admin@123` |
| Nhân viên | `nhanvien1@perfume.test`, `nhanvien2@perfume.test` | `Staff@123` |
| Khách hàng | `khach1@perfume.test` đến `khach4@perfume.test` | `Customer@123` |

Dữ liệu gồm 60 sản phẩm (120 biến thể), 21 đơn hàng từ tháng 6 đến tháng 11/2026 (2 chờ duyệt, 1 đã duyệt, 1 đang đóng gói, 2 đang giao, 11 đã giao, 4 đã hủy), 17 hóa đơn (2 đã vô hiệu), thanh toán, lịch sử, khuyến mãi, đánh giá, giỏ hàng, địa chỉ, thông báo, hội thoại và cấu hình; bảng nào cũng có dữ liệu. Tồn kho đã trừ đúng phần của các đơn đã duyệt chưa hủy. Dữ liệu khai báo trong `backend/src/database/seeders/`.

## 9.5. Sự cố thường gặp

| Hiện tượng | Nguyên nhân có thể | Cách xử lý |
|---|---|---|
| Script SQL hoặc `db:migrate` báo đối tượng đã tồn tại | CSDL không rỗng | Dùng CSDL mới |
| `db:seed` báo CSDL đã có dữ liệu | Đã nạp script SQL hoặc đã seed | Không cần seed lại |
| Tiếng Việt bị lỗi dấu | Đưa tệp SQL qua đường ống của PowerShell | Dùng `psql -f` như bước 2 |
| `ERR_PNPM_IGNORED_BUILDS` hoặc lỗi về tệp khóa | Dùng phiên bản pnpm khác | Dùng pnpm 11 |
| Backend dừng ngay, báo biến môi trường bắt buộc | Thiếu `JWT_SECRET`, `FRONTEND_URL` hoặc biến Cloudinary | Chép lại `.env.example` |
| Cổng 5432, 3000, 4000 bị chiếm | Đang có dịch vụ khác | Tắt dịch vụ đó hoặc đổi cổng và cấu hình tương ứng |

## 9.6. Xuất lại script SQL

Khi lược đồ hoặc dữ liệu demo thay đổi: tạo CSDL rỗng, chạy `db:migrate` và `db:seed`, rồi chạy từ thư mục gốc (thay tên container nếu cần):

```powershell
$env:DB_CONTAINER = "perfume-store-postgres"; $env:DB_USER = "perfume"; $env:DB_NAME = "perfume_store"; node scripts/export-sql.mjs
```

Tệp xuất chứa toàn bộ dữ liệu, kể cả mật khẩu đã băm và thông tin người dùng: chỉ xuất từ CSDL demo.
