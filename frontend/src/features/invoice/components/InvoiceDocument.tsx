import {
  formatDateTimeVi,
  formatMoneyVi,
  viInvoices,
} from '@/lib/i18n/vi.invoices';
import { vi } from '@/lib/i18n';
import type { Invoice } from '@/store/api/invoiceApi';

const t = viInvoices.detail;

/**
 * Browser printing: keep only the invoice. The admin shell (sidebar, top bar)
 * and anything marked .no-print is left out. This style exists only while an
 * invoice is on screen.
 */
const PRINT_CSS = `
@media print {
  @page { size: A4; margin: 12mm; }
  aside, body header, .no-print { display: none !important; }
  main { padding: 0 !important; }
  .min-h-screen { min-height: 0 !important; }
  body { background: #fff !important; }
  .invoice-sheet {
    max-width: none !important;
    border: 0 !important;
    box-shadow: none !important;
    padding: 0 !important;
    -webkit-print-color-adjust: exact;
    print-color-adjust: exact;
  }
  .invoice-sheet tr, .invoice-sheet .keep-together { break-inside: avoid; }
}
`;

function Field({ label, value }: { label: string; value: string }) {
  return (
    <p>
      <span className="text-slate-500">{label}: </span>
      <span className="text-slate-900">{value}</span>
    </p>
  );
}

function TotalRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex justify-between gap-6">
      <dt className="text-slate-600">{label}</dt>
      <dd className="tabular-nums">{value}</dd>
    </div>
  );
}

export function InvoiceDocument({ invoice }: { invoice: Invoice }) {
  return (
    <article className="invoice-sheet relative mx-auto max-w-3xl rounded-2xl border border-slate-200 bg-white p-8 text-sm shadow-sm">
      <style>{PRINT_CSS}</style>

      {invoice.status === 'void' && (
        <p
          aria-hidden
          className="pointer-events-none absolute left-1/2 top-1/3 -translate-x-1/2 -rotate-12 whitespace-nowrap rounded-xl border-4 border-red-600 px-6 py-2 text-5xl font-bold text-red-600 opacity-25"
        >
          {t.voidStamp}
        </p>
      )}

      <div className="flex flex-wrap justify-between gap-4 border-b border-slate-300 pb-4">
        <div>
          <p className="text-lg font-semibold text-slate-900">{vi.brand.name}</p>
          <p className="text-slate-600">{t.shopAddress}</p>
          <p className="text-slate-600">{t.shopContact}</p>
        </div>
        <div className="text-right">
          <h2 className="text-xl font-bold text-slate-900">{t.title}</h2>
          <Field label={t.number} value={invoice.invoiceNumber} />
          <Field label={t.issuedAt} value={formatDateTimeVi(invoice.issuedAt)} />
          <Field label={t.orderNumber} value={invoice.orderNumber} />
        </div>
      </div>

      {invoice.status === 'void' && (
        <div className="mt-4 rounded-lg border border-red-300 bg-red-50 px-4 py-2 text-red-800">
          <p className="font-semibold">
            {t.voidStamp}
            {invoice.voidedAt &&
              ` — ${t.voidedAt} ${formatDateTimeVi(invoice.voidedAt)}`}
          </p>
          {invoice.voidReason && (
            <p>
              {t.voidReason}: {invoice.voidReason}
            </p>
          )}
        </div>
      )}

      <div className="grid gap-1 py-4">
        <Field label={t.customer} value={invoice.customerName ?? '—'} />
        <Field label={t.phone} value={invoice.customerPhone ?? '—'} />
        <Field label={t.email} value={invoice.customerEmail ?? '—'} />
        <Field label={t.address} value={invoice.customerAddress ?? '—'} />
      </div>

      <div className="overflow-x-auto">
        <table className="w-full border-collapse text-left">
          <thead>
            <tr className="border-y border-slate-300 bg-slate-50">
              <th className="px-2 py-2 font-semibold">{t.index}</th>
              <th className="px-2 py-2 font-semibold">{t.product}</th>
              <th className="px-2 py-2 text-right font-semibold">{t.quantity}</th>
              <th className="px-2 py-2 text-right font-semibold">{t.unitPrice}</th>
              <th className="px-2 py-2 text-right font-semibold">{t.lineTotal}</th>
            </tr>
          </thead>
          <tbody>
            {invoice.items.map((item, index) => (
              <tr key={`${item.productId}-${item.variantId}-${index}`} className="border-b border-slate-200 align-top">
                <td className="px-2 py-2">{index + 1}</td>
                <td className="px-2 py-2">
                  <p>
                    {item.productName}
                    {item.variantName ? ` — ${item.variantName}` : ''}
                  </p>
                  {item.sku && (
                    <p className="text-xs text-slate-500">
                      {t.sku}: {item.sku}
                    </p>
                  )}
                </td>
                <td className="px-2 py-2 text-right tabular-nums">{item.quantity}</td>
                <td className="px-2 py-2 text-right tabular-nums">{formatMoneyVi(item.unitPrice)}</td>
                <td className="px-2 py-2 text-right tabular-nums">{formatMoneyVi(item.totalPrice)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <dl className="keep-together ml-auto mt-4 grid max-w-xs gap-1">
        <TotalRow label={t.subtotal} value={formatMoneyVi(invoice.subtotal)} />
        <TotalRow
          label={invoice.voucherCode ? `${t.discount} (${invoice.voucherCode})` : t.discount}
          value={`- ${formatMoneyVi(invoice.discount)}`}
        />
        <TotalRow label={t.shippingFee} value={formatMoneyVi(invoice.shippingFee)} />
        <div className="flex justify-between gap-6 border-t border-slate-300 pt-2 text-base font-bold">
          <dt>{t.total}</dt>
          <dd className="tabular-nums">{formatMoneyVi(invoice.total)}</dd>
        </div>
      </dl>

      <div className="mt-4 grid gap-1">
        <Field
          label={t.paymentMethod}
          value={
            viInvoices.paymentMethods[invoice.paymentMethod ?? ''] ??
            invoice.paymentMethod ??
            '—'
          }
        />
        <Field
          label={t.paymentStatus}
          value={viInvoices.paymentStatuses[invoice.paymentStatus ?? ''] ?? '—'}
        />
      </div>

      <div className="keep-together mt-8 grid grid-cols-2 gap-6 text-center">
        <div>
          <p className="font-semibold">{t.buyerSignature}</p>
          <p className="text-xs text-slate-500">{t.signatureHint}</p>
        </div>
        <div>
          <p className="font-semibold">{t.sellerSignature}</p>
          <p className="text-xs text-slate-500">{t.signatureHint}</p>
          <p className="mt-14">
            {t.issuedBy}:{' '}
            {invoice.issuedByName ?? (invoice.issuedBy ? '—' : t.autoIssued)}
          </p>
        </div>
      </div>

      <p className="mt-8 text-center text-slate-500">{t.thanks}</p>
    </article>
  );
}
