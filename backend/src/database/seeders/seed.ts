/**
 * Demo data for the perfume store: every table gets rows.
 * Run on an EMPTY database that already has the schema (pnpm run db:migrate):
 *
 *   pnpm run db:seed
 *
 * IDs and dates are fixed, so every run produces the same data. The passwords
 * below are for grading and demos only; the script refuses to run in production.
 */
import * as bcrypt from 'bcrypt';
import { createHash } from 'crypto';
import { sql } from 'drizzle-orm';
import 'dotenv/config';
import { createDrizzleClient } from '../index';
import * as schema from '../schema';
import {
  CATEGORY_DEFS,
  Gender,
  PERFUMES,
  PerfumeSeed,
  slugify,
} from './perfume-catalog';
import {
  CustomerKey,
  DEMO_ORDERS,
  DemoOrder,
  DemoPayment,
  DemoStatus,
  StaffKey,
} from './demo-orders';

const PASSWORDS = {
  admin: 'Admin@123',
  staff: 'Staff@123',
  customer: 'Customer@123',
} as const;

/** Fixed bcrypt salt so the exported SQL script does not change on each run */
const DEMO_SALT = '$2b$10$PerfumeStoreDemoSalt.u';

const SHIPPING_FEE = 30000;
/** Variants the demo shows as sold out */
const SOLD_OUT = new Set(['black-paw-bu-zhi-chun:full']);

