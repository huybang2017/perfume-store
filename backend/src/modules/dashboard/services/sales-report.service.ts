import { Inject, Injectable } from '@nestjs/common';
import { and, eq, gte, lt, ne, sql } from 'drizzle-orm';
import { DRIZZLE, OrderStatus } from '../../../common/constants';
import { BusinessException } from '../../../common/exceptions/business.exception';
import { successResponse } from '../../../common/utils/api-response.util';
import {
  BUSINESS_UTC_OFFSET_HOURS,
  parseDayRange,
} from '../../../common/utils/date-range.util';
import type { DrizzleDB } from '../../../database';
import { orderItems, orders } from '../../../database/schema/orders';

/** Longer ranges are charted by month instead of by day */
const MAX_DAILY_POINTS = 92;
const MAX_RANGE_DAYS = 366 * 5;
const BEST_SELLER_LIMIT = 10;

/** Revenue counts orders that were approved and not cancelled afterwards */
const isApproved = sql`${orders.status} in ('confirmed', 'processing', 'shipped', 'delivered')`;

/** Every day (YYYY-MM-DD) or month (YYYY-MM) from dateFrom to dateTo */
export function listPeriods(
  dateFrom: string,
  dateTo: string,
  groupBy: 'day' | 'month',
): string[] {
  const length = groupBy === 'day' ? 10 : 7;
  const cursor = new Date(`${dateFrom}T00:00:00Z`);
  if (groupBy === 'month') cursor.setUTCDate(1);
  const last = dateTo.slice(0, length);
  const periods: string[] = [];
  while (cursor.toISOString().slice(0, length) <= last) {
    periods.push(cursor.toISOString().slice(0, length));
    if (groupBy === 'day') cursor.setUTCDate(cursor.getUTCDate() + 1);
    else cursor.setUTCMonth(cursor.getUTCMonth() + 1);
  }
  return periods;
}

@Injectable()
export class SalesReportService {
  constructor(@Inject(DRIZZLE) private readonly db: DrizzleDB) {}

  /** Orders are assigned to a period by the date they were placed. */
  async getReport(dateFrom?: string, dateTo?: string) {
    if (!dateFrom || !dateTo) {
      throw new BusinessException('Cần chọn ngày bắt đầu và ngày kết thúc');
    }
    const { from, toExclusive } = parseDayRange(dateFrom, dateTo);
    const days = Math.round(
      (toExclusive!.getTime() - from!.getTime()) / 86_400_000,
    );
    if (days > MAX_RANGE_DAYS) {
      throw new BusinessException('Khoảng thời gian báo cáo tối đa là 5 năm');
    }
    const groupBy = days <= MAX_DAILY_POINTS ? 'day' : 'month';

    const inRange = and(
      gte(orders.createdAt, from!),
      lt(orders.createdAt, toExclusive!),
    );
    // Inlined literals: bound parameters would make the SELECT and GROUP BY
    // expressions differ, which PostgreSQL rejects.
    const shift = sql.raw(`interval '${BUSINESS_UTC_OFFSET_HOURS} hours'`);
    const format = sql.raw(groupBy === 'day' ? "'YYYY-MM-DD'" : "'YYYY-MM'");
    const period = sql<string>`to_char(${orders.createdAt} + ${shift}, ${format})`;

    const [[totals], seriesRows, bestSellers] = await Promise.all([
      this.db
        .select({
          totalOrders: sql<string>`count(*)`,
          pendingOrders: sql<string>`count(*) filter (where ${orders.status} = 'pending')`,
          approvedOrders: sql<string>`count(*) filter (where ${isApproved})`,
          cancelledOrders: sql<string>`count(*) filter (where ${orders.status} = 'cancelled')`,
          revenue: sql<string>`coalesce(sum(${orders.total}) filter (where ${isApproved}), 0)`,
          paidRevenue: sql<string>`coalesce(sum(${orders.total}) filter (where ${orders.paymentStatus} = 'paid' and ${orders.status} <> 'cancelled'), 0)`,
        })
        .from(orders)
        .where(inRange),
      this.db
        .select({
          period,
          orders: sql<string>`count(*) filter (where ${orders.status} <> 'cancelled')`,
          revenue: sql<string>`coalesce(sum(${orders.total}) filter (where ${isApproved}), 0)`,
        })
        .from(orders)
        .where(inRange)
        .groupBy(period),
      this.db
        .select({
          productId: orderItems.productId,
          productName: orderItems.productName,
          quantity: sql<string>`sum(${orderItems.quantity})`,
          amount: sql<string>`sum(${orderItems.totalPrice})`,
        })
        .from(orderItems)
        .innerJoin(orders, eq(orderItems.orderId, orders.id))
        .where(and(inRange, ne(orders.status, OrderStatus.CANCELLED)))
        .groupBy(orderItems.productId, orderItems.productName)
        .orderBy(
          sql`sum(${orderItems.quantity}) desc`,
          sql`sum(${orderItems.totalPrice}) desc`,
        )
        .limit(BEST_SELLER_LIMIT),
    ]);

    const byPeriod = new Map(seriesRows.map((row) => [row.period, row]));
    const revenue = Number(totals.revenue);
    const approvedOrders = Number(totals.approvedOrders);

    return successResponse({
      dateFrom,
      dateTo,
      groupBy,
      summary: {
        totalOrders: Number(totals.totalOrders),
        pendingOrders: Number(totals.pendingOrders),
        approvedOrders,
        cancelledOrders: Number(totals.cancelledOrders),
        revenue,
        paidRevenue: Number(totals.paidRevenue),
        averageOrderValue: approvedOrders
          ? Math.round(revenue / approvedOrders)
          : 0,
      },
      series: listPeriods(dateFrom, dateTo, groupBy).map((key) => ({
        period: key,
        orders: Number(byPeriod.get(key)?.orders ?? 0),
        revenue: Number(byPeriod.get(key)?.revenue ?? 0),
      })),
      bestSellers: bestSellers.map((row) => ({
        productId: row.productId,
        productName: row.productName,
        quantity: Number(row.quantity),
        amount: Number(row.amount),
      })),
    });
  }
}
