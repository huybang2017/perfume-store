import { json, pgTable, text, timestamp, varchar } from 'drizzle-orm/pg-core';

/** Vai trò nhân viên do quản trị viên tạo, kèm các quyền được tick. */
export const staffRoles = pgTable('staff_roles', {
  id: varchar('id', { length: 36 }).primaryKey(),
  name: varchar('name', { length: 100 }).notNull().unique(),
  description: text('description'),
  permissions: json('permissions').$type<string[]>().notNull().default([]),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at')
    .defaultNow()
    .$onUpdate(() => new Date())
    .notNull(),
});

export type StaffRole = typeof staffRoles.$inferSelect;
