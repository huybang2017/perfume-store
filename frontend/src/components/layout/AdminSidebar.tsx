'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  ArrowLeftRight,
  ChevronLeft,
  ChevronRight,
  Store,
} from 'lucide-react';
import { cn } from '@/lib/utils';
import { ROUTES } from '@/constants/routes';
import { vi } from '@/lib/i18n';
import { viUsers } from '@/lib/i18n/vi.users';
import { Button } from '@/components/ui/button';
import { useAuth } from '@/hooks/useAuth';
import type { DashboardArea } from '@/lib/role-routes';
import { can, permissionForPath } from '@/lib/permissions';
import { SIDEBAR_MENUS } from '@/components/layout/sidebar-menus';

interface AdminSidebarProps {
  area: DashboardArea;
  collapsed: boolean;
  onToggle: () => void;
  /** Bản hiển thị trong ngăn kéo trên màn hình nhỏ. */
  mobile?: boolean;
}

export function AdminSidebar({
  area,
  collapsed,
  onToggle,
  mobile,
}: AdminSidebarProps) {
  const pathname = usePathname();
  const { user } = useAuth();
  // Chỉ hiện mục mà tài khoản được cấp quyền.
  const links = SIDEBAR_MENUS[area].filter(({ href }) => {
    const permission = permissionForPath(href);
    return !permission || can(user, permission);
  });
  // Chỉ quản trị viên dùng được cả hai khu.
  const otherArea =
    user?.role !== 'admin'
      ? null
      : area === 'admin'
        ? { href: ROUTES.staff.dashboard, label: viUsers.areas.toStaff }
        : { href: ROUTES.admin.dashboard, label: viUsers.areas.toAdmin };

  return (
    <aside
      className={cn(
        'shrink-0 flex-col border-r border-slate-200 bg-white transition-all duration-300',
        mobile ? 'flex' : 'hidden md:flex',
        collapsed ? 'w-[72px]' : 'w-64',
      )}
    >
      <div
        className={cn(
          'flex h-16 items-center border-b border-slate-200 px-4',
          collapsed ? 'justify-center' : 'justify-between',
        )}
      >
        {!collapsed && (
          <Link href={links[0]?.href ?? '/'} className="flex items-center gap-2">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-600 text-white">
              <Store className="h-4 w-4" />
            </div>
            <span className="flex flex-col leading-tight">
              <span className="font-semibold text-slate-900">{vi.brand.name}</span>
              <span className="text-xs text-slate-500">{viUsers.areas[area]}</span>
            </span>
          </Link>
        )}
        <Button
          variant="ghost"
          size="icon"
          onClick={onToggle}
          className="h-8 w-8 shrink-0"
          aria-label={collapsed ? 'Mở rộng' : 'Thu gọn'}
        >
          {collapsed ? <ChevronRight className="h-4 w-4" /> : <ChevronLeft className="h-4 w-4" />}
        </Button>
      </div>
      <nav className="flex-1 space-y-1 overflow-y-auto p-3">
        {links.map(({ href, label, icon: Icon }) => {
          const active = pathname === href || pathname.startsWith(`${href}/`);
          return (
            <Link
              key={href}
              href={href}
              title={collapsed ? label : undefined}
              className={cn(
                'flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-all duration-200',
                active
                  ? 'bg-blue-600 text-white shadow-sm'
                  : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900',
                collapsed && 'justify-center px-2',
              )}
            >
              <Icon className="h-4 w-4 shrink-0" />
              {!collapsed && <span>{label}</span>}
            </Link>
          );
        })}
      </nav>
      {otherArea && (
        <div className="border-t border-slate-200 p-3">
          <Link
            href={otherArea.href}
            title={otherArea.label}
            className={cn(
              'flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-blue-700 hover:bg-blue-50',
              collapsed && 'justify-center px-2',
            )}
          >
            <ArrowLeftRight className="h-4 w-4 shrink-0" />
            {!collapsed && <span>{otherArea.label}</span>}
          </Link>
        </div>
      )}
      {!collapsed && (
        <div className="border-t border-slate-200 p-4">
          <p className="text-xs text-slate-400">{vi.admin.version}</p>
        </div>
      )}
    </aside>
  );
}
