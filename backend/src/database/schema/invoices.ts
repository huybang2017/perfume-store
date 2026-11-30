import {
  json,
  numeric,
  pgEnum,
  pgTable,
  text,
  timestamp,
  varchar,
} from 'drizzle-orm/pg-core';
import { orders } from './orders';
import { users } from './users';

export const invoiceStatusEnum = pgEnum('invoice_status', ['issued', 'void']);

export interface InvoiceItemSnapshot {
  productId: string;
  variantId: string | null;
  productName: string;
  variantName: string | null;
  sku: string | null;
  quantity: number;
  unitPrice: number;
  totalPrice: number;
}

/**
 * Sales invoice. Every column except status/voidedAt/voidReason is a snapshot
 * taken when the order is approved and is never updated afterwards.
 */
export const invoices = pgTable('invoices', {
  id: varchar('id', { length: 36 }).primaryKey(),
  invoiceNumber: varchar('invoice_number', { length: 50 }).notNull().unique(),
  orderId: varchar('order_id', { length: 36 }).notNull().unique()
    .references(() => orders.id, { onDelete: 'restrict' }),
  orderNumber: varchar('order_number', { length: 50 }).notNull(),
  customerId: varchar('customer_id', { length: 36 }).notNull()
    .references(() => users.id, { onDelete: 'restrict' }),
  customerName: varchar('customer_name', { length: 255 }),
  customerPhone: varchar('customer_phone', { length: 50 }),
  customerEmail: varchar('customer_email', { length: 255 }),
  customerAddress: text('customer_address'),
  items: json('items').$type<InvoiceItemSnapshot[]>().notNull(),
  subtotal: numeric('subtotal', { precision: 12, scale: 2 }).notNull(),
  discount: numeric('discount', { precision: 12, scale: 2 })
    .notNull()
    .default('0'),
  shippingFee: numeric('shipping_fee', { precision: 12, scale: 2 })
    .notNull()
    .default('0'),
  total: numeric('total', { precision: 12, scale: 2 }).notNull(),
  voucherCode: varchar('voucher_code', { length: 50 }),
  paymentMethod: varchar('payment_method', { length: 50 }),
  paymentStatus: varchar('payment_status', { length: 20 }),
  status: invoiceStatusEnum('status').notNull().default('issued'),
  /** null when the order was approved automatically by a successful payment */
  issuedBy: varchar('issued_by', { length: 36 })
    .references(() => users.id, { onDelete: 'set null' }),
  issuedByName: varchar('issued_by_name', { length: 255 }),
  issuedAt: timestamp('issued_at').defaultNow().notNull(),
  voidedAt: timestamp('voided_at'),
  voidReason: text('void_reason'),
});

export type Invoice = typeof invoices.$inferSelect;
export type NewInvoice = typeof invoices.$inferInsert;
