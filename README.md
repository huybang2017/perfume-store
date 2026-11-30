# Perfume Store

Website bán nước hoa: API NestJS và giao diện Next.js 15 (cửa hàng, khu nhân viên bán hàng, khu quản trị).

**Cài đặt, tạo CSDL và tài khoản demo: xem [readme.txt](./readme.txt).**

## Kiến trúc

- **Backend**: NestJS, Drizzle ORM, PostgreSQL, JWT/Passport, Socket.IO, Swagger. Redis không bắt buộc (không có thì dùng cache trong bộ nhớ).
- **Frontend**: Next.js 15 App Router, Redux Toolkit + RTK Query, Radix UI, Tailwind CSS
- **Tổ chức mã**: Controller → Service → Repository → Drizzle

```
├── backend/          # NestJS API (pnpm)
├── frontend/         # Next.js (npm)
├── database/         # perfume_store.sql: cấu trúc + dữ liệu demo
├── docs/             # Báo cáo
├── scripts/          # Kiểm thử phân quyền, xuất script SQL
└── docker-compose.yml
```

## Chạy nhanh

Cần Node.js 22+, pnpm 11 và Docker. CSDL phải rỗng.

```bash
docker compose up -d postgres

cd backend
cp ../.env.example .env
pnpm install --frozen-lockfile
pnpm run db:migrate
pnpm run db:seed
pnpm run start:dev
```

```bash
cd frontend
cp .env.local.example .env.local
npm ci
npm run dev
```

- Cửa hàng: http://localhost:3000
- API: http://localhost:4000/api/v1 · Swagger: http://localhost:4000/api/docs

Trình duyệt gọi `/api/v1` trên Next.js, Next.js chuyển tiếp tới `http://localhost:4000` (xem `frontend/next.config.ts`).

## Cơ sở dữ liệu

| Việc | Cách làm |
|------|----------|
| Cấu trúc | `backend/src/database/schema/` (26 bảng, 34 khoá ngoại) |
| Sau khi sửa schema | `pnpm run db:generate`, commit file migration mới, rồi `pnpm run db:migrate` |
| Dữ liệu demo | `pnpm run db:seed` (chỉ chạy trên CSDL rỗng, không chạy ở production) |
| Xuất lại script SQL | `node scripts/export-sql.mjs` (hướng dẫn ở đầu file) |

CSDL tạo bằng phiên bản trước (chưa có khoá ngoại và migration này) không dùng `db:migrate` được; hãy tạo database mới.

## Kiểm thử

Cả hai bộ **xoá hoặc sửa dữ liệu**, chỉ chạy với CSDL dùng một lần trên máy cục bộ. Cách chạy ghi ở đầu mỗi file:

- `backend/test/sales-staff.e2e-spec.ts`: tồn kho, hoá đơn, báo cáo, khoá ngoại
- `scripts/test-user-roles.mjs`: quản lý người dùng và phân quyền trên API đang chạy

## Module backend

| Module | Chức năng |
|--------|-----------|
| auth, account, users | Đăng ký, đăng nhập, địa chỉ, quản lý người dùng |
| products, categories, brands, uploads | Danh mục sản phẩm, biến thể, ảnh |
| inventories | Tồn kho |
| carts, orders, payments, vouchers | Giỏ hàng, đơn hàng, thanh toán, mã giảm giá |
| invoices, dashboard | Hoá đơn, báo cáo bán hàng |
| reviews, notifications, chat | Đánh giá, thông báo, hỗ trợ trực tuyến |
| settings, health | Cài đặt cửa hàng, kiểm tra hệ thống |

## Triển khai

Xem [DEPLOYMENT.md](./DEPLOYMENT.md).

## Bảo mật

- Helmet, giới hạn tần suất, kiểm tra biến môi trường bằng Joi
- `JWT_SECRET` tối thiểu 32 ký tự; Swagger tắt ở production
- Socket.IO xác thực bằng JWT
- Backend hiện cho phép CORS từ mọi origin (`backend/src/main.ts`)
- Mật khẩu demo trong `readme.txt` chỉ dùng để chấm bài
