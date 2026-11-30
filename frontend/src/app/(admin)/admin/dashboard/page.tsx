'use client';

import Link from 'next/link';
import {
  Users,
  Package,
  ShoppingCart,
  DollarSign,
  ArrowRight,
  TrendingUp,
  Plus,
} from 'lucide-react';
import { KpiCard } from '@/components/common/KpiCard';
import { PageHeader } from '@/components/common/PageHeader';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { useGetStatsQuery } from '@/store/api/dashboardApi';
import { SalesReportSection } from '@/features/reports/components/SalesReportSection';
import { formatVND, vi } from '@/lib/i18n';
import { ROUTES } from '@/constants/routes';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';

const quickActions = [
  { href: ROUTES.admin.products, label: vi.admin.manageProducts, icon: Package },
  { href: ROUTES.admin.orders, label: vi.admin.viewOrders, icon: ShoppingCart },
  { href: ROUTES.admin.vouchers, label: vi.admin.createVoucher, icon: Plus },
  { href: ROUTES.admin.inventory, label: vi.admin.checkInventory, icon: TrendingUp },
];

export default function AdminDashboardPage() {
  const { data, isLoading, isError } = useGetStatsQuery();
  const stats = data?.data;

  return (
    <div className="space-y-8">
      <PageHeader title={vi.admin.dashboard} description={vi.admin.dashboardDesc} />

      {isError && <ApiErrorAlert />}

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <KpiCard
          label={vi.admin.revenue}
          value={stats?.revenue != null ? formatVND(stats.revenue) : undefined}
          icon={DollarSign}
          isLoading={isLoading}
          accent="warning"
          trend={vi.admin.revenueTrend}
        />
        <KpiCard
          label={vi.admin.totalOrders}
          value={stats?.totalOrders}
          icon={ShoppingCart}
          isLoading={isLoading}
          accent="success"
        />
        <KpiCard
          label={vi.admin.totalCustomers}
          value={stats?.totalCustomers}
          icon={Users}
          isLoading={isLoading}
          accent="primary"
        />
        <KpiCard
          label={vi.admin.totalProducts}
          value={stats?.totalProducts}
          icon={Package}
          isLoading={isLoading}
          accent="neutral"
        />
      </div>

      <Card>
        <CardHeader>
          <CardTitle>{vi.admin.quickActions}</CardTitle>
        </CardHeader>
        <CardContent className="grid gap-2 sm:grid-cols-2 xl:grid-cols-4">
          {quickActions.map(({ href, label, icon: Icon }) => (
            <Link key={href} href={href}>
              <Button
                variant="outline"
                className="h-auto w-full justify-between py-3 text-left font-normal"
              >
                <span className="flex items-center gap-2">
                  <Icon className="h-4 w-4 text-blue-600" />
                  {label}
                </span>
                <ArrowRight className="h-4 w-4 text-slate-400" />
              </Button>
            </Link>
          ))}
        </CardContent>
      </Card>

      <SalesReportSection />
    </div>
  );
}
