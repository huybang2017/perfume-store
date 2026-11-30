import { integer, pgTable, timestamp, varchar } from 'drizzle-orm/pg-core';
import { productVariants } from './product-variants';
import { products } from './products';
import { users } from './users';

export const carts = pgTable('carts', {
  id: varchar('id', { length: 36 }).primaryKey(),
  userId: varchar('user_id', { length: 36 }).notNull().unique()
    .references(() => users.id, { onDelete: 'cascade' }),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at')
    .defaultNow()
    .$onUpdate(() => new Date())
    .notNull(),
});

export const cartItems = pgTable('cart_items', {
  id: varchar('id', { length: 36 }).primaryKey(),
  cartId: varchar('cart_id', { length: 36 }).notNull()
    .references(() => carts.id, { onDelete: 'cascade' }),
  productId: varchar('product_id', { length: 36 }).notNull()
    .references(() => products.id, { onDelete: 'cascade' }),
  variantId: varchar('variant_id', { length: 36 }).notNull()
    .references(() => productVariants.id, { onDelete: 'cascade' }),
  quantity: integer('quantity').notNull().default(1),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

export type Cart = typeof carts.$inferSelect;
export type NewCart = typeof carts.$inferInsert;
export type CartItem = typeof cartItems.$inferSelect;
export type NewCartItem = typeof cartItems.$inferInsert;
