import { Suspense } from 'react';
import { AdminInvoicesPage } from '@/features/invoice/components/AdminInvoicesPage';

export default function InvoicesPage() {
  return (
    <Suspense>
      <AdminInvoicesPage />
    </Suspense>
  );
}