/** A stable UUID (v4 layout) for a readable key */
function uid(key: string): string {
  const h = createHash('sha1').update(`perfume-store:${key}`).digest('hex');
  const variant = ((parseInt(h[16], 16) & 3) | 8).toString(16);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-4${h.slice(13, 16)}-${variant}${h.slice(17, 20)}-${h.slice(20, 32)}`;
}

/** 'YYYY-MM-DD HH:mm' in Vietnam time */
const vn = (value: string) => new Date(`${value.replace(' ', 'T')}:00+07:00`);
const plusHours = (date: Date, hours: number) =>
  new Date(date.getTime() + hours * 3_600_000);

const CATALOG_DATE = vn('2026-05-20 09:00');

// ---------------------------------------------------------------- accounts

type UserKey = 'admin' | StaffKey | CustomerKey;

const ACCOUNTS: Record<
  UserKey,
  { fullName: string; phone: string; role: 'admin' | 'staff' | 'customer' }
> = {
  admin: { fullName: 'Quản trị viên', phone: '0900000001', role: 'admin' },
  nhanvien1: { fullName: 'Nhân viên Bán hàng 1', phone: '0900000002', role: 'staff' },
  nhanvien2: { fullName: 'Nhân viên Bán hàng 2', phone: '0900000003', role: 'staff' },
  khach1: { fullName: 'Khách Hàng Một', phone: '0900000011', role: 'customer' },
  khach2: { fullName: 'Khách Hàng Hai', phone: '0900000012', role: 'customer' },
  khach3: { fullName: 'Khách Hàng Ba', phone: '0900000013', role: 'customer' },
  khach4: { fullName: 'Khách Hàng Bốn', phone: '0900000014', role: 'customer' },
};

/** Vai trò mẫu do quản trị viên tạo, minh hoạ phân quyền bằng ô tick. */
const STAFF_ROLES = [
  {
    id: uid('staff-role:cashier'),
    name: 'Thu ngân',
    description: 'Duyệt đơn, xem hoá đơn và quản lý thanh toán',
    permissions: [
      'dashboard.view',
      'orders.view',
      'orders.approve',
      'invoices.view',
      'payments.manage',
    ],
  },
  {
    id: uid('staff-role:stock'),
    name: 'Quản lý hàng hoá',
    description: 'Quản lý sản phẩm, danh mục và tồn kho',
    permissions: ['products.manage', 'catalog.manage', 'inventory.manage'],
  },
];
const ASSIGNED_ROLES: Partial<Record<UserKey, string>> = {
  nhanvien2: STAFF_ROLES[0].id,
};

const email = (key: UserKey) => `${key}@perfume.test`;
const userId = (key: UserKey) => uid(`user:${key}`);

const ADDRESSES: Record<CustomerKey, Record<'street' | 'ward' | 'district' | 'province', string>> = {
  khach1: { street: '12 Đường Mẫu', ward: 'Phường Dịch Vọng', district: 'Quận Cầu Giấy', province: 'Hà Nội' },
  khach2: { street: '34 Đường Thử Nghiệm', ward: 'Phường Bến Nghé', district: 'Quận 1', province: 'TP. Hồ Chí Minh' },
  khach3: { street: '56 Đường Minh Hoạ', ward: 'Phường Hải Châu 1', district: 'Quận Hải Châu', province: 'Đà Nẵng' },
  khach4: { street: '78 Đường Ví Dụ', ward: 'Phường Tân An', district: 'Quận Ninh Kiều', province: 'Cần Thơ' },
};

// ---------------------------------------------------------------- catalogue

function buildCatalog() {
  const categories = (Object.keys(CATEGORY_DEFS) as Gender[]).map(
    (gender, i) => ({
      id: uid(`category:${gender}`),
      ...CATEGORY_DEFS[gender],
      sortOrder: i + 1,
      createdAt: CATALOG_DATE,
      updatedAt: CATALOG_DATE,
    }),
  );

  const brandNames = [...new Set(PERFUMES.map((p) => p.brand))];
  const brands = brandNames.map((name) => ({
    id: uid(`brand:${slugify(name)}`),
    name,
    slug: slugify(name),
    createdAt: CATALOG_DATE,
    updatedAt: CATALOG_DATE,
  }));

  const products: schema.NewProduct[] = [];
  const variants: (schema.NewProductVariant & { stock: number })[] = [];
  const options: schema.NewProductOption[] = [];
  const optionValues: (typeof schema.productOptionValues.$inferInsert)[] = [];
  const variantLinks: (typeof schema.variantOptionValues.$inferInsert)[] = [];
  const images: schema.NewProductImage[] = [];
  const bySlug = new Map<string, { item: PerfumeSeed; index: number }>();

  PERFUMES.forEach((item, index) => {
    const slug = slugify(item.name);
    bySlug.set(slug, { item, index });
    const productId = uid(`product:${slug}`);
    const image = `https://placehold.co/600x800?text=${encodeURIComponent(item.name)}`;
    // One minute apart, so "newest first" has a stable order
    const createdAt = plusHours(CATALOG_DATE, index / 60);

    products.push({
      id: productId,
      name: item.name,
      slug,
      description: `${item.name} – chính hãng, có bản chiết ${item.decantMl}ml và full size ${item.fullMl}ml.`,
      price: String(item.decantPrice),
      sku: `NH-${String(index + 1).padStart(3, '0')}`,
      images: [image],
      thumbnailUrl: image,
      categoryId: uid(`category:${item.gender}`),
      brandId: uid(`brand:${slugify(item.brand)}`),
      isFeatured: !!item.featured,
      isActive: true,
      status: 'active',
      createdAt,
      updatedAt: createdAt,
    });
    images.push({
      id: uid(`image:${slug}`),
      productId,
      imageUrl: image,
      sortOrder: 0,
      createdAt,
    });

    const optionId = uid(`option:${slug}`);
    options.push({ id: optionId, productId, name: 'Dung tích', sortOrder: 0, createdAt });

    const sizes = [
      {
        size: 'decant' as const,
        label: `${item.decantMl}ml (Chiết)`,
        sku: `${slug}-${item.decantMl}ml`,
        price: item.decantPrice,
        stock: item.decantStock,
        weight: 30,
      },
      {
        size: 'full' as const,
        label: `Full ${item.fullMl}ml (Chính hãng)`,
        sku: `${slug}-full-${item.fullMl}ml`,
        price: item.fullPrice,
        stock: item.fullStock,
        weight: item.fullMl * 4,
      },
    ];
    sizes.forEach((s, i) => {
      const variantId = uid(`variant:${slug}:${s.size}`);
      const valueId = uid(`value:${slug}:${s.size}`);
      const at = plusHours(createdAt, i / 3600); // the decant stays first
      optionValues.push({ id: valueId, optionId, value: s.label, sortOrder: i, createdAt: at });
      variants.push({
        id: variantId,
        productId,
        sku: s.sku.toUpperCase().slice(0, 100),
        price: String(s.price),
        stock: SOLD_OUT.has(`${slug}:${s.size}`) ? 0 : s.stock,
        weight: String(s.weight),
        isActive: true,
        imageUrl: image,
        createdAt: at,
        updatedAt: at,
      });
      variantLinks.push({ id: uid(`link:${slug}:${s.size}`), variantId, optionValueId: valueId });
      images.push({
        id: uid(`image:${slug}:${s.size}`),
        productId,
        variantId,
        imageUrl: image,
        sortOrder: 0,
        createdAt: at,
      });
    });
  });

  return { categories, brands, products, variants, options, optionValues, variantLinks, images, bySlug };
}

// ---------------------------------------------------------------- vouchers

