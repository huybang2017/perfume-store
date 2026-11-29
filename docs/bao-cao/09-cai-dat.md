# 9. Phương án cài đặt và hướng dẫn cài đặt

> **Cần kiểm tra:** các lệnh dưới đây được đối chiếu bằng cách **đọc** tệp cấu hình trong kho mã (`package.json`, `docker-compose.yml`, `.env.example`, `env.validation.ts`, `.gitignore`, `Dockerfile`), **chưa chạy thử**. Phải cài lại từ đầu trên một máy sạch bằng mã nguồn cuối trước khi nộp.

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
| B. Máy chủ bằng Docker Compose | `docker-compose.prod.yml` gồm PostgreSQL, Redis, backend, frontend; xem `DEPLOYMENT.md` | Triển khai thật. **Chưa được kiểm chứng** |

**Phương án chuyển đổi khi đưa vào sử dụng (đề xuất, ứng với cửa hàng giả định):** chuyển đổi **song song** trong một thời gian ngắn.

1. Chuẩn bị máy, mạng, tài khoản dịch vụ (Cloudinary, cổng thanh toán).
2. Cài đặt, tạo CSDL; nhập danh mục, thương hiệu, sản phẩm và số tồn đã kiểm kê.
3. Tạo tài khoản, phân quyền; hướng dẫn nhân viên.
4. Chạy song song cách cũ và hệ thống mới, đối chiếu đơn, tồn kho, doanh thu cuối mỗi ngày.
5. Số liệu khớp ổn định thì bỏ cách cũ; sao lưu CSDL định kỳ.

Ưu điểm của song song là còn cách cũ để quay lại khi có lỗi; nhược điểm là nhân viên phải ghi hai nơi.

## 9.3. Yêu cầu phần mềm

- Node.js 20 trở lên (Dockerfile dùng Node 20) và npm.
- Docker Desktop (để chạy PostgreSQL), hoặc PostgreSQL 16 cài sẵn.
- Git, trình duyệt web.
- Tài khoản Cloudinary nếu cần tải ảnh lên.

## 9.4. Hướng dẫn cài đặt (Windows, PowerShell)

Chạy từ thư mục gốc của dự án.

**Bước 1 – Khởi động PostgreSQL.** Tệp `docker-compose.yml` hiện chỉ bật dịch vụ `postgres`; Redis đang bị đóng chú thích.

```powershell
docker compose up -d postgres
```

**Bước 2 – Tạo tệp cấu hình backend.**

```powershell
Copy-Item .env.example backend\.env
```

Mở `backend\.env` và sửa:

| Biến | Yêu cầu |
|---|---|
| `DATABASE_URL` | Phải khớp `docker-compose.yml`: `postgresql://perfume:perfume@localhost:5432/perfume_store`. Giá trị trong `.env.example` là của dự án cũ và **không khớp** |
| `JWT_SECRET` | Bắt buộc, ít nhất 32 ký tự |
| `FRONTEND_URL` | Bắt buộc, `http://localhost:3000` khi chạy máy cá nhân |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Bắt buộc **không được để trống**, nếu trống backend không khởi động. Dùng thông tin thật để tải ảnh; giá trị tạm chỉ giúp khởi động, tải ảnh sẽ lỗi |
| `VNPAY_*`, `MOMO_*` | Tùy chọn; xem `docs/PAYMENT_STAGING.md`. Lưu ý tệp đó còn mô tả việc trừ kho khi tạo đơn, theo thiết kế cũ |
| `SMTP_*`, `STRIPE_*` | Tùy chọn |
| `BANK_NAME`, `BANK_ACCOUNT`, `BANK_HOLDER` | Thông tin hiển thị khi chọn chuyển khoản; giá trị mẫu cần sửa |

Không đưa tệp `.env` lên kho mã hoặc vào gói nộp bài nếu chứa khóa thật.

**Bước 3 – Cài thư viện backend.** Thư mục `backend/` kèm tệp khóa của pnpm; hướng dẫn này dùng npm nên phiên bản thư viện con có thể khác tệp khóa.

```powershell
cd backend
```

```powershell
npm install
```

**Bước 4 – Tạo bảng.**

```powershell
npm run db:push
```

Nếu báo thiếu địa chỉ CSDL, đặt biến cho phiên PowerShell rồi chạy lại:

```powershell
$env:DATABASE_URL = "postgresql://perfume:perfume@localhost:5432/perfume_store"
```

Không dùng `npm run db:migrate` trên bản sao mới của kho mã: `.gitignore` loại các tệp `.sql` trong `migrations/`, chỉ còn thư mục `meta/`, nên lệnh này không có tệp để chạy.

