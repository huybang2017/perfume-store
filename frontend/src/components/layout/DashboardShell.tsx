'use client';

import { useState } from 'react';
import { PermissionGate } from '@/components/guards/PermissionGate';
import { AdminSidebar } from '@/components/layout/AdminSidebar';
import { AdminHeader } from '@/components/layout/AdminHeader';
import { AdminGuard } from '@/components/guards/AdminGuard';
import { cn } from '@/lib/utils';
import type { DashboardArea } from '@/lib/role-routes';

export function DashboardShell({
  area,
  children,
}: {
  area: DashboardArea;
  children: React.ReactNode;
}) {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <AdminGuard area={area}>
      <div className="flex min-h-screen bg-surface">
        <AdminSidebar
          area={area}
          collapsed={collapsed}
          onToggle={() => setCollapsed((c) => !c)}
        />
        {mobileOpen && (
          <div
            className="fixed inset-0 z-40 bg-text-primary/20 md:hidden"
            onClick={() => setMobileOpen(false)}
          />
        )}
        <div
          className={cn(
            'fixed inset-y-0 left-0 z-50 flex w-64 transform bg-white transition-transform md:hidden',
            mobileOpen ? 'translate-x-0' : '-translate-x-full',
          )}
        >
          <AdminSidebar
            area={area}
            mobile
            collapsed={false}
            onToggle={() => setMobileOpen(false)}
          />
        </div>
        <div className="flex min-w-0 flex-1 flex-col">
          <AdminHeader area={area} onMenuClick={() => setMobileOpen(true)} />
          <main className="flex-1 p-4 sm:p-6 lg:p-8">
            <PermissionGate>{children}</PermissionGate>
          </main>
        </div>
      </div>
    </AdminGuard>
  );
}