const VOUCHERS = [
  {
    code: 'SAVE10',
    description: 'Giảm 10% cho đơn từ 500.000 ₫, tối đa 100.000 ₫',
    type: 'percentage' as const,
    value: 10,
    minOrderAmount: 500000,
    maxDiscount: 100000,
    usageLimit: 100,
    startsAt: vn('2026-06-01 00:00'),
    expiresAt: vn('2027-12-31 23:59'),
    isActive: true,
  },
  {
    code: 'GIAM50K',
    description: 'Giảm 50.000 ₫ cho đơn từ 1.000.000 ₫',
    type: 'fixed' as const,
    value: 50000,
    minOrderAmount: 1000000,
    maxDiscount: null,
    usageLimit: 50,
    startsAt: vn('2026-08-01 00:00'),
    expiresAt: vn('2027-12-31 23:59'),
    isActive: true,
  },
  {
    code: 'HE2026',
    description: 'Khuyến mãi hè 2026 (đã hết hạn)',
    type: 'percentage' as const,
    value: 15,
    minOrderAmount: 800000,
    maxDiscount: 200000,
    usageLimit: 20,
    startsAt: vn('2026-06-01 00:00'),
    expiresAt: vn('2026-08-31 23:59'),
    isActive: false,
  },
];

function discountFor(code: string | undefined, subtotal: number): number {
  if (!code) return 0;
  const voucher = VOUCHERS.find((v) => v.code === code);
  if (!voucher || subtotal < voucher.minOrderAmount) {
    throw new Error(`Demo order cannot use voucher ${code}`);
  }
  const raw =
    voucher.type === 'percentage' ? (subtotal * voucher.value) / 100 : voucher.value;
  return Math.min(raw, voucher.maxDiscount ?? raw, subtotal);
}

// ---------------------------------------------------------------- orders

const FULFILMENT: DemoStatus[] = ['confirmed', 'processing', 'shipped', 'delivered'];
/** hours after the order was placed */
const STEP_HOURS: Record<string, number> = {
  confirmed: 3,
  processing: 20,
  shipped: 30,
  delivered: 78,
};
const STEP_NOTES: Record<string, string> = {
  confirmed: 'Đơn hàng đã được duyệt',
  processing: 'Đơn hàng đang được đóng gói',
  shipped: 'Đã bàn giao cho đơn vị vận chuyển',
  delivered: 'Giao hàng thành công',
};
const AUTO_APPROVE_NOTE = 'Thanh toán thành công — đơn hàng được duyệt tự động';

type PaymentState = (typeof schema.paymentStatusEnum.enumValues)[number];

const PAYMENTS: Record<
  DemoPayment,
  { method: 'COD' | 'BANK_TRANSFER' | 'VNPAY' | 'MOMO'; label: string; initial: PaymentState }
> = {
  cod: { method: 'COD', label: 'Cash on delivery', initial: 'PENDING' },
  bank: { method: 'BANK_TRANSFER', label: 'Bank transfer', initial: 'PENDING' },
  bank_waiting: { method: 'BANK_TRANSFER', label: 'Bank transfer', initial: 'PENDING' },
  bank_refunded: { method: 'BANK_TRANSFER', label: 'Bank transfer', initial: 'PENDING' },
  vnpay: { method: 'VNPAY', label: 'VNPay', initial: 'PROCESSING' },
  momo_failed: { method: 'MOMO', label: 'MoMo', initial: 'PROCESSING' },
};

