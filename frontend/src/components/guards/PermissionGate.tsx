'use client';

import { useEffect } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { useAuth } from '@/hooks/useAuth';
import { can, permissionForPath } from '@/lib/permissions';
import { SIDEBAR_MENUS } from '@/components/layout/sidebar-menus';

/** Chặn hiển thị trang khu bán hàng mà nhân viên chưa được cấp quyền. */
export function PermissionGate({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const { user } = useAuth();
  const permission = permissionForPath(pathname);
  const allowed = !permission || can(user, permission);

  // Trang tổng quan là trang sau đăng nhập: chuyển tới mục đầu tiên được phép.
  const fallback =
    !allowed && pathname === '/staff/dashboard'
      ? SIDEBAR_MENUS.staff.find((link) => {
          const needed = permissionForPath(link.href);
          return !needed || can(user, needed);
        })?.href
      : undefined;

  useEffect(() => {
    if (fallback) router.replace(fallback);
  }, [fallback, router]);

  if (allowed) return <>{children}</>;
  if (fallback) return null;
  return (
    <p
      role="alert"
      className="rounded-xl bg-amber-50 px-4 py-3 text-sm text-amber-900"
    >
      Bạn chưa được cấp quyền xem trang này. Hãy liên hệ quản trị viên.
    </p>
  );
}
