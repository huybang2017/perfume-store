import { AlertCircle, CheckCircle2, X } from 'lucide-react';
import { viInvoices } from '@/lib/i18n/vi.invoices';
import { cn } from '@/lib/utils';

export interface Notice {
  type: 'success' | 'error';
  message: string;
  details?: string[];
}

export function ActionNotice({
  notice,
  onDismiss,
}: {
  notice: Notice;
  onDismiss: () => void;
}) {
  const isError = notice.type === 'error';
  const Icon = isError ? AlertCircle : CheckCircle2;
  return (
    <div
      role={isError ? 'alert' : 'status'}
      className={cn(
        'flex gap-3 rounded-xl border px-4 py-3 text-sm',
        isError
          ? 'border-red-200 bg-red-50 text-red-800'
          : 'border-green-200 bg-green-50 text-green-800',
      )}
    >
      <Icon className="h-5 w-5 shrink-0" />
      <div className="min-w-0 flex-1">
        <p>{notice.message}</p>
        {notice.details && notice.details.length > 0 && (
          <ul className="mt-1 list-disc pl-4">
            {notice.details.map((detail) => (
              <li key={detail}>{detail}</li>
            ))}
          </ul>
        )}
      </div>
      <button
        type="button"
        onClick={onDismiss}
        aria-label={viInvoices.orders.dismiss}
        className="shrink-0 self-start rounded p-0.5 hover:bg-black/5"
      >
        <X className="h-4 w-4" />
      </button>
    </div>
  );
}
