import type { OrderStatus } from '@/types/api';

/** Mirrors ORDER_TRANSITIONS in the API, which is what enforces it */
export const ORDER_TRANSITIONS: Record<OrderStatus, OrderStatus[]> = {
  pending: ['confirmed', 'cancelled'],
  confirmed: ['processing', 'cancelled'],
  processing: ['shipped', 'cancelled'],
  shipped: ['delivered', 'cancelled'],
  delivered: [],
  cancelled: [],
};

export const canCancelOrder = (status: OrderStatus) =>
  ORDER_TRANSITIONS[status].includes('cancelled');
