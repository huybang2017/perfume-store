/**
 * Sample sales from June to November 2026. Times are Vietnam time.
 * Each entry is the story of one order; seed.ts derives every dependent row
 * (items, history, payment, invoice, stock) from it so they cannot disagree.
 */

export type CustomerKey = 'khach1' | 'khach2' | 'khach3' | 'khach4';
export type StaffKey = 'nhanvien1' | 'nhanvien2';

export type DemoStatus =
  | 'pending'
  | 'confirmed'
  | 'processing'
  | 'shipped'
  | 'delivered'
  | 'cancelled';

/**
 * cod            cash on delivery
 * bank           bank transfer, confirmed by staff (which approves the order)
 * bank_waiting   bank transfer not received yet
 * bank_refunded  confirmed, then refunded after the order was cancelled
 * vnpay          paid online, order approved automatically (no staff)
 * momo_failed    online payment declined
 */
export type DemoPayment =
  | 'cod'
  | 'bank'
  | 'bank_waiting'
  | 'bank_refunded'
  | 'vnpay'
  | 'momo_failed';

export interface DemoLine {
  /** product slug */
  product: string;
  size: 'decant' | 'full';
  quantity: number;
}

export interface DemoOrder {
  /** when the order was placed, e.g. '2026-06-05 09:15' */
  placedAt: string;
  customer: CustomerKey;
  lines: DemoLine[];
  payment: DemoPayment;
  status: DemoStatus;
  /** who approved it; omitted for pending and auto-approved orders */
  approver?: StaffKey;
  /** cancelled orders: approved first (invoice is then void)? */
  cancelledAfterApproval?: boolean;
  cancelReason?: string;
  voucher?: string;
  note?: string;
}

const line = (
  product: string,
  size: DemoLine['size'],
  quantity = 1,
): DemoLine => ({ product, size, quantity });

export const DEMO_ORDERS: DemoOrder[] = [
  // June
  {
    placedAt: '2026-06-05 09:15',
    customer: 'khach1',
    lines: [line('dior-sauvage-edp', 'full'), line('ysl-y', 'decant', 2)],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien1',
  },
  {
    placedAt: '2026-06-18 20:40',
    customer: 'khach2',
    lines: [line('chanel-coco-mademoiselle', 'full')],
    payment: 'bank',
    status: 'delivered',
    approver: 'nhanvien2',
  },
  // July
  {
    placedAt: '2026-07-03 11:05',
    customer: 'khach3',
    lines: [line('versace-pour-homme', 'full'), line('khadlaj-snow', 'decant', 3)],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien1',
    voucher: 'SAVE10',
  },
  {
    placedAt: '2026-07-12 14:20',
    customer: 'khach1',
    lines: [line('creed-aventus', 'decant', 2)],
    payment: 'cod',
    status: 'cancelled',
    cancelReason: 'Khách đổi ý, đặt nhầm dung tích',
  },
  {
    placedAt: '2026-07-24 22:10',
    customer: 'khach4',
    lines: [line('le-labo-santal-33', 'full')],
    payment: 'vnpay',
    status: 'delivered',
  },
  // August
  {
    placedAt: '2026-08-02 08:30',
    customer: 'khach2',
    lines: [line('ysl-black-opium', 'full'), line('gucci-bloom', 'decant', 2)],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien2',
  },
  {
    placedAt: '2026-08-11 16:45',
    customer: 'khach3',
    lines: [line('tom-ford-oud-wood', 'full')],
    payment: 'cod',
    status: 'cancelled',
    approver: 'nhanvien1',
    cancelledAfterApproval: true,
    cancelReason: 'Khách không nghe máy khi xác nhận giao hàng',
  },
  {
    placedAt: '2026-08-27 10:00',
    customer: 'khach4',
    lines: [
      line('maison-francis-kurkdjian-baccarat-rouge-540', 'decant', 2),
      line('dior-sauvage-edp', 'decant', 3),
    ],
    payment: 'bank',
    status: 'delivered',
    approver: 'nhanvien1',
  },
  // September
  {
    placedAt: '2026-09-04 19:25',
    customer: 'khach1',
    lines: [line('lancome-la-vie-est-belle', 'full')],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien2',
    voucher: 'GIAM50K',
  },
  {
    placedAt: '2026-09-15 13:10',
    customer: 'khach2',
    lines: [line('burberry-her', 'full')],
    payment: 'momo_failed',
    status: 'cancelled',
    cancelReason: 'Thanh toán MoMo không thành công',
  },
  {
    placedAt: '2026-09-26 09:50',
    customer: 'khach3',
    lines: [line('dior-sauvage-edp', 'full'), line('marwa', 'full')],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien1',
  },
  // October
  {
    placedAt: '2026-10-06 21:35',
    customer: 'khach4',
    lines: [line('xerjoff-naxos', 'full')],
    payment: 'bank_refunded',
    status: 'cancelled',
    approver: 'nhanvien2',
    cancelledAfterApproval: true,
    cancelReason: 'Hàng bị vỡ khi đóng gói, hoàn tiền cho khách',
  },
  {
    placedAt: '2026-10-14 15:00',
    customer: 'khach1',
    lines: [line('dior-sauvage-edp', 'decant', 4), line('armaf-suits', 'full')],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien1',
  },
  {
    placedAt: '2026-10-28 12:15',
    customer: 'khach2',
    lines: [line('ysl-black-opium', 'decant', 2), line('marwa', 'full')],
    payment: 'vnpay',
    status: 'delivered',
    voucher: 'SAVE10',
  },
  // November
  {
    placedAt: '2026-11-07 10:20',
    customer: 'khach3',
    lines: [line('chanel-bleu-de-chanel-edp', 'full')],
    payment: 'cod',
    status: 'delivered',
    approver: 'nhanvien2',
  },
  {
    placedAt: '2026-11-18 17:05',
    customer: 'khach4',
    lines: [line('jo-malone-wood-sage-sea-salt', 'full')],
    payment: 'bank',
    status: 'shipped',
    approver: 'nhanvien1',
  },
  {
    placedAt: '2026-11-21 08:55',
    customer: 'khach1',
    lines: [line('versace-bright-crystal', 'full'), line('ysl-y', 'full')],
    payment: 'cod',
    status: 'shipped',
    approver: 'nhanvien2',
  },
  {
    placedAt: '2026-11-24 14:40',
    customer: 'khach2',
    lines: [line('narciso-rodriguez-musc-noir-rose', 'full')],
    payment: 'cod',
    status: 'processing',
    approver: 'nhanvien1',
  },
  {
    placedAt: '2026-11-26 09:30',
    customer: 'khach3',
    lines: [line('mont-blanc-explorer', 'full')],
    payment: 'cod',
    status: 'confirmed',
    approver: 'nhanvien1',
    note: 'Giao giờ hành chính',
  },
  {
    placedAt: '2026-11-28 20:05',
    customer: 'khach4',
    lines: [line('byredo-gypsy-water', 'decant', 2), line('dior-sauvage-edp', 'full')],
    payment: 'cod',
    status: 'pending',
    note: 'Gọi trước khi giao',
  },
  {
    placedAt: '2026-11-29 11:45',
    customer: 'khach1',
    lines: [line('parfums-de-marly-layton', 'full')],
    payment: 'bank_waiting',
    status: 'pending',
  },
];