Bước này tạo cả bảng `invoices` và cột `orders.stock_deducted`. Nên dùng **CSDL mới**: đơn tạo bằng phiên bản cũ đã bị trừ kho lúc đặt nhưng cột mới mặc định là chưa trừ, nên duyệt hoặc hủy các đơn đó sẽ làm sai tồn kho.

**Bước 5 – Nạp dữ liệu mẫu.**

```powershell
npm run db:seed
```

```powershell
npm run db:seed:perfumes
```

- Lệnh đầu tạo tài khoản quản trị, mã giảm giá và cấu hình mẫu. Email, mật khẩu thử được in ra màn hình (khai báo trong `backend/src/database/seeders/seed.ts`).
- Lệnh sau nạp 60 sản phẩm nước hoa (20 Nam, 20 Nữ, 20 Unisex), mỗi sản phẩm hai biến thể. Chạy lại lệnh này sẽ xóa và tạo lại biến thể của 60 sản phẩm đó, nên không chạy trên dữ liệu đang dùng.
- `seed.ts` tại thời điểm viết còn dữ liệu của dự án quần áo cũ (một áo thun, tên cửa hàng cũ) và chưa tạo tài khoản nhân viên, khách hàng. Cần sửa hoặc dọn trước khi demo.

**Bước 6 – Chạy backend.** Giữ cửa sổ này mở.

```powershell
npm run start:dev
```

- API: `http://localhost:4000/api/v1`
- Kiểm tra hoạt động: `http://localhost:4000/api/v1/health`
- Tài liệu API (khi không ở chế độ production): `http://localhost:4000/api/docs`

Không có Redis, ứng dụng được viết để chuyển sang bộ nhớ đệm trong tiến trình.

**Bước 7 – Chạy frontend** ở cửa sổ PowerShell khác, từ thư mục gốc.

```powershell
cd frontend
```

```powershell
npm install
```

```powershell
npm run dev
```

Mở `http://localhost:3000`. Chạy trên máy cá nhân **không cần** tệp `.env.local`: mặc định frontend gọi `/api/v1` và chuyển tiếp đến `http://localhost:4000`. Nếu backend ở địa chỉ khác, tự tạo `frontend\.env.local` với `API_URL`, `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_WS_URL`.

**Chạy cả hai bằng một lệnh** (sau khi đã làm bước 1–5 và cài thư viện frontend), từ thư mục gốc:

```powershell
npm install
```

```powershell
npm run dev
```

Sau khi đăng nhập, quản trị viên vào `http://localhost:3000/admin/dashboard`, nhân viên bán hàng vào `http://localhost:3000/staff/dashboard` (đối chiếu với mã cuối).

## 9.5. Sự cố thường gặp

| Hiện tượng | Nguyên nhân có thể | Cách xử lý |
|---|---|---|
| `no such service: redis` | Làm theo `README.md` cũ | Chỉ chạy `postgres` như bước 1 |
| Lỗi xác thực hoặc không có CSDL | `DATABASE_URL` không khớp Docker | Sửa như bước 2 |
| Backend dừng ngay, báo biến môi trường bắt buộc | Thiếu `JWT_SECRET`, `FRONTEND_URL` hoặc biến Cloudinary | Điền đủ |
| Cổng 5432, 3000, 4000 bị chiếm | Đang có dịch vụ khác | Tắt dịch vụ đó hoặc đổi cổng và cấu hình tương ứng |
| `npm run start:prod` không tìm thấy tệp | Script trỏ `dist/src/main`, còn Dockerfile trỏ `dist/main` | Sau `npm run build`, xem vị trí `main.js` trong `dist` và chạy `node` với đường dẫn đó |

## 9.6. Xuất script SQL để nộp

Sau khi đã tạo bảng, nạp dữ liệu demo và tạo vài giao dịch, chạy từ thư mục gốc. Lệnh xuất cả cấu trúc lẫn dữ liệu; ghi tệp bên trong container rồi chép ra để tránh PowerShell đổi bảng mã.

```powershell
docker compose exec postgres pg_dump -U perfume -d perfume_store --inserts -f /tmp/perfume_store.sql
```

```powershell
docker compose cp postgres:/tmp/perfume_store.sql ./perfume_store.sql
```

Tệp xuất chứa cả mật khẩu đã băm, phiên đăng nhập và thông tin người dùng: chỉ dùng dữ liệu thử.

## 9.7. Tài liệu trong kho mã đã lỗi thời

`README.md` ở thư mục gốc vẫn mang tên **"Clothing Store"** và mô tả bán quần áo; bước chạy frontend yêu cầu chép `frontend/.env.local.example` là tệp **không tồn tại** (`DEPLOYMENT.md` cũng nhắc tệp này); lệnh bật `postgres redis` không khớp `docker-compose.yml`. Khi cài đặt, làm theo mục 9.4.
