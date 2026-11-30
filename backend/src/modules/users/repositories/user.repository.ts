import { Injectable } from '@nestjs/common';
import {
  and,
  eq,
  inArray,
  isNull,
  ilike,
  or,
  sql,
  desc,
  asc,
} from 'drizzle-orm';
import { BaseRepository } from '../../../common/repositories/base.repository';
import { users, User, NewUser } from '../../../database/schema/users';
import {
  carts,
  cartItems,
  chatMessages,
  conversations,
  notifications,
  orders,
  refreshTokens,
  reviews,
  userAddresses,
} from '../../../database/schema';
import type { DrizzleDB } from '../../../database';
import { UserRole } from '../../../common/constants';
import { UserQueryDto } from '../dto/user-query.dto';

export type UserTx = Parameters<Parameters<DrizzleDB['transaction']>[0]>[0];

@Injectable()
export class UserRepository extends BaseRepository {
  async findById(id: string): Promise<User | undefined> {
    const [user] = await this.db
      .select()
      .from(users)
      .where(eq(users.id, id))
      .limit(1);
    return user;
  }

  async findByEmail(email: string): Promise<User | undefined> {
    const [user] = await this.db
      .select()
      .from(users)
      .where(eq(users.email, email))
      .limit(1);
    return user;
  }

  async create(data: NewUser): Promise<User> {
    await this.db.insert(users).values(data);
    const user = await this.findById(data.id);
    return user!;
  }

  async update(id: string, data: Partial<NewUser>): Promise<User | undefined> {
    await this.db.update(users).set(data).where(eq(users.id, id));
    return this.findById(id);
  }

  async findByEmailInsensitive(email: string): Promise<User | undefined> {
    const [user] = await this.db
      .select()
      .from(users)
      .where(sql`lower(${users.email}) = lower(${email})`)
      .limit(1);
    return user;
  }

  /**
   * Chạy thay đổi tài khoản trong một transaction, khoá các dòng quản trị viên
   * đang hoạt động để hai admin không thể đồng thời hạ quyền / khoá lẫn nhau.
   */
  async withAdminLock<T>(
    work: (tx: UserTx, activeAdminIds: string[]) => Promise<T>,
  ): Promise<T> {
    return this.db.transaction(async (tx) => {
      const admins = await tx
        .select({ id: users.id })
        .from(users)
        .where(and(eq(users.role, UserRole.ADMIN), eq(users.isActive, true)))
        .orderBy(users.id)
        .for('update');
      return work(
        tx,
        admins.map((a) => a.id),
      );
    });
  }

  async findForUpdate(tx: UserTx, id: string): Promise<User | undefined> {
    const [user] = await tx
      .select()
      .from(users)
      .where(eq(users.id, id))
      .for('update');
    return user;
  }

  async updateInTx(
    tx: UserTx,
    id: string,
    data: Partial<NewUser>,
  ): Promise<User> {
    const [user] = await tx
      .update(users)
      .set(data)
      .where(eq(users.id, id))
      .returning();
    return user;
  }

  async revokeSessions(tx: UserTx, userId: string): Promise<void> {
    await tx
      .update(refreshTokens)
      .set({ revokedAt: new Date() })
      .where(
        and(eq(refreshTokens.userId, userId), isNull(refreshTokens.revokedAt)),
      );
  }

  /** Dữ liệu nghiệp vụ còn tham chiếu tới tài khoản: có thì không xoá cứng. */
  async countHistory(tx: UserTx, userId: string) {
    const count = sql<number>`count(*)`;
    const [orderRow] = await tx
      .select({ count })
      .from(orders)
      .where(eq(orders.userId, userId));
    const [reviewRow] = await tx
      .select({ count })
      .from(reviews)
      .where(eq(reviews.userId, userId));
    // Tin nhắn đã gửi, cùng mọi tin trong hội thoại của khách này.
    const [messageRow] = await tx
      .select({ count })
      .from(chatMessages)
      .where(
        or(
          eq(chatMessages.senderId, userId),
          inArray(
            chatMessages.conversationId,
            tx
              .select({ id: conversations.id })
              .from(conversations)
              .where(eq(conversations.customerId, userId)),
          ),
        ),
      );

    return {
      orders: Number(orderRow?.count ?? 0),
      reviews: Number(reviewRow?.count ?? 0),
      chatMessages: Number(messageRow?.count ?? 0),
    };
  }

  /** Xoá hẳn tài khoản chưa có lịch sử, cùng dữ liệu riêng của tài khoản đó. */
  async hardDelete(tx: UserTx, userId: string): Promise<void> {
    await tx
      .delete(cartItems)
      .where(
        inArray(
          cartItems.cartId,
          tx
            .select({ id: carts.id })
            .from(carts)
            .where(eq(carts.userId, userId)),
        ),
      );
    await tx.delete(carts).where(eq(carts.userId, userId));
    await tx.delete(notifications).where(eq(notifications.userId, userId));
    await tx.delete(userAddresses).where(eq(userAddresses.userId, userId));
    await tx.delete(refreshTokens).where(eq(refreshTokens.userId, userId));
    // Chỉ còn hội thoại rỗng (countHistory đã loại trường hợp có tin nhắn).
    await tx.delete(conversations).where(eq(conversations.customerId, userId));
    await tx
      .update(conversations)
      .set({ assignedStaffId: null })
      .where(eq(conversations.assignedStaffId, userId));
    await tx.delete(users).where(eq(users.id, userId));
  }

  async findAll(query: UserQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const offset = (page - 1) * limit;

    const filters = [
      query.search
        ? or(
            ilike(users.email, `%${query.search}%`),
            ilike(users.fullName, `%${query.search}%`),
            ilike(users.phone, `%${query.search}%`),
          )
        : undefined,
      query.role ? eq(users.role, query.role) : undefined,
      query.isActive !== undefined
        ? eq(users.isActive, query.isActive)
        : undefined,
    ].filter(Boolean);

    const conditions = filters.length ? and(...filters) : undefined;

    const orderFn = query.sortOrder === 'asc' ? asc : desc;
    const sortColumn =
      query.sortBy === 'email'
        ? users.email
        : query.sortBy === 'fullName'
          ? users.fullName
          : users.createdAt;

    const [data, countResult] = await Promise.all([
      this.db
        .select()
        .from(users)
        .where(conditions)
        .orderBy(orderFn(sortColumn))
        .limit(limit)
        .offset(offset),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(users)
        .where(conditions),
    ]);

    return { data, total: Number(countResult[0]?.count ?? 0) };
  }

  async getStats(role?: string) {
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const baseFilter = role ? eq(users.role, role as User['role']) : undefined;

    const [totalRow, activeRow, newRow] = await Promise.all([
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(users)
        .where(baseFilter),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(users)
        .where(
          baseFilter
            ? and(baseFilter, eq(users.isActive, true))
            : eq(users.isActive, true),
        ),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(users)
        .where(
          baseFilter
            ? and(baseFilter, sql`${users.createdAt} >= ${thirtyDaysAgo}`)
            : sql`${users.createdAt} >= ${thirtyDaysAgo}`,
        ),
    ]);

    return {
      total: Number(totalRow[0]?.count ?? 0),
      active: Number(activeRow[0]?.count ?? 0),
      newCustomers: Number(newRow[0]?.count ?? 0),
    };
  }
}
