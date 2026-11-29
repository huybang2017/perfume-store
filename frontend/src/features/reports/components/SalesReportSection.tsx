'use client';

import { useState } from 'react';
import {
  Banknote,
  CheckCircle2,
  Clock,
  Receipt,
  ShoppingCart,
  Wallet,
  XCircle,
} from 'lucide-react';
import { AdminFilterField, AdminStatsRow } from '@/components/admin';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { Skeleton } from '@/components/ui/skeleton';
import { apiErrorMessage } from '@/lib/api-error-message';
import {
  monthRange,
  todayInVietnam,
  yearRange,
  type DateRange,
} from '@/lib/date-periods';
import {
  formatCompactVi,
  formatMoneyVi,
  viInvoices,
} from '@/lib/i18n/vi.invoices';
import {
  useGetSalesReportQuery,
  type SalesReport,
} from '@/store/api/salesReportApi';
import { ColumnChart } from './ColumnChart';

const t = viInvoices.report;

type Mode = 'month' | 'year' | 'custom';

/** "2026-03-09" -> "09/03" and "09/03/2026"; "2026-03" -> "T3/26" and "Tháng 3/2026" */
function periodText(period: string) {
  const [year, month, day] = period.split('-');
  return day
    ? { label: `${day}/${month}`, title: `${day}/${month}/${year}` }
    : {
        label: `T${Number(month)}/${year.slice(2)}`,
        title: `${t.month} ${Number(month)}/${year}`,
      };
}

