import { sql } from 'drizzle-orm';
import {
  boolean,
  check,
  index,
  integer,
  numeric,
  pgTable,
  text,
  timestamp,
  varchar,
} from 'drizzle-orm/pg-core';
import { productVariants } from './product-variants';
import { users } from './users';

export const suppliers = pgTable('suppliers', {
  id: varchar('id', { length: 36 }).primaryKey(),
  name: varchar('name', { length: 255 }).notNull().unique(),
  contactName: varchar('contact_name', { length: 150 }),
  phone: varchar('phone', { length: 30 }),
  email: varchar('email', { length: 255 }),
  address: text('address'),
  note: text('note'),
  isActive: boolean('is_active').notNull().default(true),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at')
    .defaultNow()
    .$onUpdate(() => new Date())
    .notNull(),
});

/**
 * Kho hàng: nơi DUY NHẤT lưu số lượng tồn. Mỗi biến thể một dòng; giá mua và
 * nhà cung cấp là của lần nhập gần nhất.
 */
export const inventories = pgTable(
  'inventories',
  {
    variantId: varchar('variant_id', { length: 36 })
      .primaryKey()
      .references(() => productVariants.id, { onDelete: 'cascade' }),
    supplierId: varchar('supplier_id', { length: 36 }).references(
      () => suppliers.id,
      { onDelete: 'restrict' },
    ),
    quantity: integer('quantity').notNull().default(0),
    purchasePrice: numeric('purchase_price', { precision: 12, scale: 2 }),
    updatedAt: timestamp('updated_at')
      .defaultNow()
      .$onUpdate(() => new Date())
      .notNull(),
  },
  (t) => [check('inventories_quantity_check', sql`${t.quantity} >= 0`)],
);

/** Lịch sử nhập hàng, mỗi lần nhập một dòng. */
export const inventoryReceipts = pgTable(
  'inventory_receipts',
  {
    id: varchar('id', { length: 36 }).primaryKey(),
    variantId: varchar('variant_id', { length: 36 })
      .notNull()
      .references(() => productVariants.id, { onDelete: 'cascade' }),
    supplierId: varchar('supplier_id', { length: 36 })
      .notNull()
      .references(() => suppliers.id, { onDelete: 'restrict' }),
    quantity: integer('quantity').notNull(),
    purchasePrice: numeric('purchase_price', {
      precision: 12,
      scale: 2,
    }).notNull(),
    note: text('note'),
    createdBy: varchar('created_by', { length: 36 }).references(
      () => users.id,
      { onDelete: 'set null' },
    ),
    createdAt: timestamp('created_at').defaultNow().notNull(),
  },
  (t) => [
    index('inventory_receipts_variant').on(t.variantId),
    check('inventory_receipts_quantity_check', sql`${t.quantity} > 0`),
  ],
);

export type Supplier = typeof suppliers.$inferSelect;
export type Inventory = typeof inventories.$inferSelect;
export type InventoryReceipt = typeof inventoryReceipts.$inferSelect;