function buildOrders(catalog: ReturnType<typeof buildCatalog>) {
  const orders: schema.NewOrder[] = [];
  const items: schema.NewOrderItem[] = [];
  const history: schema.NewOrderStatusHistory[] = [];
  const payments: schema.NewPayment[] = [];
  const paymentHistory: schema.NewPaymentHistory[] = [];
  const invoices: schema.NewInvoice[] = [];
  const voucherUses = new Map<string, number>();
  const stockById = new Map(catalog.variants.map((v) => [v.id, v]));

  DEMO_ORDERS.forEach((demo: DemoOrder, index) => {
    const key = `order:${index + 1}`;
    const orderId = uid(key);
    const placedAt = vn(demo.placedAt);
    // Same format as checkout: 'DH' + the last 9 digits of the clock
    const orderNumber = `DH${String(placedAt.getTime() + index + 1).slice(-9)}`;

    const approved =
      FULFILMENT.includes(demo.status) || !!demo.cancelledAfterApproval;
    const stockDeducted = approved && demo.status !== 'cancelled';
    const autoApproved = demo.payment === 'vnpay';
    if (approved && !autoApproved && !demo.approver) {
      throw new Error(`${key}: an approved order needs an approver`);
    }

    const orderLines = demo.lines.map((l, i) => {
      const found = catalog.bySlug.get(l.product);
      if (!found) throw new Error(`${key}: unknown product ${l.product}`);
      const variantId = uid(`variant:${l.product}:${l.size}`);
      const variant = stockById.get(variantId)!;
      if (stockDeducted) {
        variant.stock -= l.quantity;
        if (variant.stock < 0) throw new Error(`${key}: ${l.product} oversold`);
      }
      const label =
        l.size === 'decant'
          ? `${found.item.decantMl}ml (Chiết)`
          : `Full ${found.item.fullMl}ml (Chính hãng)`;
      const unitPrice = Number(variant.price);
      return {
        id: uid(`${key}:item:${i}`),
        productId: variant.productId,
        variantId,
        productName: found.item.name,
        variantName: `Dung tích: ${label}`,
        sku: variant.sku,
        productImage: variant.imageUrl ?? null,
        quantity: l.quantity,
        unitPrice,
        totalPrice: unitPrice * l.quantity,
      };
    });
    for (const l of orderLines) {
      items.push({
        ...l,
        orderId,
        quantity: String(l.quantity),
        unitPrice: String(l.unitPrice),
        totalPrice: String(l.totalPrice),
      });
    }

    const subtotal = orderLines.reduce((sum, l) => sum + l.totalPrice, 0);
    const discount = discountFor(demo.voucher, subtotal);
    if (demo.voucher) {
      voucherUses.set(demo.voucher, (voucherUses.get(demo.voucher) ?? 0) + 1);
    }
    const total = subtotal - discount + SHIPPING_FEE;
    const customer = ACCOUNTS[demo.customer];
    const address = ADDRESSES[demo.customer];

    // ---- timeline ----
    let lastAt = placedAt;
    const addStep = (status: DemoStatus, at: Date, note: string) => {
      history.push({
        id: uid(`${key}:history:${history.length}`),
        orderId,
        status,
        note,
        createdAt: at,
      });
      lastAt = at;
    };
    addStep('pending', placedAt, 'Đơn hàng đã được tạo');

    const paidBeforeApproval = ['bank', 'bank_refunded', 'vnpay'].includes(demo.payment);
    const approvedAt = approved ? plusHours(placedAt, autoApproved ? 0.1 : STEP_HOURS.confirmed) : null;
    if (approvedAt) {
      const reached =
        demo.status === 'cancelled'
          ? ['confirmed']
          : FULFILMENT.slice(0, FULFILMENT.indexOf(demo.status) + 1);
      for (const status of reached as DemoStatus[]) {
        const first = status === 'confirmed';
        addStep(
          status,
          first ? approvedAt : plusHours(placedAt, STEP_HOURS[status]),
          first && paidBeforeApproval ? AUTO_APPROVE_NOTE : STEP_NOTES[status],
        );
      }
    }
    const cancelledAt =
      demo.status === 'cancelled' ? plusHours(lastAt, approved ? 22 : 2) : null;
    if (cancelledAt) addStep('cancelled', cancelledAt, demo.cancelReason!);

    // ---- payment ----
    const payment = PAYMENTS[demo.payment];
    const paymentId = uid(`${key}:payment`);
    let state: PaymentState = payment.initial;
    let orderPaymentStatus: schema.NewOrder['paymentStatus'] =
      payment.initial === 'PROCESSING'
        ? 'processing'
        : payment.method === 'BANK_TRANSFER'
          ? 'pending'
          : 'unpaid';
    let paymentAt = placedAt;
    let paidAt: Date | null = null;
    let step = 0;
    const addPaymentStep = (status: PaymentState, at: Date, message: string) => {
      state = status;
      paymentAt = at;
      paymentHistory.push({
        id: uid(`${key}:payment-history:${step++}`),
        paymentId,
        status,
        message,
        createdAt: at,
      });
    };
    addPaymentStep(payment.initial, placedAt, `Payment initialized: ${payment.label}`);
    if (payment.method === 'BANK_TRANSFER') {
      addPaymentStep('PENDING', placedAt, 'Awaiting customer bank transfer');
    }
    if (paidBeforeApproval) {
      paidAt = approvedAt!;
      orderPaymentStatus = 'paid';
      addPaymentStep(
        'PAID',
        paidAt,
        autoApproved ? 'VNPay payment successful' : 'Admin confirmed bank transfer received',
      );
    }
    if (demo.payment === 'momo_failed') {
      orderPaymentStatus = 'failed';
      addPaymentStep('FAILED', plusHours(placedAt, 0.2), 'MoMo failed: giao dịch bị từ chối (dữ liệu demo)');
    }
    if (demo.payment === 'bank_refunded') {
      orderPaymentStatus = 'refunded';
      addPaymentStep('REFUNDED', plusHours(cancelledAt!, 4), 'Hoàn tiền cho đơn đã huỷ');
    }
    // Delivery marks the order paid (cash collected), as the app does
    if (demo.status === 'delivered') orderPaymentStatus = 'paid';

    const paymentMethod = payment.method.toLowerCase();
    orders.push({
      id: orderId,
      orderNumber,
      userId: userId(demo.customer),
      status: demo.status,
      subtotal: String(subtotal),
      discount: String(discount),
      shippingFee: String(SHIPPING_FEE),
      total: String(total),
      shippingAddress: { fullName: customer.fullName, phone: customer.phone, ...address },
      note: demo.note ?? null,
      voucherCode: demo.voucher ?? null,
      paymentMethod,
      paymentStatus: orderPaymentStatus,
      cancelReason: demo.cancelReason ?? null,
      stockDeducted,
      createdAt: placedAt,
      updatedAt: paymentAt > lastAt ? paymentAt : lastAt,
    });
    payments.push({
      id: paymentId,
      orderId,
      paymentMethod: payment.method,
      paymentStatus: state,
      amount: String(total),
      transactionId: orderNumber,
      gatewayTransactionId: paidAt ? `DEMO-${orderNumber}` : null,
      gatewayResponse: autoApproved ? { demo: true } : null,
      idempotencyKey: `pay-${orderId}-${payment.method}`,
      paidAt,
      createdAt: placedAt,
      updatedAt: paymentAt,
    });

    // ---- invoice, issued on approval and voided on cancellation ----
    if (approvedAt) {
      invoices.push({
        id: uid(`${key}:invoice`),
        invoiceNumber: `HD${orderNumber.replace(/^DH/, '')}`,
        orderId,
        orderNumber,
        customerId: userId(demo.customer),
        customerName: customer.fullName,
        customerPhone: customer.phone,
        customerEmail: email(demo.customer),
        customerAddress: [address.street, address.ward, address.district, address.province].join(', '),
        items: orderLines.map((l) => ({
          productId: l.productId,
          variantId: l.variantId,
          productName: l.productName,
          variantName: l.variantName,
          sku: l.sku,
          quantity: l.quantity,
          unitPrice: l.unitPrice,
          totalPrice: l.totalPrice,
        })),
        subtotal: String(subtotal),
        discount: String(discount),
        shippingFee: String(SHIPPING_FEE),
        total: String(total),
        voucherCode: demo.voucher ?? null,
        paymentMethod,
        paymentStatus: paidBeforeApproval ? 'paid' : 'unpaid',
        status: cancelledAt ? 'void' : 'issued',
        issuedBy: autoApproved ? null : userId(demo.approver!),
        issuedByName: autoApproved ? null : ACCOUNTS[demo.approver!].fullName,
        issuedAt: approvedAt,
        voidedAt: cancelledAt,
        voidReason: cancelledAt ? demo.cancelReason : null,
      });
    }
  });

  return { orders, items, history, payments, paymentHistory, invoices, voucherUses };
}

