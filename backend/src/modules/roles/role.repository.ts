import { Injectable } from '@nestjs/common';
import { and, asc, eq, ne, sql } from 'drizzle-orm';
import { BaseRepository } from '../../common/repositories/base.repository';
import { ALL_PERMISSIONS } from '../../common/constants/permissions';
import { staffRoles } from '../../database/schema/staff-roles';
import { users } from '../../database/schema/users';
import type { User } from '../../database/schema/users';

@Injectable()
export class RoleRepository extends BaseRepository {
  findAll() {
    return this.db
      .select({
        id: staffRoles.id,
        name: staffRoles.name,
        description: staffRoles.description,
        permissions: staffRoles.permissions,
        userCount: sql<number>`count(${users.id})::int`,
      })
      .from(staffRoles)
      .leftJoin(users, eq(users.staffRoleId, staffRoles.id))
      .groupBy(staffRoles.id)
      .orderBy(asc(staffRoles.name));
  }

  async findById(id: string) {
    const [row] = await this.db
      .select()
      .from(staffRoles)
      .where(eq(staffRoles.id, id))
      .limit(1);
    return row;
  }

  async nameExists(name: string, exceptId?: string) {
    const sameName = sql`lower(${staffRoles.name}) = lower(${name})`;
    const [row] = await this.db
      .select({ id: staffRoles.id })
      .from(staffRoles)
      .where(exceptId ? and(sameName, ne(staffRoles.id, exceptId)) : sameName)
      .limit(1);
    return !!row;
  }

  async create(data: typeof staffRoles.$inferInsert) {
    const [row] = await this.db.insert(staffRoles).values(data).returning();
    return row;
  }

  async update(id: string, data: Partial<typeof staffRoles.$inferInsert>) {
    const [row] = await this.db
      .update(staffRoles)
      .set(data)
      .where(eq(staffRoles.id, id))
      .returning();
    return row;
  }

  async countUsers(id: string) {
    const [row] = await this.db
      .select({ count: sql<number>`count(*)::int` })
      .from(users)
      .where(eq(users.staffRoleId, id));
    return row.count;
  }

  async delete(id: string) {
    await this.db.delete(staffRoles).where(eq(staffRoles.id, id));
  }

  /**
   * Quyền hiện hành của một tài khoản, đọc từ CSDL ở mỗi request.
   * Nhân viên chưa gán vai trò riêng có toàn quyền bán hàng.
   */
  async permissionsOf(user: Pick<User, 'role' | 'staffRoleId'>) {
    if (user.role === 'customer') return [];
    if (user.role === 'admin' || !user.staffRoleId) return [...ALL_PERMISSIONS];
    const role = await this.findById(user.staffRoleId);
    return role?.permissions ?? [];
  }
}
