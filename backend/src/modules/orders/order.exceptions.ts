import { OrderStatus } from '../../common/constants';
import { BusinessException } from '../../common/exceptions/business.exception';

export const ORDER_STATUS_LABELS_VI: Record<OrderStatus, string> = {
  [OrderStatus.PENDING]: 'Chờ duyệt',
  [OrderStatus.CONFIRMED]: 'Đã duyệt',
  [OrderStatus.PROCESSING]: 'Đang đóng gói',
  [OrderStatus.SHIPPED]: 'Đang giao',
  [OrderStatus.DELIVERED]: 'Đã giao',
  [OrderStatus.CANCELLED]: 'Đã hủy',
};

export class OrderTransitionException extends BusinessException {
  constructor(
    readonly from: OrderStatus,
    readonly to: OrderStatus,
  ) {
    super(
      `Không thể chuyển đơn hàng từ "${ORDER_STATUS_LABELS_VI[from]}" sang "${ORDER_STATUS_LABELS_VI[to]}"`,
    );
  }
}

export interface StockShortage {
  productName: string;
  requested: number;
  available: number;
}

export class InsufficientStockException extends BusinessException {
  constructor(readonly shortages: StockShortage[]) {
    super(
      `Không đủ tồn kho để duyệt đơn: ${shortages
        .map((s) => `${s.productName} (cần ${s.requested}, còn ${s.available})`)
        .join('; ')}`,
    );
  }
}