// ---------------------------------------------------------------- the rest

function buildExtras() {
  const product = (slug: string) => uid(`product:${slug}`);
  const variant = (slug: string, size: 'decant' | 'full') => uid(`variant:${slug}:${size}`);

  const addresses = (Object.keys(ADDRESSES) as CustomerKey[]).map((key) => ({
    id: uid(`address:${key}`),
    userId: userId(key),
    label: 'Nhà riêng',
    fullName: ACCOUNTS[key].fullName,
    phone: ACCOUNTS[key].phone,
    ...ADDRESSES[key],
    isDefault: true,
    createdAt: vn('2026-06-01 10:00'),
    updatedAt: vn('2026-06-01 10:00'),
  }));

  const cartLines: [CustomerKey, string, 'decant' | 'full', number][] = [
    ['khach1', 'mancera-cedrat-boise', 'decant', 2],
    ['khach1', 'chloe-nomade', 'full', 1],
    ['khach2', 'initio-side-effect', 'decant', 1],
  ];
  const cartAt = vn('2026-11-29 21:00');
  const carts = [...new Set(cartLines.map(([key]) => key))].map((key) => ({
    id: uid(`cart:${key}`),
    userId: userId(key),
    createdAt: cartAt,
    updatedAt: cartAt,
  }));
  const cartItems = cartLines.map(([key, slug, size, quantity]) => ({
    id: uid(`cart-item:${key}:${slug}`),
    cartId: uid(`cart:${key}`),
    productId: product(slug),
    variantId: variant(slug, size),
    quantity,
    createdAt: cartAt,
  }));

  // Only products the reviewer has received
  const reviewRows: [CustomerKey, string, number, string, 'approved' | 'pending' | 'rejected', string][] = [
    ['khach1', 'dior-sauvage-edp', 5, 'Mùi nam tính, lưu hương hơn 8 tiếng.', 'approved', '2026-06-12 19:00'],
    ['khach2', 'chanel-coco-mademoiselle', 5, 'Hàng chính hãng, đóng gói cẩn thận.', 'approved', '2026-06-25 08:20'],
    ['khach3', 'versace-pour-homme', 4, 'Thơm mát, hợp đi làm. Toả hương vừa phải.', 'approved', '2026-07-10 21:10'],
    ['khach4', 'le-labo-santal-33', 4, 'Mùi gỗ đàn hương rất riêng.', 'approved', '2026-08-01 12:00'],
    ['khach3', 'dior-sauvage-edp', 4, 'Dùng buổi tối rất ổn.', 'approved', '2026-10-02 18:45'],
    ['khach2', 'marwa', 3, 'Hương hơi ngọt so với mong đợi.', 'pending', '2026-11-03 09:15'],
    ['khach1', 'armaf-suits', 1, 'Nội dung quảng cáo trang khác (ví dụ bị từ chối).', 'rejected', '2026-10-20 23:05'],
  ];
  const reviews = reviewRows.map(([key, slug, rating, comment, status, at]) => ({
    id: uid(`review:${key}:${slug}`),
    productId: product(slug),
    userId: userId(key),
    rating,
    comment,
    status,
    createdAt: vn(at),
  }));

  const noteRows: [UserKey, string, string, boolean, string][] = [
    ['khach1', 'Chào mừng bạn đến với cửa hàng', 'Nhập mã SAVE10 để được giảm 10%.', true, '2026-06-01 10:05'],
    ['khach3', 'Đơn hàng đã được duyệt', 'Đơn hàng của bạn đang được chuẩn bị.', false, '2026-11-26 12:30'],
    ['nhanvien1', 'Có đơn hàng mới cần duyệt', 'Vui lòng kiểm tra danh sách đơn chờ duyệt.', false, '2026-11-29 11:46'],
    ['admin', 'Sản phẩm hết hàng', 'Một biến thể đã hết hàng, cần nhập thêm.', false, '2026-11-27 08:00'],
  ];
  const notifications = noteRows.map(([key, title, body, isRead, at], i) => ({
    id: uid(`notification:${i}`),
    userId: userId(key),
    title,
    body,
    isRead,
    createdAt: vn(at),
  }));

  const guestId = uid('guest:1');
  const conversations = [
    {
      id: uid('conversation:khach2'),
      customerId: userId('khach2'),
      guestId: null,
      assignedStaffId: userId('nhanvien1'),
      status: 'open' as const,
      createdAt: vn('2026-11-27 14:00'),
      lastMessageAt: vn('2026-11-27 14:12'),
    },
    {
      id: uid('conversation:khach4'),
      customerId: userId('khach4'),
      guestId: null,
      assignedStaffId: userId('nhanvien2'),
      status: 'closed' as const,
      createdAt: vn('2026-10-07 09:00'),
      lastMessageAt: vn('2026-10-07 09:20'),
    },
    {
      id: uid('conversation:guest'),
      customerId: null,
      guestId,
      assignedStaffId: null,
      status: 'open' as const,
      createdAt: vn('2026-11-29 16:30'),
      lastMessageAt: vn('2026-11-29 16:30'),
    },
  ];
  const messageRows: [string, string, 'customer' | 'admin', string, string | null, boolean, string][] = [
    ['khach2', userId('khach2'), 'customer', 'Shop ơi, chai này bản full còn hàng không?', 'chloe-nomade', true, '2026-11-27 14:00'],
    ['khach2', userId('nhanvien1'), 'admin', 'Dạ còn ạ, bản full 75ml đang sẵn hàng.', null, true, '2026-11-27 14:05'],
    ['khach2', userId('khach2'), 'customer', 'Cảm ơn shop, mình đặt nhé.', null, false, '2026-11-27 14:12'],
    ['khach4', userId('khach4'), 'customer', 'Đơn của mình bị huỷ thì bao giờ được hoàn tiền?', null, true, '2026-10-07 09:00'],
    ['khach4', userId('nhanvien2'), 'admin', 'Dạ shop đã chuyển khoản hoàn tiền trong hôm nay ạ.', null, true, '2026-10-07 09:20'],
    ['guest', guestId, 'customer', 'Shop có bản chiết 5ml để thử trước không?', null, false, '2026-11-29 16:30'],
  ];
  const messages = messageRows.map(([conversation, senderId, senderRole, content, slug, isRead, at], i) => ({
    id: uid(`message:${i}`),
    conversationId: uid(`conversation:${conversation}`),
    senderId,
    senderRole,
    content,
    productId: slug ? product(slug) : null,
    isRead,
    createdAt: vn(at),
  }));

  const settingValues: Record<string, string> = {
    store_name: 'Perfume Store',
    store_email: 'hotro@perfume.test',
    store_phone: '0900000000',
    store_address: '1 Đường Mẫu, Quận Cầu Giấy, Hà Nội',
    payment_cod_enabled: 'true',
    payment_bank_enabled: 'true',
    payment_vnpay_enabled: 'true',
    payment_momo_enabled: 'true',
    shipping_fee: String(SHIPPING_FEE),
    free_shipping_threshold: '2000000',
    seo_title: 'Perfume Store - Nước hoa chính hãng',
    seo_description: 'Nước hoa chính hãng và bản chiết 5ml.',
    seo_keywords: 'nước hoa, nước hoa chiết',
  };
  const settings = Object.entries(settingValues).map(([key, value]) => ({
    id: uid(`setting:${key}`),
    key,
    value,
    updatedAt: CATALOG_DATE,
  }));

  // Past sessions only: one expired and one revoked, neither can be used
  const refreshTokens = (['khach1', 'nhanvien1'] as UserKey[]).map((key, i) => ({
    id: uid(`token:${key}`),
    userId: userId(key),
    tokenHash: createHash('sha256').update(uid(`token:${key}`)).digest('hex'),
    createdAt: vn('2026-09-01 08:00'),
    expiresAt: vn('2026-10-01 08:00'),
    revokedAt: i === 1 ? vn('2026-09-01 17:30') : null,
  }));

  return { addresses, carts, cartItems, reviews, notifications, conversations, messages, settings, refreshTokens };
}

