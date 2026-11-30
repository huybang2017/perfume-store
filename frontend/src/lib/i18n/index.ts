import { en } from './en';
import { vi } from './vi';

export {
  formatVND,
  formatPriceRange,
  formatDate,
  formatDateTime,
  formatNumber,
  formatVoucherValue,
  formatPaymentMethod,
  formatPaymentStatus,
} from './format';
export { en, vi };

/** Typed accessor for UI strings */
export function t<K extends keyof typeof vi>(section: K): (typeof vi)[K] {
  return vi[section];
}
