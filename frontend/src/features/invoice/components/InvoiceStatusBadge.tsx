import { viInvoices } from '@/lib/i18n/vi.invoices';
import { cn } from '@/lib/utils';
import type { InvoiceStatus } from '@/store/api/invoiceApi';

export function InvoiceStatusBadge({ status }: { status: InvoiceStatus }) {
  return (
    <span
      className={cn(
        'inline-flex whitespace-nowrap rounded-full px-2.5 py-0.5 text-xs font-medium ring-1',
        status === 'issued'
          ? 'bg-green-100 text-green-800 ring-green-200'
          : 'bg-red-100 text-red-800 ring-red-200',
      )}
    >
      {viInvoices.statuses[status]}
    </span>
  );
}