// ---------------------------------------------------------------- inventory

const SUPPLIERS = [
  { key: 'a', name: 'Công ty Phân phối Hương Việt (demo)', contactName: 'Nguyễn Văn A', phone: '0900000101' },
  { key: 'b', name: 'Nhà nhập khẩu Mùi Hương (demo)', contactName: 'Trần Thị B', phone: '0900000102' },
  { key: 'c', name: 'Tổng kho Nước hoa Miền Nam (demo)', contactName: 'Lê Văn C', phone: '0900000103' },
];

/**
 * Runs after buildOrders, which leaves `variant.stock` at what is left. The
 * receipt holds that plus everything the approved orders took out. Every fourth
 * variant is priced at purchase price + 25%; the rest are priced by hand.
 */
function buildInventory(
  catalog: ReturnType<typeof buildCatalog>,
  sales: ReturnType<typeof buildOrders>,
) {
  const deducted = new Set(
    sales.orders.filter((o) => o.stockDeducted).map((o) => o.id),
  );
  const sold = new Map<string, number>();
  for (const item of sales.items) {
    if (!item.variantId || !deducted.has(item.orderId)) continue;
    sold.set(item.variantId, (sold.get(item.variantId) ?? 0) + Number(item.quantity));
  }

  const suppliers = SUPPLIERS.map(({ key, ...s }) => ({
    ...s,
    id: uid(`supplier:${key}`),
    email: `ncc-${key}@example.test`,
    createdAt: CATALOG_DATE,
    updatedAt: CATALOG_DATE,
  }));
  const inventories: (typeof schema.inventories.$inferInsert)[] = [];
  const receipts: (typeof schema.inventoryReceipts.$inferInsert)[] = [];

  catalog.variants.forEach((variant, index) => {
    const price = Number(variant.price);
    const byPercent = index % 4 === 1;
    if (byPercent) {
      variant.priceMode = 'percent';
      variant.markupPercent = '25';
    }
    const purchasePrice = String(
      byPercent ? price / 1.25 : Math.round((price * 0.7) / 1000) * 1000,
    );
    const supplierId = suppliers[index % suppliers.length].id;
    const received = variant.stock + (sold.get(variant.id!) ?? 0);
    inventories.push({
      variantId: variant.id!,
      supplierId,
      quantity: variant.stock,
      purchasePrice,
      updatedAt: CATALOG_DATE,
    });
    if (received > 0) {
      receipts.push({
        id: uid(`receipt:${variant.id}`),
        variantId: variant.id!,
        supplierId,
        quantity: received,
        purchasePrice,
        note: 'Nhập hàng đầu kỳ',
        createdBy: userId('admin'),
        createdAt: CATALOG_DATE,
      });
    }
  });

  return { suppliers, inventories, receipts };
}

