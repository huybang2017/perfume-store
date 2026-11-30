/**
 * Tạo lại database/perfume_store.sql (cấu trúc + dữ liệu demo) bằng pg_dump.
 *
 * Chạy trên một CSDL vừa `db:migrate` và `db:seed` trong container PostgreSQL:
 *
 *   DB_CONTAINER=<tên container> DB_USER=<user> DB_NAME=<database> \
 *     node scripts/export-sql.mjs
 */
import { execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const { DB_CONTAINER, DB_USER, DB_NAME } = process.env;
if (!DB_CONTAINER || !DB_USER || !DB_NAME) {
  throw new Error('Cần DB_CONTAINER, DB_USER và DB_NAME.');
}

const dump = execFileSync(
  'docker',
  ['exec', DB_CONTAINER, 'pg_dump', '-U', DB_USER, '-d', DB_NAME,
    '--no-owner', '--no-privileges', '--column-inserts', '--encoding=UTF8'],
  { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 },
);

const body = dump
  .replace(/\r\n/g, '\n')
  // lệnh riêng của psql: pgAdmin/DBeaver không chạy được
  .replace(/^\\(un)?restrict .*\n/gm, '')
  // phụ thuộc phiên bản máy chủ đã xuất file
  .replace(/^-- Dumped (from|by) .*\n/gm, '')
  .replace(/^SET transaction_timeout = .*\n/gm, '');

const header = `-- Perfume Store: cấu trúc CSDL và dữ liệu demo (PostgreSQL 16 trở lên)
--
-- CHỈ chạy trên một database RỖNG:
--   psql -v ON_ERROR_STOP=1 -U <user> -d <database> -f database/perfume_store.sql
--
-- Tài khoản demo (chỉ dùng để chấm bài, không dùng cho môi trường thật):
--   admin@perfume.test                              Admin@123
--   nhanvien1@perfume.test, nhanvien2@perfume.test  Staff@123
--   (nhanvien2 được gán vai trò "Thu ngân")
--   khach1@perfume.test ... khach4@perfume.test     Customer@123
--
-- Bảng drizzle.__drizzle_migrations được kèm theo để \`db:migrate\` sau này
-- không tạo lại các bảng đã có.
-- File được sinh bởi scripts/export-sql.mjs, không sửa tay.

BEGIN;

-- Ứng dụng lưu thời gian theo giờ UTC (có hiệu lực từ kết nối mới)
DO $$
BEGIN
  EXECUTE format('ALTER DATABASE %I SET timezone TO %L', current_database(), 'UTC');
END
$$;
`;

const target = join(dirname(fileURLToPath(import.meta.url)), '..', 'database', 'perfume_store.sql');
mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, `${header}\n${body.trimEnd()}\n\nCOMMIT;\n`);
console.log(`Đã ghi ${target}`);
