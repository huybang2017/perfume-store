/**
 * Integration tests for the sales-staff flows (stock, invoices, date filters,
 * reports) against a real PostgreSQL.
 *
 * They WIPE the tables they use, so they only run against a database on this
 * machine named in TEST_DATABASE_URL, and are skipped when it is not set:
 *
 *   docker run --rm -d --name a4-test -e POSTGRES_USER=a4test \
 *     -e POSTGRES_PASSWORD=a4test -e POSTGRES_DB=a4test \
 *     -p 127.0.0.1:55439:5432 postgres:16-alpine
 *   DATABASE_URL=postgresql://a4test:a4test@127.0.0.1:55439/a4test npx drizzle-kit push --force
 *   TEST_DATABASE_URL=postgresql://a4test:a4test@127.0.0.1:55439/a4test \
 *     npx jest --config ./test/jest-e2e.json sales-staff
 */
import { randomUUID } from 'crypto';
import { eq, sql } from 'drizzle-orm';
import { UserRole, OrderStatus } from '../src/common/constants';
import {
  PaymentMethod,
  PaymentStatus,
} from '../src/common/constants/payment.constants';
import { createDrizzleClient, DrizzleDB } from '../src/database';
import * as schema from '../src/database/schema';
import { CartRepository } from '../src/modules/carts/repositories/cart.repository';
import { CartService } from '../src/modules/carts/services/cart.service';
import { SalesReportService } from '../src/modules/dashboard/services/sales-report.service';
import { InvoiceRepository } from '../src/modules/invoices/repositories/invoice.repository';
import { InvoiceService } from '../src/modules/invoices/services/invoice.service';
import { OrderBulkAction } from '../src/modules/orders/dto/bulk-order.dto';
import { OrderRepository } from '../src/modules/orders/repositories/order.repository';
import { OrderLifecycleService } from '../src/modules/orders/services/order-lifecycle.service';
import { OrderService } from '../src/modules/orders/services/order.service';
import { PaymentRepository } from '../src/modules/payments/repositories/payment.repository';
import { PaymentService } from '../src/modules/payments/services/payment.service';
import { BrandRepository } from '../src/modules/brands/repositories/brand.repository';
import { CategoryRepository } from '../src/modules/categories/repositories/category.repository';
import { ProductRepository } from '../src/modules/products/repositories/product.repository';
import { ProductService } from '../src/modules/products/services/product.service';
import { UserRepository } from '../src/modules/users/repositories/user.repository';
import { VariantRepository } from '../src/modules/products/repositories/variant.repository';
import { VoucherRepository } from '../src/modules/vouchers/repositories/voucher.repository';
import { VoucherService } from '../src/modules/vouchers/services/voucher.service';

const url = process.env.TEST_DATABASE_URL;
if (url && !['localhost', '127.0.0.1'].includes(new URL(url).hostname)) {
  throw new Error('TEST_DATABASE_URL must point to a database on this machine');
}
const describeWithDb = url ? describe : describe.skip;