// ---------------------------------------------------------------- run

async function seed() {
  const url = process.env.DATABASE_URL;
  if (!url) throw new Error('DATABASE_URL required');
  if (process.env.NODE_ENV === 'production') {
    throw new Error('Demo data has public passwords: do not seed production');
  }

  const db = createDrizzleClient(url);
  const [{ count }] = await db
    .select({ count: sql<number>`cast(count(*) as int)` })
    .from(schema.users);
  if (count > 0) {
    throw new Error(
      'The database already has data. Seed only an empty database (see readme.txt).',
    );
  }

  const hashes = {
    admin: await bcrypt.hash(PASSWORDS.admin, DEMO_SALT),
    staff: await bcrypt.hash(PASSWORDS.staff, DEMO_SALT),
    customer: await bcrypt.hash(PASSWORDS.customer, DEMO_SALT),
  };
  const users = (Object.keys(ACCOUNTS) as UserKey[]).map((key) => ({
    id: userId(key),
    email: email(key),
    password: hashes[ACCOUNTS[key].role],
    ...ACCOUNTS[key],
    staffRoleId: ASSIGNED_ROLES[key] ?? null,
    createdAt: CATALOG_DATE,
    updatedAt: CATALOG_DATE,
  }));

  const catalog = buildCatalog();
  const sales = buildOrders(catalog);
  const extras = buildExtras();

  const stockData = buildInventory(catalog, sales);

  await db.transaction(async (tx) => {
    await tx.insert(schema.staffRoles).values(
      STAFF_ROLES.map((role) => ({
        ...role,
        createdAt: CATALOG_DATE,
        updatedAt: CATALOG_DATE,
      })),
    );
    await tx.insert(schema.users).values(users);
    await tx.insert(schema.userAddresses).values(extras.addresses);
    await tx.insert(schema.refreshTokens).values(extras.refreshTokens);
    await tx.insert(schema.categories).values(catalog.categories);
    await tx.insert(schema.brands).values(catalog.brands);
    await tx.insert(schema.products).values(catalog.products);
    await tx.insert(schema.productOptions).values(catalog.options);
    await tx.insert(schema.productOptionValues).values(catalog.optionValues);
    await tx.insert(schema.productVariants).values(
      catalog.variants.map(({ stock: _stock, ...variant }) => variant),
    );
    await tx.insert(schema.suppliers).values(stockData.suppliers);
    await tx.insert(schema.inventories).values(stockData.inventories);
    await tx.insert(schema.inventoryReceipts).values(stockData.receipts);
    await tx.insert(schema.variantOptionValues).values(catalog.variantLinks);
    await tx.insert(schema.productImages).values(catalog.images);
    await tx.insert(schema.vouchers).values(
      VOUCHERS.map((v) => ({
        ...v,
        id: uid(`voucher:${v.code}`),
        value: String(v.value),
        minOrderAmount: String(v.minOrderAmount),
        maxDiscount: v.maxDiscount === null ? null : String(v.maxDiscount),
        usedCount: sales.voucherUses.get(v.code) ?? 0,
        createdAt: CATALOG_DATE,
      })),
    );
    await tx.insert(schema.orders).values(sales.orders);
    await tx.insert(schema.orderItems).values(sales.items);
    await tx.insert(schema.orderStatusHistory).values(sales.history);
    await tx.insert(schema.payments).values(sales.payments);
    await tx.insert(schema.paymentHistory).values(sales.paymentHistory);
    await tx.insert(schema.invoices).values(sales.invoices);
    await tx.insert(schema.carts).values(extras.carts);
    await tx.insert(schema.cartItems).values(extras.cartItems);
    await tx.insert(schema.reviews).values(extras.reviews);
    await tx.insert(schema.notifications).values(extras.notifications);
    await tx.insert(schema.conversations).values(extras.conversations);
    await tx.insert(schema.chatMessages).values(extras.messages);
    await tx.insert(schema.settings).values(extras.settings);
  });

  console.log(
    `Seed hoàn tất: ${catalog.products.length} sản phẩm, ${sales.orders.length} đơn hàng, ${sales.invoices.length} hoá đơn.`,
  );
  console.log('Tài khoản demo (chỉ dùng để chấm bài):');
  for (const user of users) {
    console.log(`  ${user.role.padEnd(8)} ${user.email}  ${PASSWORDS[user.role]}`);
  }
  process.exit(0);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
