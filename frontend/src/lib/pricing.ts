import { formatVND } from '@/lib/i18n';

export type PriceMode = 'manual' | 'percent';

/** Giống công thức ở backend: giá mua cộng phần trăm lãi, làm tròn tới đồng. */
export function priceFromMarkup(purchasePrice: number, markupPercent: number) {
  return Math.round(purchasePrice * (1 + markupPercent / 100));
}

/** Dòng ghi chú lãi/lỗ của một đơn vị hàng; phần trăm tính trên giá mua. */
export function profitNote(price: number, purchasePrice?: number | null) {
  if (purchasePrice == null) {
    return { text: 'Chưa có giá mua — nhập kho để tính lãi', tone: 'muted' } as const;
  }
  const profit = price - purchasePrice;
  const percent = purchasePrice
    ? ` (${((profit / purchasePrice) * 100).toLocaleString('vi-VN', { maximumFractionDigits: 1 })}%)`
    : '';
  return {
    text: `${profit < 0 ? 'Lỗ' : 'Lãi'}: ${formatVND(Math.abs(profit))}${percent}`,
    tone: profit < 0 ? 'loss' : 'profit',
  } as const;
}
