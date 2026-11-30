'use client';

import { useState } from 'react';
import Link from 'next/link';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { ProfitNote } from '@/components/common/ProfitNote';
import {
  useAdjustQuantityMutation,
  useGetReceiptsQuery,
  useReceiveStockMutation,
  type InventoryItem,
} from '@/store/api/inventoryApi';
import { useGetSuppliersQuery } from '@/store/api/supplierApi';
import { apiErrorMessage } from '@/lib/api-error';
import { priceFromMarkup } from '@/lib/pricing';
import { formatDateTime, formatVND, vi } from '@/lib/i18n';
import { ROUTES } from '@/constants/routes';

interface StockDialogProps {
  item: InventoryItem;
  onClose: () => void;
}

const isWholeNumber = (value: string, min: number) =>
  value.trim() !== '' && Number.isInteger(Number(value)) && Number(value) >= min;

/** Nhập hàng từ nhà cung cấp, kèm lịch sử nhập của biến thể. */
export function ReceiveStockDialog({ item, onClose }: StockDialogProps) {
  const variantId = item.variantId!;
  const { data: supplierData } = useGetSuppliersQuery();
  const { data: receiptData } = useGetReceiptsQuery(variantId);
  const [receive, { isLoading }] = useReceiveStockMutation();
  const [supplierId, setSupplierId] = useState(item.supplierId ?? '');
  const [quantity, setQuantity] = useState('');
  const [purchasePrice, setPurchasePrice] = useState(
    item.purchasePrice != null ? String(item.purchasePrice) : '',
  );
  const [note, setNote] = useState('');
  const [error, setError] = useState('');

  const suppliers = (supplierData?.data ?? []).filter((s) => s.isActive);
  const selected = suppliers.some((s) => s.id === supplierId) ? supplierId : '';
  const cost = Number(purchasePrice);
  const hasCost = purchasePrice.trim() !== '' && cost >= 0;
  const nextPrice =
    hasCost && item.priceMode === 'percent' && item.markupPercent != null
      ? priceFromMarkup(cost, item.markupPercent)
      : item.variantPrice ?? 0;

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await receive({
        variantId,
        supplierId: selected,
        quantity: Number(quantity),
        purchasePrice: cost,
        note: note || undefined,
      }).unwrap();
      onClose();
    } catch (err) {
      setError(apiErrorMessage(err, vi.common.apiError));
    }
  };

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>Nhập hàng</DialogTitle>
          <DialogDescription>
            {item.name} · {item.variantSku} · đang tồn {item.variantStock}
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={submit} className="space-y-3">
          <label className="block text-sm">
            Nhà cung cấp
            <Select className="mt-1" value={selected} onChange={(e) => setSupplierId(e.target.value)}>
              <option value="">— Chọn nhà cung cấp —</option>
              {suppliers.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name}
                </option>
              ))}
            </Select>
          </label>
          {supplierData && !suppliers.length && (
            <Link href={ROUTES.staff.suppliers} className="text-sm text-blue-600 hover:underline">
              Chưa có nhà cung cấp — thêm tại đây
            </Link>
          )}
          <div className="grid gap-3 sm:grid-cols-2">
            <label className="block text-sm">
              Số lượng nhập
              <Input type="number" min={1} className="mt-1" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
            </label>
            <label className="block text-sm">
              Giá mua / đơn vị (VNĐ)
              <Input type="number" min={0} className="mt-1" value={purchasePrice} onChange={(e) => setPurchasePrice(e.target.value)} />
            </label>
          </div>
          <label className="block text-sm">
            Ghi chú
            <Input className="mt-1" value={note} onChange={(e) => setNote(e.target.value)} />
          </label>
          <div className="rounded-lg bg-slate-50 px-3 py-2 text-sm">
            Giá bán sau khi nhập: <b>{formatVND(nextPrice)}</b>
            {item.priceMode === 'percent' ? ` (giá mua + ${item.markupPercent}%)` : ' (nhập tay)'}
            <ProfitNote price={nextPrice} purchasePrice={hasCost ? cost : null} />
          </div>
          {error && <ApiErrorAlert message={error} />}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              {vi.common.cancel}
            </Button>
            <Button type="submit" disabled={isLoading || !selected || !isWholeNumber(quantity, 1) || !hasCost}>
              {isLoading ? vi.common.saving : 'Nhập kho'}
            </Button>
          </DialogFooter>
        </form>
        {!!receiptData?.data?.length && (
          <div className="mt-4 border-t border-slate-100 pt-3">
            <p className="mb-2 text-sm font-medium">Lịch sử nhập</p>
            <ul className="space-y-1 text-xs text-slate-600">
              {receiptData.data.map((r) => (
                <li key={r.id}>
                  {formatDateTime(r.createdAt)} · {r.supplierName} · +{r.quantity} ×{' '}
                  {formatVND(r.purchasePrice)}
                  {r.note ? ` · ${r.note}` : ''}
                </li>
              ))}
            </ul>
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}

/** Kiểm kê: sửa số lượng theo thực tế, không đổi giá mua. */
export function AdjustStockDialog({ item, onClose }: StockDialogProps) {
  const [adjust, { isLoading }] = useAdjustQuantityMutation();
  const [quantity, setQuantity] = useState(String(item.variantStock ?? 0));
  const [error, setError] = useState('');

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    try {
      await adjust({ variantId: item.variantId!, quantity: Number(quantity) }).unwrap();
      onClose();
    } catch (err) {
      setError(apiErrorMessage(err, vi.common.apiError));
    }
  };

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Kiểm kê tồn kho</DialogTitle>
          <DialogDescription>
            {item.name} · {item.variantSku}. Hàng mua mới hãy dùng “Nhập hàng”.
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={submit} className="space-y-3">
          <label className="block text-sm">
            Số lượng thực tế
            <Input type="number" min={0} className="mt-1" value={quantity} onChange={(e) => setQuantity(e.target.value)} />
          </label>
          {error && <ApiErrorAlert message={error} />}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              {vi.common.cancel}
            </Button>
            <Button type="submit" disabled={isLoading || !isWholeNumber(quantity, 0)}>
              {isLoading ? vi.common.saving : vi.common.save}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
