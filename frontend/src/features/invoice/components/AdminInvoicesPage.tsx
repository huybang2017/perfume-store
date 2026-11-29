'use client';

import { useCallback, useEffect, useState } from 'react';
import Link from 'next/link';
import { useRouter, useSearchParams } from 'next/navigation';
import { ArrowLeft, Banknote, FileText, FileX } from 'lucide-react';
import {
  AdminDataTable,
  AdminFilterField,
  AdminPagination,
  AdminStatsRow,
  AdminToolbar,
} from '@/components/admin';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { PageHeader } from '@/components/common/PageHeader';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { apiErrorMessage } from '@/lib/api-error-message';
import { monthRange, todayInVietnam } from '@/lib/date-periods';
import {
  formatDateTimeVi,
  formatMoneyVi,
  viInvoices,
} from '@/lib/i18n/vi.invoices';
import {
  useGetInvoicesQuery,
  type Invoice,
  type InvoiceStatus,
} from '@/store/api/invoiceApi';
import { useSalesPaths } from '../useSalesPaths';
import { InvoiceStatusBadge } from './InvoiceStatusBadge';

const t = viInvoices.list;

export function AdminInvoicesPage() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const paths = useSalesPaths();
  const page = Math.max(1, Number(searchParams.get('page')) || 1);
  const limit = Number(searchParams.get('limit')) || 10;
  const search = searchParams.get('search') ?? '';
  const status = searchParams.get('status') ?? '';
  const dateFrom = searchParams.get('dateFrom') ?? '';
  const dateTo = searchParams.get('dateTo') ?? '';
  const [searchInput, setSearchInput] = useState(search);

  useEffect(() => setSearchInput(search), [search]);

  /** Any change of filter goes back to the first page */
  const push = useCallback(
    (patch: Record<string, string>) => {
      const params = new URLSearchParams(searchParams.toString());
      params.delete('page');
      Object.entries(patch).forEach(([key, value]) => {
        if (value) params.set(key, value);
        else params.delete(key);
      });
      router.push(`?${params.toString()}`, { scroll: false });
    },
    [router, searchParams],
  );

  const invalidRange = Boolean(dateFrom && dateTo && dateFrom > dateTo);
  const { data, isLoading, isFetching, isError, error } = useGetInvoicesQuery(
    {
      page,
      limit,
      search: search || undefined,
      status: (status as InvoiceStatus) || undefined,
      dateFrom: dateFrom || undefined,
      dateTo: dateTo || undefined,
    },
    { skip: invalidRange, refetchOnMountOrArgChange: true },
  );

  const invoices = !invalidRange && data?.data ? data.data : [];
  const meta = invalidRange ? undefined : data?.meta;

  const [year, month] = todayInVietnam().split('-').map(Number);
  const today = todayInVietnam();
  const quickPeriods = [
    { label: t.today, range: { dateFrom: today, dateTo: today } },
    { label: t.thisMonth, range: monthRange(year, month) },
    { label: t.lastMonth, range: monthRange(year, month - 1) },
    { label: t.allTime, range: { dateFrom: '', dateTo: '' } },
  ];
  // The month picker shows a value only when the filter is exactly one month.
  const pickedMonth = (() => {
    if (!dateFrom || !dateTo) return '';
    const [y, m] = dateFrom.split('-').map(Number);
    const range = monthRange(y, m);
    return range.dateFrom === dateFrom && range.dateTo === dateTo
      ? dateFrom.slice(0, 7)
      : '';
  })();

  return (
    <div className="space-y-6">
      <PageHeader
        title={t.title}
        description={t.description}
        action={
          <Button asChild variant="outline">
            <Link href={paths.orders}>
              <ArrowLeft className="h-4 w-4" />
              {t.backToOrders}
            </Link>
          </Button>
        }
      />

      <AdminStatsRow
        isLoading={isLoading}
        columns={3}
        stats={[
          { label: t.issuedCount, value: meta?.issuedCount ?? 0, icon: FileText, accent: 'success' },
          { label: t.voidCount, value: meta?.voidCount ?? 0, icon: FileX },
          { label: t.issuedAmount, value: formatMoneyVi(meta?.issuedAmount ?? 0), icon: Banknote, accent: 'warning' },
        ]}
      />

      <div className="flex flex-wrap items-center gap-2">
        <span className="text-sm text-slate-600">{t.quickPeriod}:</span>
        {quickPeriods.map(({ label, range }) => (
          <Button
            key={label}
            size="sm"
            variant={
              dateFrom === range.dateFrom && dateTo === range.dateTo
                ? 'default'
                : 'outline'
            }
            onClick={() => push({ ...range })}
          >
            {label}
          </Button>
        ))}
        <label className="flex items-center gap-2 text-sm text-slate-600">
          {t.pickMonth}
          <Input
            type="month"
            className="h-8 w-44"
            value={pickedMonth}
            onChange={(e) => {
              if (!e.target.value) return;
              const [y, m] = e.target.value.split('-').map(Number);
              push({ ...monthRange(y, m) });
            }}
          />
        </label>
      </div>

      <AdminToolbar
        search={searchInput}
        onSearchChange={setSearchInput}
        onSearchSubmit={() => push({ search: searchInput })}
        searchPlaceholder={t.searchPlaceholder}
        filterCount={[status, dateFrom, dateTo].filter(Boolean).length}
        onClearFilters={() => push({ status: '', dateFrom: '', dateTo: '' })}
        filters={
          <>
            <AdminFilterField label={t.dateFrom}>
              <Input
                className="h-10"
                type="date"
                value={dateFrom}
                onChange={(e) => push({ dateFrom: e.target.value })}
              />
            </AdminFilterField>
            <AdminFilterField label={t.dateTo}>
              <Input
                className="h-10"
                type="date"
                value={dateTo}
                onChange={(e) => push({ dateTo: e.target.value })}
              />
            </AdminFilterField>
            <AdminFilterField label={t.status}>
              <Select
                className="h-10"
                value={status}
                onChange={(e) => push({ status: e.target.value })}
              >
                <option value="">{t.allStatuses}</option>
                <option value="issued">{viInvoices.statuses.issued}</option>
                <option value="void">{viInvoices.statuses.void}</option>
              </Select>
            </AdminFilterField>
          </>
        }
      />

      {invalidRange && <ApiErrorAlert message={t.invalidRange} />}
      {isError && (
        <ApiErrorAlert message={apiErrorMessage(error) ?? t.loadFailed} />
      )}

      {!invalidRange && !isError && (
        <div className={isFetching ? 'opacity-70 transition-opacity' : ''}>
          <AdminDataTable<Invoice>
            data={invoices}
            isLoading={isLoading}
            emptyMessage={t.empty}
            onRowClick={(row) => router.push(paths.invoice(row.id))}
            columns={[
              { key: 'invoiceNumber', header: t.invoiceNumber },
              { key: 'orderNumber', header: t.orderNumber },
              {
                key: 'customerName',
                header: t.customer,
                render: (r) => (
                  <div>
                    <p className="font-medium">{r.customerName ?? '—'}</p>
                    <p className="text-xs text-slate-500">{r.customerPhone ?? ''}</p>
                  </div>
                ),
              },
              {
                key: 'issuedAt',
                header: t.issuedAt,
                render: (r) => formatDateTimeVi(r.issuedAt),
              },
              {
                key: 'total',
                header: t.total,
                render: (r) => (
                  <span className={r.status === 'void' ? 'text-slate-400 line-through' : 'font-medium'}>
                    {formatMoneyVi(r.total)}
                  </span>
                ),
              },
              {
                key: 'status',
                header: t.status,
                render: (r) => <InvoiceStatusBadge status={r.status} />,
              },
              {
                key: 'id',
                header: '',
                render: (r) => (
                  <Button asChild variant="outline" size="sm" className="whitespace-nowrap">
                    <Link href={paths.invoice(r.id)} onClick={(e) => e.stopPropagation()}>
                      {t.view}
                    </Link>
                  </Button>
                ),
              },
            ]}
          />
        </div>
      )}

      <AdminPagination
        page={page}
        totalPages={meta?.totalPages ?? 1}
        totalItems={meta?.total ?? 0}
        pageSize={limit}
        onPageChange={(p) => push({ page: String(p) })}
        onPageSizeChange={(size) => push({ limit: String(size) })}
        isLoading={isFetching}
      />
    </div>
  );
}
