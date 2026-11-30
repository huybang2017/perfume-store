export type PriceMode = 'manual' | 'percent';

/** Giá bán theo phần trăm lãi trên giá mua, làm tròn tới đồng. */
export function priceFromMarkup(purchasePrice: number, markupPercent: number) {
  return Math.round(purchasePrice * (1 + markupPercent / 100));
}
