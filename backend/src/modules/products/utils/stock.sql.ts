import { sql } from 'drizzle-orm';

/**
 * Số lượng tồn của một biến thể, đọc từ bảng `inventories`. Dùng trong câu
 * truy vấn có bảng `product_variants`. Tên cột viết đầy đủ vì Drizzle bỏ tên
 * bảng khi truy vấn chỉ có một bảng.
 */
export const variantStock = sql<number>`COALESCE((
  SELECT i.quantity FROM inventories i WHERE i.variant_id = "product_variants"."id"
), 0)`.mapWith(Number);
