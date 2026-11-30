'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import Link from 'next/link';
import { CheckCircle2, Download, FileText, ShoppingCart } from 'lucide-react';
import { PageHeader } from '@/components/common/PageHeader';
import { OrderStatusBadge } from '@/components/common/StatusBadge';
import { OrderTimeline } from '@/components/common/OrderTimeline';
import {
  AdminDataTable,
  AdminPagination,
  AdminStatsRow,
  AdminFilterField,
  AdminToolbar,
  ConfirmDialog,
} from '@/components/admin';
import { Button } from '@/components/ui/button';
import { Select } from '@/components/ui/select';
import { Input } from '@/components/ui/input';
import {
  Sheet,
  SheetBody,
  SheetContent,
  SheetFooter,
  SheetHeader,
  SheetTitle,
} from '@/components/ui/sheet';
import { Skeleton } from '@/components/ui/skeleton';
import {
  useGetOrdersQuery,
  useGetOrderQuery,
  useGetOrderStatsQuery,
  useBulkOrdersMutation,
  useUpdateOrderStatusMutation,
  useCancelOrderMutation,
} from '@/store/api/orderApi';
import type { Order, OrderStatus } from '@/types/api';
import { formatDate, formatPaymentMethod, formatPaymentStatus, formatVND, vi } from '@/lib/i18n';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { orderStatusConfig } from '@/lib/design';
import { useRouter, useSearchParams } from 'next/navigation';
import { useAuth } from '@/hooks/useAuth';
import { can } from '@/lib/permissions';
import { useSalesPaths } from '@/features/invoice/useSalesPaths';
import { useGetInvoiceByOrderQuery } from '@/store/api/invoiceApi';
import { apiErrorMessage } from '@/lib/api-error-message';
import { viInvoices } from '@/lib/i18n/vi.invoices';
import { canCancelOrder, ORDER_TRANSITIONS } from '../order-workflow';
import { ActionNotice, type Notice } from './ActionNotice';

const STATUSES: OrderStatus[] = [
  'pending',
  'confirmed',
  'processing',
  'shipped',
  'delivered',
  'cancelled',
];

const SORT_OPTIONS = [
  { value: 'newest', label: vi.admin.sortNewest },
  { value: 'oldest', label: vi.admin.sortOldest },
  { value: 'total_desc', label: vi.admin.sortTotalDesc },
  { value: 'total_asc', label: vi.admin.sortTotalAsc },
];

