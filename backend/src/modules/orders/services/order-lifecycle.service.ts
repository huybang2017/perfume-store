import { Inject, Injectable } from '@nestjs/common';
import { eq } from 'drizzle-orm';
import { DRIZZLE, OrderStatus } from '../../../common/constants';
import { BusinessException } from '../../../common/exceptions/business.exception';
import { MSG } from '../../../common/i18n/messages.vi';
import type { DbExecutor, DrizzleDB } from '../../../database';
import { Order, OrderItem } from '../../../database/schema/orders';
import { productVariants } from '../../../database/schema/product-variants';
import { InvoiceRepository } from '../../invoices/repositories/invoice.repository';
import { VariantRepository } from '../../products/repositories/variant.repository';
import { variantStock } from '../../products/utils/stock.sql';
import {
  InsufficientStockException,
  OrderTransitionException,
  StockShortage,
} from '../order.exceptions';
import { canTransition } from '../order-status';
import { OrderRepository } from '../repositories/order.repository';

const STATUS_NOTES: Partial<Record<OrderStatus, string>> = {
  [OrderStatus.CONFIRMED]: 'Đơn hàng đã được duyệt',
  [OrderStatus.PROCESSING]: 'Đơn hàng đang được đóng gói',
  [OrderStatus.SHIPPED]: 'Đã bàn giao cho đơn vị vận chuyển',
  [OrderStatus.DELIVERED]: 'Giao hàng thành công',
};

interface StockLine {
  productId: string;
  variantId: string | null;
  productName: string;
  quantity: number;
  /** the ordered variant has since been removed from the product */
  variantRemoved: boolean;
}

/**
 * order_items.variant_id becomes null when its variant is deleted. Such a line
 * still has the SKU snapshot, unlike a line from before variants existed.
 */
export function isVariantRemoved(item: {
  variantId: string | null;
  sku: string | null;
}): boolean {
  return !item.variantId && !!item.sku;
}

/** One line per variant, in a fixed order so row locks cannot deadlock. */
function toStockLines(items: OrderItem[]): StockLine[] {
  const lines = new Map<string, StockLine>();
  for (const item of items) {
    const variantRemoved = isVariantRemoved(item);
    const key = variantRemoved
      ? `removed:${item.id}`
      : (item.variantId ?? `product:${item.productId}`);
    const line = lines.get(key);
    if (line) {
      line.quantity += Number(item.quantity);
    } else {
      lines.set(key, {
        productId: item.productId,
        variantId: item.variantId,
        productName: item.variantName
          ? `${item.productName} - ${item.variantName}`
          : item.productName,
        quantity: Number(item.quantity),
        variantRemoved,
      });
    }
  }
  return [...lines.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([, line]) => line);
}

/**
 * The only place that changes an order's status. Every change runs in one
 * transaction holding a lock on the order row, so concurrent requests cannot
 * deduct or return stock twice.
 */
@Injectable()
export class OrderLifecycleService {
  constructor(
    @Inject(DRIZZLE) private readonly db: DrizzleDB,
    private readonly orderRepository: OrderRepository,
    private readonly variantRepository: VariantRepository,
    private readonly invoiceRepository: InvoiceRepository,
  ) {}

  /**
   * pending -> confirmed: take every item out of stock (all or nothing) and
   * issue the sales invoice. `staffId` is null for automatic approval.
   */
  async approve(
    orderId: string,
    staffId: string | null,
    note?: string,
  ): Promise<void> {
    await this.db.transaction(async (tx) => {
      const order = await this.lockOrder(orderId, tx);
      this.assertTransition(order, OrderStatus.CONFIRMED);
      const items = await this.orderRepository.findItemsByOrderId(orderId, tx);

      if (!order.stockDeducted) {
        await this.deductStock(items, tx);
      }

      await this.orderRepository.update(
        orderId,
        { status: OrderStatus.CONFIRMED, stockDeducted: true },
        tx,
      );
      await this.orderRepository.addStatusHistory(
        orderId,
        OrderStatus.CONFIRMED,
        note ?? STATUS_NOTES[OrderStatus.CONFIRMED],
        tx,
      );
      await this.invoiceRepository.issueForOrder(order, items, staffId, tx);
    });
  }

