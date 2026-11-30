import { profitNote } from '@/lib/pricing';
import { cn } from '@/lib/utils';

const TONES = {
  muted: 'text-slate-400',
  profit: 'text-emerald-600',
  loss: 'text-red-600',
};

export function ProfitNote({
  price,
  purchasePrice,
}: {
  price: number;
  purchasePrice?: number | null;
}) {
  const note = profitNote(price, purchasePrice);
  return <p className={cn('mt-1 text-xs', TONES[note.tone])}>{note.text}</p>;
}
