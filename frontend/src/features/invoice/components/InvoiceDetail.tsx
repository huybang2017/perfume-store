'use client';

import Link from 'next/link';
import { ArrowLeft, Printer } from 'lucide-react';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { Button } from '@/components/ui/button';
import { Skeleton } from '@/components/ui/skeleton';
import { apiErrorMessage } from '@/lib/api-error-message';
import { viInvoices } from '@/lib/i18n/vi.invoices';
import { useGetInvoiceQuery } from '@/store/api/invoiceApi';
import { useSalesPaths } from '../useSalesPaths';
import { InvoiceDocument } from './InvoiceDocument';

const t = viInvoices.detail;

export function InvoiceDetail({ invoiceId }: { invoiceId: string }) {
  const paths = useSalesPaths();
  const { data, isLoading, isError, error } = useGetInvoiceQuery(invoiceId, {
    refetchOnMountOrArgChange: true,
  });
  const invoice = data?.data;

  return (
    <div className="space-y-4">
      <div className="no-print mx-auto flex max-w-3xl flex-wrap justify-between gap-3">
        <Button asChild variant="outline">
          <Link href={paths.invoices}>
            <ArrowLeft className="h-4 w-4" />
            {t.back}
          </Link>
        </Button>
        <Button disabled={!invoice} onClick={() => window.print()}>
          <Printer className="h-4 w-4" />
          {t.print}
        </Button>
      </div>

      {isLoading ? (
        <Skeleton className="mx-auto h-96 w-full max-w-3xl" />
      ) : isError || !invoice ? (
        <ApiErrorAlert message={apiErrorMessage(error) ?? t.notFound} />
      ) : (
        <InvoiceDocument invoice={invoice} />
      )}
    </div>
  );
}
