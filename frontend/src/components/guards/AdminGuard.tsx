'use client';

import { useEffect, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { useAuth } from '@/hooks/useAuth';
import { ROUTES } from '@/constants/routes';
import { vi } from '@/lib/i18n';
import {
  AREA_ROLES,
  homeForRole,
  type DashboardArea,
} from '@/lib/role-routes';

export function AdminGuard({
  area,
  children,
}: {
  area: DashboardArea;
  children: React.ReactNode;
}) {
  const router = useRouter();
  const pathname = usePathname();
  const { isAuthenticated, user, token } = useAuth();
  const [mounted, setMounted] = useState(false);
  const allowed = !!user && AREA_ROLES[area].includes(user.role);

  useEffect(() => {
    setMounted(true);
  }, []);

  useEffect(() => {
    if (!mounted) return;
    if (!isAuthenticated && !token) {
      router.replace(
        `${ROUTES.auth.login}?redirect=${encodeURIComponent(pathname)}`,
      );
      return;
    }
    if (user && !allowed) {
      router.replace(homeForRole(user.role));
    }
  }, [mounted, isAuthenticated, allowed, user, token, pathname, router]);

  if (!mounted) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-surface text-sm text-slate-600">
        {vi.common.loading}
      </div>
    );
  }

  if (!isAuthenticated && !token) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-surface text-sm text-slate-600">
        {vi.admin.checkingAccess}
      </div>
    );
  }

  if (user && !allowed) {
    return null;
  }

  if (!user) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-surface text-sm text-slate-600">
        {vi.common.loading}
      </div>
    );
  }

  return <>{children}</>;
}