export function AdminOrdersTable() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const page = Math.max(1, Number(searchParams.get('page')) || 1);
  const limit = Number(searchParams.get('limit')) || 10;
  const search = searchParams.get('search') ?? '';
  const status = searchParams.get('status') ?? '';
  const paymentStatus = searchParams.get('paymentStatus') ?? '';
  const paymentMethod = searchParams.get('paymentMethod') ?? '';
  const dateFrom = searchParams.get('dateFrom') ?? '';
  const dateTo = searchParams.get('dateTo') ?? '';
  const sort = searchParams.get('sort') ?? 'newest';

  const [searchInput, setSearchInput] = useState(search);
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [cancelId, setCancelId] = useState<string | null>(null);
  const [notice, setNotice] = useState<Notice | null>(null);
  const paths = useSalesPaths();
  const { user } = useAuth();
  const mayApprove = can(user, 'orders.approve');
  const mayCancel = can(user, 'orders.cancel');

  const push = useCallback(
    (patch: Record<string, string>) => {
      const p = new URLSearchParams(searchParams.toString());
      Object.entries(patch).forEach(([k, v]) => {
        if (v) p.set(k, v);
        else p.delete(k);
      });
      if (!patch.page) p.delete('page');
      router.push(`?${p.toString()}`, { scroll: false });
    },
    [router, searchParams],
  );

  useEffect(() => setSearchInput(search), [search]);

  const { data: statsData, isLoading: statsLoading } = useGetOrderStatsQuery();
  const { data, isLoading, isFetching, isError } = useGetOrdersQuery({
    page,
    limit,
    search: search || undefined,
    status: (status as OrderStatus) || undefined,
    paymentStatus: paymentStatus || undefined,
    paymentMethod: paymentMethod || undefined,
    dateFrom: dateFrom || undefined,
    dateTo: dateTo || undefined,
    sort: sort as 'newest' | 'oldest' | 'total_asc' | 'total_desc',
  });
  const [bulkOrders] = useBulkOrdersMutation();
  const { data: detailData, isLoading: detailLoading, isError: detailError } = useGetOrderQuery(selectedId!, {
    skip: !selectedId,
  });
  const [updateStatus, { isLoading: updating }] = useUpdateOrderStatusMutation();
  const [cancelOrder, { isLoading: cancelling }] = useCancelOrderMutation();
  const { data: invoiceData } = useGetInvoiceByOrderQuery(selectedId!, {
    skip: !selectedId,
  });
  const busy = updating || cancelling;

  // A message about one order must not follow the user to another one.
  const openOrder = (id: string | null) => {
    setNotice(null);
    setSelectedId(id);
  };

  /** Runs a mutation and always tells the user how it ended */
  const runAction = async (action: () => Promise<unknown>, success: string) => {
    setNotice(null);
    try {
      await action();
      setNotice({ type: 'success', message: success });
    } catch (error) {
      setNotice({
        type: 'error',
        message: apiErrorMessage(error) ?? viInvoices.orders.actionFailed,
      });
    }
  };

  /** Cancelling has its own endpoint (it returns stock) and asks first */
  const changeStatus = (id: string, next: OrderStatus) => {
    if (next === 'cancelled') {
      setCancelId(id);
      return;
    }
    void runAction(
      () => updateStatus({ id, status: next }).unwrap(),
      next === 'confirmed'
        ? viInvoices.orders.approved
        : viInvoices.orders.updated,
    );
  };

  const runBulk = async (action: 'confirm' | 'cancel') => {
    const ids = [...selected];
    setSelected(new Set());
    setNotice(null);
    try {
      const res = await bulkOrders({ ids, action }).unwrap();
      const failed = res.data?.failed ?? [];
      setNotice({
        type: failed.length ? 'error' : 'success',
        message: res.message,
        details: failed.map((f) => `${f.orderNumber ?? f.id}: ${f.reason}`),
      });
    } catch (error) {
      setNotice({
        type: 'error',
        message: apiErrorMessage(error) ?? viInvoices.orders.actionFailed,
      });
    }
  };

  const orders = Array.isArray(data?.data) ? data.data : [];
  // currentData: never show the previously opened order while loading another
  const order = detailData?.data?.id === selectedId ? detailData?.data : undefined;
  const invoice = invoiceData?.data?.orderId === selectedId ? invoiceData?.data : null;
  const meta = data?.meta;
  const filterCount = [status, paymentStatus, paymentMethod, dateFrom, dateTo].filter(Boolean).length;

  const toggleAll = (checked: boolean) => {
    setSelected(checked ? new Set(orders.map((o) => o.id)) : new Set());
  };
  const toggleRow = (id: string, checked: boolean) => {
    setSelected((prev) => {
      const next = new Set(prev);
      if (checked) next.add(id);
      else next.delete(id);
      return next;
    });
  };

  const handleExport = () => {
    const rows = orders.map((o) =>
      [o.orderNumber, o.status, o.total, o.createdAt].join(','),
    );
    const csv = ['Ma don,Trang thai,Tong tien,Ngay\n', ...rows].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `don-hang-${Date.now()}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const sortOptions = useMemo(() => SORT_OPTIONS, []);

  return (
    <div className="space-y-6">
      <PageHeader
        title={vi.admin.orders}
        description={vi.admin.ordersDesc}
        action={
          <Button asChild variant="outline">
            <Link href={paths.invoices}>
              <FileText className="h-4 w-4" />
              {viInvoices.orders.invoiceList}
            </Link>
          </Button>
        }
      />

      <AdminStatsRow
        isLoading={statsLoading}
        columns={5}
        stats={[
          { label: vi.admin.totalOrders, value: statsData?.data?.total, icon: ShoppingCart },
          { label: vi.admin.pendingOrders, value: statsData?.data?.pending, icon: ShoppingCart, accent: 'warning' },
          { label: vi.admin.shippingOrders, value: statsData?.data?.shipped, icon: ShoppingCart },
          { label: vi.admin.completedOrders, value: statsData?.data?.delivered, icon: ShoppingCart, accent: 'success' },
          { label: vi.admin.cancelledOrders, value: statsData?.data?.cancelled, icon: ShoppingCart },
        ]}
      />

      <AdminToolbar
        search={searchInput}
        onSearchChange={setSearchInput}
        onSearchSubmit={() => push({ search: searchInput, page: '1' })}
        searchPlaceholder="Mã đơn, tên khách, số điện thoại..."
        sortValue={sort}
        sortOptions={sortOptions}
        onSortChange={(v) => push({ sort: v, page: '1' })}
        filterCount={filterCount}
        onClearFilters={() =>
          push({
            status: '',
            paymentStatus: '',
            paymentMethod: '',
            dateFrom: '',
            dateTo: '',
            page: '1',
          })
        }
        actions={
          <Button variant="outline" onClick={handleExport}>
            <Download className="mr-2 h-4 w-4" />
            {vi.admin.export}
          </Button>
        }
        filters={
          <>
            <AdminFilterField label={vi.admin.filterStatus}>
              <Select
                className="h-10"
                value={status}
                onChange={(e) => push({ status: e.target.value, page: '1' })}
              >
                <option value="">{vi.admin.allStatuses}</option>
                {STATUSES.map((s) => (
                  <option key={s} value={s}>
                    {orderStatusConfig[s].label}
                  </option>
                ))}
              </Select>
            </AdminFilterField>
            <AdminFilterField label={vi.admin.paymentStatus}>
              <Select
                className="h-10"
                value={paymentStatus}
                onChange={(e) => push({ paymentStatus: e.target.value, page: '1' })}
              >
                <option value="">{vi.admin.all}</option>
                <option value="unpaid">Chưa thanh toán</option>
                <option value="processing">Đang xử lý</option>
                <option value="paid">Đã thanh toán</option>
                <option value="refunded">Đã hoàn tiền</option>
              </Select>
            </AdminFilterField>
            <AdminFilterField label={vi.admin.paymentMethod}>
              <Select
                className="h-10"
                value={paymentMethod}
                onChange={(e) => push({ paymentMethod: e.target.value, page: '1' })}
              >
                <option value="">{vi.admin.all}</option>
                <option value="COD">COD</option>
                <option value="BANK_TRANSFER">Chuyển khoản</option>
                <option value="VNPAY">VNPay</option>
                <option value="MOMO">MoMo</option>
              </Select>
            </AdminFilterField>
            <AdminFilterField label={vi.admin.dateFrom}>
              <Input
                className="h-10"
                type="date"
                value={dateFrom}
                onChange={(e) => push({ dateFrom: e.target.value, page: '1' })}
              />
            </AdminFilterField>
            <AdminFilterField label={vi.admin.dateTo}>
              <Input
                className="h-10"
                type="date"
                value={dateTo}
                onChange={(e) => push({ dateTo: e.target.value, page: '1' })}
              />
            </AdminFilterField>
          </>
        }
      />

      <div className={isFetching ? 'opacity-70 transition-opacity' : ''}>
        <AdminDataTable<Order>
          data={orders}
          isLoading={isLoading}
          isError={isError}
          emptyMessage={vi.admin.noOrders}
          selectedIds={selected}
          onSelectAll={toggleAll}
          onSelectRow={toggleRow}
          onRowClick={(row) => openOrder(row.id)}
          bulkBar={
            <>
              {mayApprove && (
                <Button size="sm" onClick={() => runBulk('confirm')}>
                  {viInvoices.orders.bulkApprove}
                </Button>
              )}
              {mayCancel && (
                <Button size="sm" variant="danger" onClick={() => runBulk('cancel')}>
                  {vi.admin.bulkCancel}
                </Button>
              )}
            </>
          }
          columns={[
            { key: 'orderNumber', header: vi.order.orderCode },
            {
              key: 'customer',
              header: vi.admin.customerInfo,
              render: (r) => (
                <div>
                  <p className="font-medium">{r.shippingAddress?.fullName ?? '—'}</p>
                  <p className="text-xs text-slate-500">{r.shippingAddress?.phone ?? ''}</p>
                </div>
              ),
            },
            {
              key: 'status',
              header: vi.common.status,
              render: (r) => <OrderStatusBadge status={r.status} />,
            },
            {
              key: 'paymentStatus',
              header: vi.admin.paymentStatus,
              render: (r) => (
                <span className="text-sm">{formatPaymentStatus(r.paymentStatus)}</span>
              ),
            },
            {
              key: 'total',
              header: vi.checkout.total,
              render: (r) => <span className="font-medium">{formatVND(r.total)}</span>,
            },
            {
              key: 'createdAt',
              header: vi.common.date,
              render: (r) => formatDate(r.createdAt),
            },
            {
              key: 'id',
              header: vi.common.actions,
              render: (r) => (
                <div className="flex gap-1" onClick={(e) => e.stopPropagation()}>
                  <Button variant="outline" size="sm" onClick={() => openOrder(r.id)}>
                    {vi.admin.viewDetail}
                  </Button>
                  {mayApprove && r.status === 'pending' && (
                    <Button size="sm" className="whitespace-nowrap" disabled={busy} onClick={() => changeStatus(r.id, 'confirmed')}>
                      {viInvoices.orders.approve}
                    </Button>
                  )}
                  {mayCancel && canCancelOrder(r.status) && (
                    <Button variant="ghost" size="sm" onClick={() => setCancelId(r.id)}>
                      {vi.common.cancel}
                    </Button>
                  )}
                </div>
              ),
            },
          ]}
        />
      </div>

      <AdminPagination
        page={page}
        totalPages={meta?.totalPages ?? 1}
        totalItems={meta?.total ?? 0}
        pageSize={limit}
        onPageChange={(p) => push({ page: String(p) })}
        onPageSizeChange={(size) => push({ limit: String(size), page: '1' })}
        isLoading={isFetching}
      />

      {/* Fixed, so the result is visible however far the list is scrolled */}
      {notice && !selectedId && (
        <div className="fixed bottom-4 right-4 z-40 max-h-[60vh] w-[min(28rem,calc(100vw-2rem))] overflow-y-auto rounded-xl shadow-lg">
          <ActionNotice notice={notice} onDismiss={() => setNotice(null)} />
        </div>
      )}

      <Sheet open={!!selectedId} onOpenChange={(open) => !open && openOrder(null)}>
        <SheetContent className="overflow-y-auto sm:max-w-lg">
          <SheetHeader>
            <SheetTitle>
              {order ? `${vi.order.title} ${order.orderNumber}` : vi.admin.orderDetail}
            </SheetTitle>
          </SheetHeader>
          <SheetBody>
            {detailLoading || (!order && !detailError) ? (
              <div className="space-y-4">
                <Skeleton className="h-6 w-32" />
                <Skeleton className="h-40 w-full" />
              </div>
            ) : detailError ? (
              <ApiErrorAlert />
            ) : order ? (
              <div className="space-y-6">
                {notice && (
                  <ActionNotice notice={notice} onDismiss={() => setNotice(null)} />
                )}
                <div>
                  <p className="mb-2 text-sm font-medium text-slate-600">{vi.admin.customerInfo}</p>
                  <div className="rounded-xl bg-slate-50 p-4 text-sm">
                    <p>{order.shippingAddress?.fullName}</p>
                    <p>{order.shippingAddress?.phone}</p>
                    <p className="text-slate-600">
                      {[
                        order.shippingAddress?.street,
                        order.shippingAddress?.ward,
                        order.shippingAddress?.district,
                        order.shippingAddress?.province,
                      ]
                        .filter(Boolean)
                        .join(', ')}
                    </p>
                  </div>
                </div>

                <div>
                  <p className="mb-2 text-sm font-medium text-slate-600">{vi.common.status}</p>
                  <Select
                    value={order.status}
                    disabled={busy || !mayApprove || ORDER_TRANSITIONS[order.status].length === 0}
                    onChange={(e) =>
                      changeStatus(order.id, e.target.value as OrderStatus)
                    }
                  >
                    {[order.status, ...ORDER_TRANSITIONS[order.status]].map((s) => (
                      <option key={s} value={s}>
                        {orderStatusConfig[s].label}
                      </option>
                    ))}
                  </Select>
                </div>

                <div>
                  <p className="mb-3 text-sm font-medium text-slate-600">{vi.admin.orderTimeline}</p>
                  <OrderTimeline status={order.status} />
                </div>

                <div>
                  <p className="mb-2 text-sm font-medium text-slate-600">{vi.order.items}</p>
                  <ul className="space-y-2">
                    {(Array.isArray(order.items) ? order.items : []).map((item) => (
                      <li
                        key={item.id}
                        className="rounded-xl bg-slate-50 px-4 py-3 text-sm"
                      >
                        <div className="flex justify-between">
                          <span>
                            {item.productName} × {item.quantity}
                          </span>
                          <span className="font-medium">{formatVND(item.totalPrice)}</span>
                        </div>
                        {item.sku && (
                          <p className="mt-1 text-xs text-slate-500">
                            {vi.order.sku}: {item.sku}
                          </p>
                        )}
                      </li>
                    ))}
                  </ul>
                </div>

                <div className="rounded-xl bg-slate-50 p-4 text-sm">
                  <p className="mb-1 text-slate-600">
                    {vi.order.paymentMethod}: {formatPaymentMethod(order.paymentMethod)}
                  </p>
                  <p className="mb-2 text-slate-600">
                    {vi.admin.paymentStatus}: {formatPaymentStatus(order.paymentStatus)}
                  </p>
                  <div className="flex justify-between border-t border-slate-200 pt-2 font-semibold">
                    <span>{vi.checkout.total}</span>
                    <span>{formatVND(order.total)}</span>
                  </div>
                </div>
              </div>
            ) : null}
          </SheetBody>
          {order && (invoice || canCancelOrder(order.status)) && (
            <SheetFooter className="space-y-2">
              {mayApprove && order.status === 'pending' && (
                <Button
                  className="w-full"
                  disabled={busy}
                  onClick={() => changeStatus(order.id, 'confirmed')}
                >
                  <CheckCircle2 className="h-4 w-4" />
                  {viInvoices.orders.approve}
                </Button>
              )}
              {invoice && (
                <Button asChild variant="outline" className="w-full">
                  <Link href={paths.invoice(invoice.id)}>
                    <FileText className="h-4 w-4" />
                    {viInvoices.orders.viewInvoice} {invoice.invoiceNumber}
                  </Link>
                </Button>
              )}
              {mayCancel && canCancelOrder(order.status) && (
                <Button
                  variant="danger"
                  className="w-full"
                  disabled={busy}
                  onClick={() => setCancelId(order.id)}
                >
                  {vi.admin.cancelOrder}
                </Button>
              )}
            </SheetFooter>
          )}
        </SheetContent>
      </Sheet>

      <ConfirmDialog
        open={!!cancelId}
        onOpenChange={(o) => !o && setCancelId(null)}
        title={vi.admin.cancelOrder}
        description={viInvoices.orders.cancelConfirm}
        confirmLabel={vi.order.confirmCancel}
        loading={cancelling}
        onConfirm={async () => {
          if (cancelId) {
            await runAction(
              () =>
                cancelOrder({
                  id: cancelId,
                  reason: viInvoices.orders.staffCancelReason,
                }).unwrap(),
              viInvoices.orders.cancelled,
            );
          }
          setCancelId(null);
        }}
      />
    </div>
  );
}
