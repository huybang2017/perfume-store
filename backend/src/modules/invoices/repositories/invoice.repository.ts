import { Injectable } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { and, desc, eq, gte, ilike, lt, or, sql } from 'drizzle-orm';
import { BaseRepository } from '../../../common/repositories/base.repository';
import { DayRange } from '../../../common/utils/date-range.util';
import type { DbExecutor } from '../../../database';
import { Invoice, invoices } from '../../../database/schema/invoices';
import { Order, OrderItem } from '../../../database/schema/orders';
import { users } from '../../../database/schema/users';

export interface InvoiceFilters extends DayRange {
  search?: string;
  status?: Invoice['status'];
  page: number;
  limit: number;
}

/**
 * Trang đặt hàng gửi cả các phần rời (street, ward...) lẫn chuỗi gộp
 * (address, city), nên không được nối tất cả các khoá với nhau.
 */
function formatAddress(address: Record<string, string>): string {
  const parts = [
    address.street,
    address.ward,
    address.district,
    address.province || address.city,
  ]
    .map((part) => part?.trim())
    .filter(Boolean);
  return address.street?.trim()
    ? parts.join(', ')
    : (address.address ?? '').trim() || parts.join(', ');
}

@Injectable()
export class InvoiceRepository extends BaseRepository {
  /** Takes the snapshot of an order being approved. */
  async issueForOrder(
    order: Order,
    items: OrderItem[],
    staffId: string | null,
    tx: DbExecutor,
  ): Promise<void> {
    const [customer] = await tx
      .select({
        fullName: users.fullName,
        email: users.email,
        phone: users.phone,
      })
      .from(users)
      .where(eq(users.id, order.userId));
    const [staff] = staffId
      ? await tx
          .select({ fullName: users.fullName })
          .from(users)
          .where(eq(users.id, staffId))
      : [];
    const address = order.shippingAddress ?? {};

    await tx.insert(invoices).values({
      id: randomUUID(),
      invoiceNumber: `HD${order.orderNumber.replace(/^DH/, '')}`,
      orderId: order.id,
      orderNumber: order.orderNumber,
      customerId: order.userId,
      customerName: address.fullName || customer?.fullName || null,
      customerPhone: address.phone || customer?.phone || null,
      customerEmail: customer?.email ?? null,
      customerAddress: formatAddress(address) || null,
      items: items.map((item) => ({
        productId: item.productId,
        variantId: item.variantId,
        productName: item.productName,
        variantName: item.variantName,
        sku: item.sku,
        quantity: Number(item.quantity),
        unitPrice: Number(item.unitPrice),
        totalPrice: Number(item.totalPrice),
      })),
      subtotal: order.subtotal,
      discount: order.discount ?? '0',
      shippingFee: order.shippingFee ?? '0',
      total: order.total,
      voucherCode: order.voucherCode,
      paymentMethod: order.paymentMethod,
      paymentStatus: order.paymentStatus,
      issuedBy: staffId,
      issuedByName: staff?.fullName ?? null,
    });
  }

  /** Invoices are never deleted; a cancelled order only voids its invoice. */
  async voidByOrderId(
    orderId: string,
    reason: string,
    tx: DbExecutor,
  ): Promise<void> {
    await tx
      .update(invoices)
      .set({ status: 'void', voidedAt: new Date(), voidReason: reason })
      .where(and(eq(invoices.orderId, orderId), eq(invoices.status, 'issued')));
  }

  async findById(id: string): Promise<Invoice | undefined> {
    const [row] = await this.db
      .select()
      .from(invoices)
      .where(eq(invoices.id, id))
      .limit(1);
    return row;
  }

  async findByOrderId(orderId: string): Promise<Invoice | undefined> {
    const [row] = await this.db
      .select()
      .from(invoices)
      .where(eq(invoices.orderId, orderId))
      .limit(1);
    return row;
  }

  async findAll(filters: InvoiceFilters) {
    const search = filters.search?.trim();
    const pattern = search ? `%${search}%` : undefined;
    const where = and(
      filters.from ? gte(invoices.issuedAt, filters.from) : undefined,
      filters.toExclusive
        ? lt(invoices.issuedAt, filters.toExclusive)
        : undefined,
      filters.status ? eq(invoices.status, filters.status) : undefined,
      pattern
        ? or(
            ilike(invoices.invoiceNumber, pattern),
            ilike(invoices.orderNumber, pattern),
            ilike(invoices.customerName, pattern),
            ilike(invoices.customerPhone, pattern),
          )
        : undefined,
    );

    const [data, [totals]] = await Promise.all([
      this.db
        .select()
        .from(invoices)
        .where(where)
        .orderBy(desc(invoices.issuedAt), desc(invoices.invoiceNumber))
        .limit(filters.limit)
        .offset((filters.page - 1) * filters.limit),
      this.db
        .select({
          total: sql<string>`count(*)`,
          issuedCount: sql<string>`count(*) filter (where ${invoices.status} = 'issued')`,
          issuedAmount: sql<string>`coalesce(sum(${invoices.total}) filter (where ${invoices.status} = 'issued'), 0)`,
        })
        .from(invoices)
        .where(where),
    ]);

    const total = Number(totals?.total ?? 0);
    const issuedCount = Number(totals?.issuedCount ?? 0);
    return {
      data,
      total,
      summary: {
        issuedCount,
        voidCount: total - issuedCount,
        issuedAmount: Number(totals?.issuedAmount ?? 0),
      },
    };
  }
}
