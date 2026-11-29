'use client';

import { usePathname } from 'next/navigation';

/**
 * Links inside the sales pages stay in the area the page was opened in, so the
 * same components also work if they are re-exported under /staff.
 */
export function useSalesPaths() {
  const base = usePathname()?.startsWith('/staff') ? '/staff' : '/admin';
  return {
    orders: `${base}/orders`,
    invoices: `${base}/invoices`,
    invoice: (id: string) => `${base}/invoices/${id}`,
  };
}