function ReportBody({ report }: { report: SalesReport }) {
  const { summary, series, bestSellers, groupBy } = report;
  const byDay = groupBy === 'day';
  const rows = series.map((point) => ({
    ...point,
    ...periodText(point.period),
  }));

  return (
    <div className="space-y-6">
      <div>
        <AdminStatsRow
          columns={3}
          stats={[
            { label: t.revenue, value: formatMoneyVi(summary.revenue), icon: Banknote, accent: 'warning' },
            { label: t.paidRevenue, value: formatMoneyVi(summary.paidRevenue), icon: Wallet, accent: 'success' },
            { label: t.averageOrderValue, value: formatMoneyVi(summary.averageOrderValue), icon: Receipt },
          ]}
        />
        <AdminStatsRow
          columns={4}
          stats={[
            { label: t.totalOrders, value: summary.totalOrders, icon: ShoppingCart },
            { label: t.approvedOrders, value: summary.approvedOrders, icon: CheckCircle2, accent: 'success' },
            { label: t.pendingOrders, value: summary.pendingOrders, icon: Clock, accent: 'warning' },
            { label: t.cancelledOrders, value: summary.cancelledOrders, icon: XCircle, accent: 'neutral' },
          ]}
        />
      </div>

      <ColumnChart
        key={`revenue-${report.dateFrom}-${report.dateTo}`}
        title={byDay ? t.revenueByDay : t.revenueByMonth}
        points={rows.map((r) => ({ key: r.period, label: r.label, title: r.title, value: r.revenue }))}
        formatValue={formatMoneyVi}
        formatTick={formatCompactVi}
      />
      <ColumnChart
        key={`orders-${report.dateFrom}-${report.dateTo}`}
        title={byDay ? t.ordersByDay : t.ordersByMonth}
        points={rows.map((r) => ({ key: r.period, label: r.label, title: r.title, value: r.orders }))}
        formatValue={(value) => `${value} ${t.ordersUnit}`}
        formatTick={formatCompactVi}
      />

      <details className="rounded-xl border border-slate-200">
        <summary className="cursor-pointer px-4 py-3 text-sm font-medium text-slate-700">
          {t.showTable}
        </summary>
        <div className="max-h-72 overflow-auto border-t border-slate-200">
          <table className="w-full text-left text-sm">
            <thead className="sticky top-0 bg-slate-50">
              <tr>
                <th className="px-4 py-2 font-semibold">{t.period}</th>
                <th className="px-4 py-2 text-right font-semibold">{t.orderCount}</th>
                <th className="px-4 py-2 text-right font-semibold">{t.revenue}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {rows.map((r) => (
                <tr key={r.period}>
                  <td className="px-4 py-2">{r.title}</td>
                  <td className="px-4 py-2 text-right tabular-nums">{r.orders}</td>
                  <td className="px-4 py-2 text-right tabular-nums">{formatMoneyVi(r.revenue)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </details>

      <div>
        <h3 className="mb-2 text-sm font-semibold text-slate-900">{t.bestSellers}</h3>
        {bestSellers.length === 0 ? (
          <p className="text-sm text-slate-500">{t.noSales}</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead>
                <tr className="border-b border-slate-200 text-slate-500">
                  <th className="w-10 py-2 font-medium">#</th>
                  <th className="py-2 font-medium">{t.product}</th>
                  <th className="py-2 pl-4 text-right font-medium">{t.quantitySold}</th>
                  <th className="py-2 pl-4 text-right font-medium">{t.productAmount}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {bestSellers.map((item, index) => (
                  <tr key={`${item.productId}-${item.productName}`}>
                    <td className="py-2.5 text-slate-500">{index + 1}</td>
                    <td className="py-2.5 font-medium text-slate-900">{item.productName}</td>
                    <td className="py-2.5 pl-4 text-right tabular-nums">{item.quantity}</td>
                    <td className="py-2.5 pl-4 text-right tabular-nums">{formatMoneyVi(item.amount)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

export function SalesReportSection() {
  const [currentYear, currentMonth] = todayInVietnam().split('-').map(Number);
  const [mode, setMode] = useState<Mode>('month');
  const [year, setYear] = useState(currentYear);
  const [month, setMonth] = useState(currentMonth);
  const [custom, setCustom] = useState<DateRange>(() => ({
    dateFrom: monthRange(currentYear, currentMonth).dateFrom,
    dateTo: todayInVietnam(),
  }));

  const range =
    mode === 'month'
      ? monthRange(year, month)
      : mode === 'year'
        ? yearRange(year)
        : custom;
  const problem =
    !range.dateFrom || !range.dateTo
      ? t.chooseRange
      : range.dateFrom > range.dateTo
        ? t.invalidRange
        : null;

  const { currentData, isFetching, isError, error } = useGetSalesReportQuery(
    range,
    { skip: problem !== null, refetchOnMountOrArgChange: true },
  );
  const report = problem ? undefined : currentData?.data;

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t.title}</CardTitle>
        <CardDescription>{t.description}</CardDescription>
      </CardHeader>
      <CardContent className="space-y-6">
        <div className="flex flex-wrap items-end gap-3">
          <AdminFilterField label={t.mode} controlClassName="min-w-[11rem]">
            <Select value={mode} onChange={(e) => setMode(e.target.value as Mode)}>
              <option value="month">{t.modeMonth}</option>
              <option value="year">{t.modeYear}</option>
              <option value="custom">{t.modeCustom}</option>
            </Select>
          </AdminFilterField>
          {mode === 'month' && (
            <AdminFilterField label={t.month}>
              <Select value={month} onChange={(e) => setMonth(Number(e.target.value))}>
                {Array.from({ length: 12 }, (_, i) => i + 1).map((m) => (
                  <option key={m} value={m}>
                    {t.month} {m}
                  </option>
                ))}
              </Select>
            </AdminFilterField>
          )}
          {mode !== 'custom' && (
            <AdminFilterField label={t.year}>
              <Select value={year} onChange={(e) => setYear(Number(e.target.value))}>
                {Array.from({ length: 5 }, (_, i) => currentYear - i).map((y) => (
                  <option key={y} value={y}>
                    {y}
                  </option>
                ))}
              </Select>
            </AdminFilterField>
          )}
          {mode === 'custom' && (
            <>
              <AdminFilterField label={t.dateFrom}>
                <Input
                  type="date"
                  value={custom.dateFrom}
                  onChange={(e) => setCustom((c) => ({ ...c, dateFrom: e.target.value }))}
                />
              </AdminFilterField>
              <AdminFilterField label={t.dateTo}>
                <Input
                  type="date"
                  value={custom.dateTo}
                  onChange={(e) => setCustom((c) => ({ ...c, dateTo: e.target.value }))}
                />
              </AdminFilterField>
            </>
          )}
        </div>

        {problem ? (
          <ApiErrorAlert message={problem} />
        ) : isError ? (
          <ApiErrorAlert message={apiErrorMessage(error) ?? t.loadFailed} />
        ) : report ? (
          <div className={isFetching ? 'opacity-70 transition-opacity' : ''}>
            <ReportBody report={report} />
          </div>
        ) : (
          <Skeleton className="h-96 w-full" />
        )}
      </CardContent>
    </Card>
  );
}