  /** Fulfilment steps after approval. Stock does not change here. */
  async advance(orderId: string, status: OrderStatus): Promise<void> {
    // Approval and cancellation move stock, so they have their own methods.
    if (status === OrderStatus.CONFIRMED || status === OrderStatus.CANCELLED) {
      throw new Error(`advance() cannot set status "${status}"`);
    }
    await this.db.transaction(async (tx) => {
      const order = await this.lockOrder(orderId, tx);
      this.assertTransition(order, status);
      await this.orderRepository.update(
        orderId,
        {
          status,
          ...(status === OrderStatus.DELIVERED && {
            paymentStatus: 'paid' as const,
          }),
        },
        tx,
      );
      await this.orderRepository.addStatusHistory(
        orderId,
        status,
        STATUS_NOTES[status],
        tx,
      );
    });
  }

  /**
   * Cancel an order: return stock only if it had been taken out, and void the
   * invoice. `allowedFrom` further restricts who may cancel when.
   */
  async cancel(
    orderId: string,
    reason: string,
    allowedFrom?: OrderStatus[],
  ): Promise<void> {
    await this.db.transaction(async (tx) => {
      const order = await this.lockOrder(orderId, tx);
      if (order.status === OrderStatus.CANCELLED) {
        throw new BusinessException(MSG.ORDER_CANCELLED);
      }
      if (allowedFrom && !allowedFrom.includes(order.status as OrderStatus)) {
        throw new BusinessException(MSG.ORDER_CANNOT_CANCEL);
      }
      this.assertTransition(order, OrderStatus.CANCELLED);

      if (order.stockDeducted) {
        const items = await this.orderRepository.findItemsByOrderId(
          orderId,
          tx,
        );
        await this.restoreStock(items, tx);
      }

      await this.orderRepository.update(
        orderId,
        {
          status: OrderStatus.CANCELLED,
          stockDeducted: false,
          cancelReason: reason,
        },
        tx,
      );
      await this.orderRepository.addStatusHistory(
        orderId,
        OrderStatus.CANCELLED,
        reason,
        tx,
      );
      await this.invoiceRepository.voidByOrderId(orderId, reason, tx);
    });
  }

  private async lockOrder(orderId: string, tx: DbExecutor): Promise<Order> {
    const order = await this.orderRepository.lockById(orderId, tx);
    if (!order) throw new BusinessException(MSG.ORDER_NOT_FOUND, 404);
    return order;
  }

  private assertTransition(order: Order, to: OrderStatus) {
    const from = order.status as OrderStatus;
    if (!canTransition(from, to)) {
      throw new OrderTransitionException(from, to);
    }
  }

  /** Throws (rolling the transaction back) if any single line is short. */
  private async deductStock(items: OrderItem[], tx: DbExecutor) {
    const shortages: StockShortage[] = [];

    for (const line of toStockLines(items)) {
      if (line.variantRemoved) {
        shortages.push({
          productName: line.productName,
          requested: line.quantity,
          available: 0,
        });
        continue;
      }
      // Dòng đơn cũ không có biến thể thì trừ vào biến thể mặc định.
      const variantId = await this.stockVariantId(line, tx);
      if (
        variantId &&
        (await this.variantRepository.decrementStock(
          variantId,
          line.quantity,
          tx,
        ))
      ) {
        continue;
      }
      shortages.push({
        productName: line.productName,
        requested: line.quantity,
        available: await this.availableStock(line, tx),
      });
    }

    if (shortages.length) throw new InsufficientStockException(shortages);
  }

  private async restoreStock(items: OrderItem[], tx: DbExecutor) {
    for (const line of toStockLines(items)) {
      if (line.variantRemoved) continue; // no variant left to return it to
      const variantId = await this.stockVariantId(line, tx);
      if (variantId) {
        await this.variantRepository.restoreStock(variantId, line.quantity, tx);
      }
    }
  }

  private async stockVariantId(line: StockLine, tx: DbExecutor) {
    if (line.variantId) return line.variantId;
    const [first] = await this.variantRepository.findByProductId(
      line.productId,
      tx,
    );
    return first?.id;
  }

  /** Sellable stock, for the error message. Inactive or deleted counts as 0. */
  private async availableStock(line: StockLine, tx: DbExecutor) {
    const variantId = await this.stockVariantId(line, tx);
    if (!variantId) return 0;
    const [variant] = await tx
      .select({ stock: variantStock, isActive: productVariants.isActive })
      .from(productVariants)
      .where(eq(productVariants.id, variantId));
    return variant?.isActive ? variant.stock : 0;
  }
}