describeWithDb('Sales staff flows (real PostgreSQL)', () => {
  let db: DrizzleDB;
  let orderRepository: OrderRepository;
  let variantRepository: VariantRepository;
  let lifecycle: OrderLifecycleService;
  let orderService: OrderService;
  let paymentService: PaymentService;
  let paymentRepository: PaymentRepository;
  let cartRepository: CartRepository;
  let invoiceService: InvoiceService;
  let reportService: SalesReportService;

  const customerId = randomUUID();
  const staffId = randomUUID();
  let productId: string;
  let variantA: string;
  let variantB: string;

  beforeAll(() => {
    db = createDrizzleClient(url!);
    const productRepository = new ProductRepository(db);
    variantRepository = new VariantRepository(db);
    orderRepository = new OrderRepository(db);
    cartRepository = new CartRepository(db);
    paymentRepository = new PaymentRepository(db);
    const invoiceRepository = new InvoiceRepository(db);
    const cartService = new CartService(
      cartRepository,
      productRepository,
      variantRepository,
    );
    lifecycle = new OrderLifecycleService(
      db,
      orderRepository,
      variantRepository,
      invoiceRepository,
    );
    orderService = new OrderService(
      orderRepository,
      cartService,
      productRepository,
      variantRepository,
      new VoucherService(new VoucherRepository(db)),
      lifecycle,
    );
    const unused = undefined as never;
    const unconfiguredGateway = { isConfigured: () => false } as never;
    paymentService = new PaymentService(
      paymentRepository,
      orderService,
      orderRepository,
      lifecycle,
      unused,
      unconfiguredGateway,
      unconfiguredGateway,
    );
    invoiceService = new InvoiceService(invoiceRepository);
    reportService = new SalesReportService(db);
  });

  afterAll(async () => {
    await (
      db as unknown as { $client: { end(): Promise<void> } }
    ).$client.end();
  });

  beforeEach(async () => {
    await db.execute(sql`truncate table invoices, payment_history, payments,
      order_status_history, order_items, orders, cart_items, carts,
      product_variants, products, suppliers, users cascade`);
    await db.insert(schema.users).values([
      {
        id: customerId,
        email: 'khach@example.test',
        password: 'x',
        fullName: 'Khách Thử',
        role: 'customer',
      },
      {
        id: staffId,
        email: 'nhanvien@example.test',
        password: 'x',
        fullName: 'Nhân Viên Thử',
        role: 'staff',
      },
    ]);
    productId = randomUUID();
    await db.insert(schema.products).values({
      id: productId,
      name: 'Nước hoa thử',
      slug: 'nuoc-hoa-thu',
      price: '100000',
    });
    variantA = randomUUID();
    variantB = randomUUID();
    await db.insert(schema.productVariants).values([
      { id: variantA, productId, sku: 'A', price: '100000' },
      { id: variantB, productId, sku: 'B', price: '200000' },
    ]);
    await db.insert(schema.inventories).values([
      { variantId: variantA, quantity: 10 },
      { variantId: variantB, quantity: 5 },
    ]);
  });

  // ---------- helpers ----------
  const stockOf = async (id: string) =>
    (await variantRepository.findById(id))!.stock;

  const productStock = async () =>
    (await variantRepository.findByProductId(productId)).reduce(
      (sum, v) => sum + v.stock,
      0,
    );

  const setStock = (variantId: string, quantity: number) =>
    db
      .update(schema.inventories)
      .set({ quantity })
      .where(eq(schema.inventories.variantId, variantId));

  const stocks = async () => ({
    a: await stockOf(variantA),
    b: await stockOf(variantB),
    product: await productStock(),
  });

  const fillCart = async (lines: [string, number][]) => {
    const cart = await cartRepository.findOrCreateByUserId(
      customerId,
      randomUUID(),
    );
    for (const [variantId, quantity] of lines) {
      await cartRepository.addItem({
        id: randomUUID(),
        cartId: cart.id,
        productId,
        variantId,
        quantity,
      });
    }
  };

  let orderSequence = 0;
  const placeOrder = async (lines: [string, number][]) => {
    await fillCart(lines);
    // order numbers come from the clock; keep two quick orders distinct
    await new Promise((resolve) => setTimeout(resolve, 2));
    orderSequence += 1;
    const res = await orderService.checkout(customerId, {
      shippingAddress: {
        fullName: 'Người Nhận',
        phone: '0900000000',
        street: '1 Đường Thử',
        province: 'Hà Nội',
      },
    });
    return res.data;
  };

  const orderOf = async (id: string) => (await orderRepository.findById(id))!;
  const invoiceOf = async (id: string) =>
    (await invoiceService.findByOrder(id)).data;

  const startPayment = async (
    orderId: string,
    method = PaymentMethod.BANK_TRANSFER,
  ) => {
    const order = await orderOf(orderId);
    return paymentRepository.create({
      id: randomUUID(),
      orderId,
      paymentMethod: method,
      paymentStatus: PaymentStatus.PENDING,
      amount: order.total,
      transactionId: order.orderNumber,
      idempotencyKey: randomUUID(),
    });
  };

  const setCreatedAt = (orderId: string, utc: string) =>
    db
      .update(schema.orders)
      .set({ createdAt: new Date(utc) })
      .where(eq(schema.orders.id, orderId));

  // ---------- stock flow ----------
  it('checkout only checks availability and does not take stock', async () => {
    const order = await placeOrder([[variantA, 3]]);
    expect(order.status).toBe('pending');
    expect((await orderOf(order.id)).stockDeducted).toBe(false);
    expect(await stocks()).toEqual({ a: 10, b: 5, product: 15 });
    expect(await invoiceOf(order.id)).toBeNull();

    await expect(placeOrder([[variantB, 6]])).rejects.toThrow(
      /Insufficient stock/,
    );
  });

  it('approval takes stock for every item and issues an invoice snapshot', async () => {
    const order = await placeOrder([
      [variantA, 3],
      [variantB, 2],
    ]);
    await orderService.updateStatus(
      order.id,
      { status: OrderStatus.CONFIRMED },
      staffId,
    );

    expect(await stocks()).toEqual({ a: 7, b: 3, product: 10 });
    expect((await orderOf(order.id)).stockDeducted).toBe(true);
    const invoice = (await invoiceOf(order.id))!;
    expect(invoice).toMatchObject({
      status: 'issued',
      orderNumber: order.orderNumber,
      customerName: 'Người Nhận',
      customerEmail: 'khach@example.test',
      customerAddress: '1 Đường Thử, Hà Nội',
      issuedByName: 'Nhân Viên Thử',
      total: 700000,
    });
    expect(invoice.items).toHaveLength(2);

    // the snapshot does not follow later changes
    await db
      .update(schema.users)
      .set({ email: 'moi@example.test' })
      .where(eq(schema.users.id, customerId));
    expect((await invoiceOf(order.id))!.customerEmail).toBe(
      'khach@example.test',
    );
  });

  it('approval is all or nothing and says which item is short', async () => {
    const order = await placeOrder([
      [variantA, 3],
      [variantB, 4],
    ]);
    await setStock(variantB, 1);

    await expect(lifecycle.approve(order.id, staffId)).rejects.toThrow(
      /Không đủ tồn kho.*cần 4, còn 1/,
    );

    expect(await stocks()).toEqual({ a: 10, b: 1, product: 11 });
    expect((await orderOf(order.id)).status).toBe('pending');
    expect((await orderOf(order.id)).stockDeducted).toBe(false);
    expect(await invoiceOf(order.id)).toBeNull();
  });

  it('decrementStock reports failure on PostgreSQL', async () => {
    expect(await variantRepository.decrementStock(variantB, 6)).toBeUndefined();
    expect(
      await variantRepository.decrementStock(randomUUID(), 1),
    ).toBeUndefined();
    expect((await variantRepository.decrementStock(variantB, 5))!.stock).toBe(
      0,
    );
  });

  it('cancelling a pending order returns nothing', async () => {
    const order = await placeOrder([[variantA, 3]]);
    await orderService.cancel(order.id, customerId, UserRole.CUSTOMER, {
      reason: 'Đổi ý',
    });
    expect(await stocks()).toEqual({ a: 10, b: 5, product: 15 });
  });

  it('cancelling an approved order returns stock exactly once and voids the invoice', async () => {
    const order = await placeOrder([
      [variantA, 3],
      [variantB, 2],
    ]);
    await lifecycle.approve(order.id, staffId);
    await orderService.cancel(order.id, staffId, UserRole.STAFF, {
      reason: 'Hết hàng thật',
    });

    expect(await stocks()).toEqual({ a: 10, b: 5, product: 15 });
    expect((await orderOf(order.id)).stockDeducted).toBe(false);
    expect(await invoiceOf(order.id)).toMatchObject({
      status: 'void',
      voidReason: 'Hết hàng thật',
    });
    await expect(
      orderService.cancel(order.id, staffId, UserRole.STAFF),
    ).rejects.toThrow();
    expect(await stocks()).toEqual({ a: 10, b: 5, product: 15 });
  });

  it('choosing "cancelled" in the status endpoint also returns stock', async () => {
    const order = await placeOrder([[variantA, 4]]);
    await lifecycle.approve(order.id, staffId);
    await orderService.updateStatus(
      order.id,
      { status: OrderStatus.CANCELLED },
      staffId,
    );
    expect(await stockOf(variantA)).toBe(10);
    expect((await invoiceOf(order.id))!.status).toBe('void');
  });

  it('rejects invalid status transitions', async () => {
    const order = await placeOrder([[variantA, 1]]);
    const setStatus = (status: OrderStatus) =>
      orderService.updateStatus(order.id, { status }, staffId);

    await expect(setStatus(OrderStatus.SHIPPED)).rejects.toThrow(
      /Không thể chuyển/,
    );
    await expect(setStatus(OrderStatus.PENDING)).rejects.toThrow();
    await setStatus(OrderStatus.CONFIRMED);
    await expect(setStatus(OrderStatus.CONFIRMED)).rejects.toThrow();
    await expect(setStatus(OrderStatus.PENDING)).rejects.toThrow();
    await setStatus(OrderStatus.PROCESSING);
    await expect(
      orderService.cancel(order.id, customerId, UserRole.CUSTOMER),
    ).rejects.toThrow();
    await setStatus(OrderStatus.SHIPPED);
    await setStatus(OrderStatus.DELIVERED);
    await expect(setStatus(OrderStatus.CANCELLED)).rejects.toThrow();
    await expect(
      orderService.cancel(order.id, staffId, UserRole.ADMIN),
    ).rejects.toThrow();
    expect(await stockOf(variantA)).toBe(9);
    expect((await orderOf(order.id)).paymentStatus).toBe('paid');
  });

  it('concurrent approval and cancellation never move stock twice', async () => {
    const order = await placeOrder([[variantA, 3]]);
    const approvals = await Promise.allSettled(
      Array.from({ length: 4 }, () => lifecycle.approve(order.id, staffId)),
    );
    expect(approvals.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    expect(await stockOf(variantA)).toBe(7);

    const cancels = await Promise.allSettled(
      Array.from({ length: 4 }, () => lifecycle.cancel(order.id, 'Hủy')),
    );
    expect(cancels.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    expect(await stockOf(variantA)).toBe(10);
  });

  it('two orders competing for the last units: only one is approved', async () => {
    const first = await placeOrder([[variantB, 4]]);
    const second = await placeOrder([[variantB, 4]]);
    const results = await Promise.allSettled([
      lifecycle.approve(first.id, staffId),
      lifecycle.approve(second.id, staffId),
    ]);
    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    expect(await stocks()).toEqual({ a: 10, b: 1, product: 11 });
  });

  it('keeps the product total right when two variants are approved at once', async () => {
    for (let round = 0; round < 3; round += 1) {
      const first = await placeOrder([[variantA, 1]]);
      const second = await placeOrder([[variantB, 1]]);
      await Promise.all([
        lifecycle.approve(first.id, staffId),
        lifecycle.approve(second.id, staffId),
      ]);
    }
    expect(await stocks()).toEqual({ a: 7, b: 2, product: 9 });
  });

  it('bulk approval reports the orders it could not approve', async () => {
    const first = await placeOrder([[variantB, 4]]);
    const second = await placeOrder([[variantB, 4]]);
    const res = await orderService.bulkAction(
      { ids: [first.id, second.id], action: OrderBulkAction.CONFIRM },
      staffId,
    );
    expect(res.data.succeeded).toBe(1);
    expect(res.data.failed).toEqual([
      expect.objectContaining({
        id: second.id,
        orderNumber: second.orderNumber,
        reason: expect.stringContaining('Không đủ tồn kho'),
      }),
    ]);

    const cancelled = await orderService.bulkAction(
      { ids: [first.id, second.id], action: OrderBulkAction.CANCEL },
      staffId,
    );
    expect(cancelled.data.succeeded).toBe(2);
    expect(await stockOf(variantB)).toBe(5);
  });

  // ---------- payments ----------
  it('a successful payment approves the order through the stock flow', async () => {
    const order = await placeOrder([[variantA, 2]]);
    const payment = await startPayment(order.id);

    await paymentService.markPaid(payment, 'TXN', 'ok');

    expect(await stockOf(variantA)).toBe(8);
    expect((await orderOf(order.id)).status).toBe('confirmed');
    expect(await invoiceOf(order.id)).toMatchObject({
      paymentStatus: 'paid',
      issuedBy: null,
    });
    // a repeated callback, even with a stale payment row, changes nothing
    await paymentService.markPaid(payment, 'TXN', 'ok');
    expect(await stockOf(variantA)).toBe(8);
  });

  it('a payment for an order that is short stays pending but is recorded', async () => {
    const order = await placeOrder([[variantB, 4]]);
    await setStock(variantB, 0);
    const payment = await startPayment(order.id);

    const result = await paymentService.markPaid(payment, 'TXN', 'ok');

    expect(result.warning).toMatch(/chưa duyệt được đơn/);
    expect(await orderOf(order.id)).toMatchObject({
      status: 'pending',
      paymentStatus: 'paid',
      stockDeducted: false,
    });
    expect(await stockOf(variantB)).toBe(0);
  });

  it('a late payment does not revive a cancelled order or move it backwards', async () => {
    const cancelled = await placeOrder([[variantA, 2]]);
    const latePayment = await startPayment(cancelled.id);
    await lifecycle.cancel(cancelled.id, 'Hủy');
    const result = await paymentService.markPaid(latePayment, 'TXN', 'ok');
    expect(result.warning).toMatch(/cần hoàn tiền/);
    expect((await orderOf(cancelled.id)).status).toBe('cancelled');

    const shipped = await placeOrder([[variantA, 2]]);
    const payment = await startPayment(shipped.id);
    await lifecycle.approve(shipped.id, staffId);
    await lifecycle.advance(shipped.id, OrderStatus.PROCESSING);
    await paymentService.markPaid(payment, 'TXN', 'ok');
    expect((await orderOf(shipped.id)).status).toBe('processing');
    expect(await stockOf(variantA)).toBe(8);
  });

  it('a failed payment leaves stock alone, so cancelling returns it only once', async () => {
    const pending = await placeOrder([[variantA, 2]]);
    const pendingPayment = await startPayment(pending.id);
    await paymentService.markFailed(pendingPayment.id, 'declined');
    await paymentService.markFailed(pendingPayment.id, 'declined again');
    expect(await stockOf(variantA)).toBe(10);
    await lifecycle.cancel(pending.id, 'Hủy');
    expect(await stockOf(variantA)).toBe(10);

    const approved = await placeOrder([[variantA, 2]]);
    const approvedPayment = await startPayment(approved.id);
    await lifecycle.approve(approved.id, staffId);
    await paymentService.markFailed(approvedPayment.id, 'declined');
    expect(await stockOf(variantA)).toBe(8);
    await lifecycle.cancel(approved.id, 'Hủy');
    expect(await stockOf(variantA)).toBe(10);
  });

  it('a bank transfer confirmed by staff is invoiced under their name', async () => {
    const order = await placeOrder([[variantA, 1]]);
    const payment = await startPayment(order.id);

    await paymentService.confirmBankTransfer(payment.id, staffId);

    expect(await stockOf(variantA)).toBe(9);
    expect(await invoiceOf(order.id)).toMatchObject({
      issuedBy: staffId,
      issuedByName: 'Nhân Viên Thử',
    });
  });

  it('a customer can only self-confirm a demo gateway payment', async () => {
    for (const method of [PaymentMethod.COD, PaymentMethod.BANK_TRANSFER]) {
      const order = await placeOrder([[variantA, 1]]);
      await startPayment(order.id, method);
      await expect(
        paymentService.demoConfirmGateway(order.id, customerId),
      ).rejects.toThrow(/chế độ demo/);
      expect((await orderOf(order.id)).status).toBe('pending');
    }
    expect(await stockOf(variantA)).toBe(10);

    const online = await placeOrder([[variantA, 1]]);
    await startPayment(online.id, PaymentMethod.VNPAY);
    await paymentService.demoConfirmGateway(online.id, customerId);
    expect((await orderOf(online.id)).status).toBe('confirmed');
    expect(await stockOf(variantA)).toBe(9);
  });

  // ---------- date filters, invoices, reports ----------
  it('date filters include the whole end day in Vietnam time', async () => {
    const early = await placeOrder([[variantA, 1]]);
    const late = await placeOrder([[variantA, 1]]);
    const nextDay = await placeOrder([[variantA, 1]]);
    await setCreatedAt(early.id, '2026-03-09T17:00:00Z'); // 10/03 00:00 VN
    await setCreatedAt(late.id, '2026-03-10T16:59:59Z'); // 10/03 23:59 VN
    await setCreatedAt(nextDay.id, '2026-03-10T17:00:00Z'); // 11/03 00:00 VN

    const res = await orderService.findAll(
      { dateFrom: '2026-03-10', dateTo: '2026-03-10' },
      staffId,
      UserRole.STAFF,
    );
    expect(res.data.map((o) => o.id).sort()).toEqual(
      [early.id, late.id].sort(),
    );
    await expect(
      orderService.findAll({ dateTo: '2026-02-30' }, staffId, UserRole.STAFF),
    ).rejects.toThrow(/Ngày không hợp lệ/);
  });

  it('lists invoices by issue period and search, totalling only valid ones', async () => {
    const kept = await placeOrder([[variantA, 1]]);
    const voided = await placeOrder([[variantA, 2]]);
    const older = await placeOrder([[variantA, 1]]);
    for (const order of [kept, voided, older]) {
      await lifecycle.approve(order.id, staffId);
    }
    await lifecycle.cancel(voided.id, 'Hủy');
    const setIssuedAt = (orderId: string, utc: string) =>
      db
        .update(schema.invoices)
        .set({ issuedAt: new Date(utc) })
        .where(eq(schema.invoices.orderId, orderId));
    await setIssuedAt(kept.id, '2026-03-31T16:30:00Z'); // 31/03 23:30 VN
    await setIssuedAt(voided.id, '2026-03-15T05:00:00Z');
    await setIssuedAt(older.id, '2026-02-28T16:59:00Z'); // 28/02 VN

    const march = await invoiceService.findAll({
      dateFrom: '2026-03-01',
      dateTo: '2026-03-31',
    });
    expect(march.data.map((i) => i.orderId)).toEqual([kept.id, voided.id]);
    expect(march.meta).toMatchObject({
      total: 2,
      issuedCount: 1,
      voidCount: 1,
      issuedAmount: 100000,
    });

    const found = await invoiceService.findAll({
      search: older.orderNumber.toLowerCase(),
    });
    expect(found.data.map((i) => i.orderId)).toEqual([older.id]);
    const onlyVoid = await invoiceService.findAll({ status: 'void' });
    expect(onlyVoid.data.map((i) => i.orderId)).toEqual([voided.id]);
  });

  it('reports cover the whole range and ignore cancelled orders', async () => {
    const approved = await placeOrder([[variantA, 2]]); // 200000
    const pending = await placeOrder([[variantB, 1]]); // 200000
    const cancelled = await placeOrder([[variantB, 5]]);
    await lifecycle.approve(approved.id, staffId);
    await lifecycle.cancel(cancelled.id, 'Hủy');
    await setCreatedAt(approved.id, '2026-01-31T17:00:00Z'); // 01/02 VN
    await setCreatedAt(pending.id, '2026-03-31T16:00:00Z'); // 31/03 VN
    await setCreatedAt(cancelled.id, '2026-02-10T03:00:00Z');

    const daily = (await reportService.getReport('2026-02-01', '2026-03-31'))
      .data;
    expect(daily.groupBy).toBe('day');
    expect(daily.series).toHaveLength(59);
    expect(daily.series[0]).toEqual({
      period: '2026-02-01',
      orders: 1,
      revenue: 200000,
    });
    expect(daily.series[58]).toEqual({
      period: '2026-03-31',
      orders: 1,
      revenue: 0,
    });
    expect(daily.summary).toMatchObject({
      totalOrders: 3,
      approvedOrders: 1,
      pendingOrders: 1,
      cancelledOrders: 1,
      revenue: 200000,
      averageOrderValue: 200000,
    });
    expect(daily.bestSellers).toEqual([
      expect.objectContaining({ productId, quantity: 3, amount: 400000 }),
    ]);

    const yearly = (await reportService.getReport('2026-01-01', '2026-12-31'))
      .data;
    expect(yearly.groupBy).toBe('month');
    expect(yearly.series).toHaveLength(12);
    expect(yearly.series[1]).toMatchObject({
      period: '2026-02',
      revenue: 200000,
    });

    await expect(
      reportService.getReport('2026-03-02', '2026-03-01'),
    ).rejects.toThrow();
    await expect(reportService.getReport()).rejects.toThrow();
  });
  // ---------- foreign keys ----------
  const productService = () =>
    new ProductService(
      new ProductRepository(db),
      variantRepository,
      new CategoryRepository(db),
      new BrandRepository(db),
    );

  const variantInput = (id: string | undefined, sku: string) => ({
    id,
    sku,
    price: 100000,
    optionValues: {},
  });

  it('saving variants keeps existing rows, so carts and order lines stay linked', async () => {
    const order = await placeOrder([[variantA, 1]]);
    await fillCart([[variantB, 1]]);

    // the two kept variants also swap their SKUs
    await variantRepository.saveProductVariants(
      productId,
      [],
      [variantInput(variantA, 'B'), variantInput(variantB, 'A')],
    );

    const items = await orderRepository.findItemsByOrderId(order.id);
    expect(items[0].variantId).toBe(variantA);
    expect(await db.select().from(schema.cartItems)).toHaveLength(1);
    expect((await variantRepository.findById(variantA))!.sku).toBe('B');
    await lifecycle.approve(order.id, staffId);
    expect(await stockOf(variantA)).toBe(9);
  });

  it('removing an ordered variant keeps the line but it can no longer be approved', async () => {
    const approved = await placeOrder([[variantA, 1]]);
    await lifecycle.approve(approved.id, staffId);
    const pending = await placeOrder([[variantA, 2]]);

    await variantRepository.saveProductVariants(
      productId,
      [],
      [variantInput(variantB, 'B')],
    );

    const [line] = await orderRepository.findItemsByOrderId(pending.id);
    expect(line).toMatchObject({ variantId: null, sku: 'A', productId });
    expect(await db.select().from(schema.cartItems)).toHaveLength(0);
    await expect(lifecycle.approve(pending.id, staffId)).rejects.toThrow();
    // nothing is left to return the stock to, and other stock is untouched
    await lifecycle.cancel(approved.id, 'Thử hủy');
    expect(await productStock()).toBe(5);
    expect(await invoiceOf(approved.id)).toMatchObject({ status: 'void' });
  });

  it('archives a product that has orders instead of deleting it', async () => {
    const order = await placeOrder([[variantA, 1]]);
    const res = await productService().remove(productId);

    expect(res.data).toEqual({ deleted: 0, archived: 1 });
    const [product] = await db.select().from(schema.products);
    expect(product).toMatchObject({ status: 'archived', isActive: false });
    expect(await orderRepository.findItemsByOrderId(order.id)).toHaveLength(1);
    await expect(
      new ProductRepository(db).delete(productId),
    ).rejects.toThrow();
  });

  it('deletes a product without orders together with everything it owns', async () => {
    await fillCart([[variantA, 1]]);
    await db.insert(schema.reviews).values({
      id: randomUUID(),
      productId,
      userId: customerId,
      rating: 5,
    });

    const res = await productService().remove(productId);

    expect(res.data).toEqual({ deleted: 1, archived: 0 });
    expect(await db.select().from(schema.productVariants)).toHaveLength(0);
    expect(await db.select().from(schema.cartItems)).toHaveLength(0);
    expect(await db.select().from(schema.reviews)).toHaveLength(0);
  });

  it('keeps the invoice when the staff account that issued it is removed', async () => {
    const order = await placeOrder([[variantA, 1]]);
    await lifecycle.approve(order.id, staffId);
    const users = new UserRepository(db);

    await db.transaction((tx) => users.hardDelete(tx, staffId));

    expect(await invoiceOf(order.id)).toMatchObject({
      issuedBy: null,
      issuedByName: 'Nhân Viên Thử',
    });
    // the customer has orders: the database refuses to delete them
    await expect(
      db.transaction((tx) => users.hardDelete(tx, customerId)),
    ).rejects.toThrow();
  });
});
