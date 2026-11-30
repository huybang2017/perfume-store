import {
  boolean,
  foreignKey,
  integer,
  numeric,
  pgTable,
  timestamp,
  uniqueIndex,
  varchar,
} from 'drizzle-orm/pg-core';
import { products } from './products';

export const productVariants = pgTable(
  'product_variants',
  {
    id: varchar('id', { length: 36 }).primaryKey(),
    productId: varchar('product_id', { length: 36 }).notNull()
      .references(() => products.id, { onDelete: 'cascade' }),
    sku: varchar('sku', { length: 100 }).notNull(),
    price: numeric('price', { precision: 12, scale: 2 }).notNull(),
    comparePrice: numeric('compare_price', { precision: 12, scale: 2 }),
    /** 'manual': nhập giá tay; 'percent': giá bán = giá mua + markupPercent% */
    priceMode: varchar('price_mode', { length: 10 })
      .$type<'manual' | 'percent'>()
      .notNull()
      .default('manual'),
    markupPercent: numeric('markup_percent', { precision: 7, scale: 2 }),
    weight: numeric('weight', { precision: 10, scale: 2 }),
    isActive: boolean('is_active').notNull().default(true),
    imageUrl: varchar('image_url', { length: 500 }),
    createdAt: timestamp('created_at').defaultNow().notNull(),
    updatedAt: timestamp('updated_at')
      .defaultNow()
      .$onUpdate(() => new Date())
      .notNull(),
  },
  (t) => ({
    skuUnique: uniqueIndex('product_variants_sku').on(t.sku),
  }),
);

export const productOptions = pgTable('product_options', {
  id: varchar('id', { length: 36 }).primaryKey(),
  productId: varchar('product_id', { length: 36 }).notNull()
    .references(() => products.id, { onDelete: 'cascade' }),
  name: varchar('name', { length: 100 }).notNull(),
  sortOrder: integer('sort_order').notNull().default(0),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

export const productOptionValues = pgTable('product_option_values', {
  id: varchar('id', { length: 36 }).primaryKey(),
  optionId: varchar('option_id', { length: 36 }).notNull()
    .references(() => productOptions.id, { onDelete: 'cascade' }),
  value: varchar('value', { length: 100 }).notNull(),
  sortOrder: integer('sort_order').notNull().default(0),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

export const variantOptionValues = pgTable(
  'variant_option_values',
  {
    id: varchar('id', { length: 36 }).primaryKey(),
    variantId: varchar('variant_id', { length: 36 }).notNull()
      .references(() => productVariants.id, { onDelete: 'cascade' }),
    optionValueId: varchar('option_value_id', { length: 36 }).notNull(),
  },
  (t) => ({
    variantOptionUnique: uniqueIndex('variant_option_unique').on(
      t.variantId,
      t.optionValueId,
    ),
    // explicit name: the generated one exceeds PostgreSQL's 63 characters
    optionValueFk: foreignKey({
      name: 'variant_option_values_option_value_id_fk',
      columns: [t.optionValueId],
      foreignColumns: [productOptionValues.id],
    }).onDelete('cascade'),
  }),
);

export const productImages = pgTable('product_images', {
  id: varchar('id', { length: 36 }).primaryKey(),
  productId: varchar('product_id', { length: 36 }).notNull()
    .references(() => products.id, { onDelete: 'cascade' }),
  variantId: varchar('variant_id', { length: 36 })
    .references(() => productVariants.id, { onDelete: 'cascade' }),
  imageUrl: varchar('image_url', { length: 500 }).notNull(),
  sortOrder: integer('sort_order').notNull().default(0),
  createdAt: timestamp('created_at').defaultNow().notNull(),
});

export type ProductVariant = typeof productVariants.$inferSelect;
export type NewProductVariant = typeof productVariants.$inferInsert;
export type ProductOption = typeof productOptions.$inferSelect;
export type NewProductOption = typeof productOptions.$inferInsert;
export type ProductOptionValue = typeof productOptionValues.$inferSelect;
export type NewProductOptionValue = typeof productOptionValues.$inferInsert;
export type VariantOptionValue = typeof variantOptionValues.$inferSelect;
export type ProductImage = typeof productImages.$inferSelect;
export type NewProductImage = typeof productImages.$inferInsert;
