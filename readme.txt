====================================================================
PERFUME STORE - Website bán nước hoa
Bài tập môn Phân tích và Thiết kế Hệ thống - Phương án A
====================================================================

Nhóm số    : ..........
Đề tài     : ..........................................................

Thành viên (họ tên - mã số sinh viên):
  1. ................................  -  ..................
  2. ................................  -  ..................
  3. ................................  -  ..................
  4. ................................  -  ..................
  5. ................................  -  ..................

--------------------------------------------------------------------
1. NỘI DUNG BÀI NỘP
--------------------------------------------------------------------
  backend/                  API (NestJS, Drizzle ORM, PostgreSQL)
  frontend/                 Giao diện web (Next.js)
  database/perfume_store.sql
                            Script SQL: cấu trúc CSDL + dữ liệu demo
  docs/bao-cao/             Báo cáo
  docker-compose.yml        PostgreSQL chạy bằng Docker
  README.md                 Mô tả kỹ thuật

--------------------------------------------------------------------
2. CẦN CÀI TRƯỚC
--------------------------------------------------------------------
  - Node.js 22 trở lên (đã thử với Node.js 24)
  - pnpm 11 cho backend:   npm install -g pnpm@11
    (npm đi kèm Node.js dùng cho frontend)
  - Docker Desktop, hoặc PostgreSQL 16 cài sẵn trên máy
  - Không cần Redis. Khi chạy, backend có thể báo không kết nối được
    Redis và tự dùng bộ nhớ đệm trong RAM.

Các lệnh dưới đây chạy từ thư mục gốc của bài nộp (PowerShell).

--------------------------------------------------------------------
3. TẠO CƠ SỞ DỮ LIỆU (chọn MỘT trong hai cách)
--------------------------------------------------------------------
Cơ sở dữ liệu phải RỖNG. Database đã tạo bằng phiên bản cũ của mã nguồn
không nâng cấp được bằng các bước này: hãy dùng database mới.

CÁCH A - Docker + script SQL (nhanh nhất)

  docker compose up -d postgres
  docker compose cp database/perfume_store.sql postgres:/tmp/perfume_store.sql
  docker compose exec postgres psql -v ON_ERROR_STOP=1 -U perfume -d perfume_store -f /tmp/perfume_store.sql

  Chép file vào container rồi chạy bằng -f để giữ đúng tiếng Việt.
  (Đừng dùng "Get-Content ... | psql" trong PowerShell: sẽ lỗi dấu.)

  Nếu cổng 5432 đã có chương trình khác dùng: trước lệnh đầu chạy
  $env:POSTGRES_PORT="5433"  và đổi 5432 thành 5433 trong backend/.env.

  Nếu máy đã có sẵn container "perfume-store-postgres" từ trước thì
  đó có thể là database cũ có dữ liệu. Sao lưu trước khi thay thế.

CÁCH A' - PostgreSQL cài sẵn trên máy + script SQL

  createdb -U postgres perfume_store
  psql -v ON_ERROR_STOP=1 -U postgres -d perfume_store -f database/perfume_store.sql

  (Có thể thay bằng pgAdmin: tạo database rỗng, mở Query Tool, mở file
  database/perfume_store.sql với mã hoá UTF-8 rồi chạy cả file.)
  Sau đó sửa DATABASE_URL trong backend/.env theo user và mật khẩu của máy.

CÁCH B - Tạo bảng bằng migration, rồi nạp dữ liệu bằng seed
  Làm bước 4 đến hết lệnh "pnpm install", sau đó trong thư mục backend:

  pnpm run db:migrate
  pnpm run db:seed

  Ứng dụng lưu thời gian theo UTC. Docker đã đặt sẵn UTC. Với PostgreSQL
  cài trên máy, chạy thêm một lần (script SQL ở cách A đã làm việc này):
  ALTER DATABASE perfume_store SET timezone TO 'UTC';

--------------------------------------------------------------------
4. CHẠY BACKEND (cửa sổ lệnh thứ nhất)
--------------------------------------------------------------------
  cd backend
  Copy-Item ../.env.example .env
  pnpm install --frozen-lockfile
  pnpm run build
  pnpm run start:prod

  (Khi phát triển có thể dùng "pnpm run start:dev" thay cho hai lệnh cuối.)

  API      : http://localhost:4000/api/v1
  Tài liệu : http://localhost:4000/api/docs

  File .env.example dùng được ngay với Docker. Các giá trị Cloudinary
  là giá trị giả: mọi chức năng chạy được, trừ tải ảnh lên.
  Thanh toán VNPay/MoMo chạy ở chế độ giả lập khi chưa cấu hình khoá.

--------------------------------------------------------------------
5. CHẠY FRONTEND (cửa sổ lệnh thứ hai)
--------------------------------------------------------------------
  cd frontend
  Copy-Item .env.local.example .env.local
  npm ci
  npm run dev

  Mở trình duyệt: http://localhost:3000
  (Ảnh sản phẩm demo lấy từ placehold.co nên cần có mạng.)

--------------------------------------------------------------------
6. TÀI KHOẢN DÙNG THỬ
--------------------------------------------------------------------
  CHỈ DÙNG ĐỂ CHẤM BÀI VÀ CHẠY THỬ trên máy cá nhân. Không dùng các
  mật khẩu này cho hệ thống thật.

  Vai trò          Email                     Mật khẩu
  Quản trị viên    admin@perfume.test        Admin@123
  Nhân viên        nhanvien1@perfume.test    Staff@123
  Nhân viên        nhanvien2@perfume.test    Staff@123
  (nhanvien1: toàn quyền bán hàng; nhanvien2: vai trò "Thu ngân")
  Khách hàng       khach1@perfume.test       Customer@123
  Khách hàng       khach2@perfume.test       Customer@123
  Khách hàng       khach3@perfume.test       Customer@123
  Khách hàng       khach4@perfume.test       Customer@123

  Đăng nhập tại http://localhost:3000/auth/login. Khu quản trị: /admin.
  Khu nhân viên bán hàng: /staff.

--------------------------------------------------------------------
7. DỮ LIỆU MẪU
--------------------------------------------------------------------
  - 60 sản phẩm nước hoa, mỗi sản phẩm có bản chiết và bản full.
  - 21 đơn hàng từ tháng 6 đến tháng 11/2026: chờ duyệt, đã duyệt,
    đang đóng gói, đang giao, đã giao và đã huỷ.
  - 17 hoá đơn, trong đó 2 hoá đơn đã vô hiệu (đơn huỷ sau khi duyệt).
  - Thanh toán, lịch sử trạng thái, mã giảm giá, đánh giá, giỏ hàng,
    địa chỉ, thông báo, hội thoại chat và cài đặt cửa hàng.

  Xem báo cáo bán hàng với khoảng ngày 01/06/2026 - 30/11/2026.
