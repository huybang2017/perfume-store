/**
 * Quy tắc phân khu theo vai trò, dùng chung cho middleware, guard và đăng nhập.
 *
 * - `/admin`: quản trị hệ thống, chỉ `admin`.
 * - `/staff`: bán hàng và kho, `staff` và `admin`.
 *
 * Không import gì ở đây để chạy được trong middleware (Edge runtime).
 */

export type AppRole = 'admin' | 'staff' | 'customer';
export type DashboardArea = 'admin' | 'staff';

export const AREA_ROLES: Record<DashboardArea, readonly string[]> = {
  admin: ['admin'],
  staff: ['admin', 'staff'],
};

/**
 * Các trang nghiệp vụ bán hàng. URL cũ `/admin/<tên>` được chuyển sang
 * `/staff/<tên>`, nên liên kết cũ vẫn hoạt động.
 *
 * Thêm trang bán hàng mới: thêm tên vào đây và tạo
 * `app/(staff)/staff/<tên>/page.tsx`.
 */
export const SALES_SEGMENTS: readonly string[] = [
  'products',
  'variants',
  'categories',
  'brands',
  'inventory',
  'suppliers',
  'orders',
  'invoices',
  'payments',
  'customers',
  'reviews',
  'vouchers',
  'chat',
];

function isUnder(pathname: string, base: string) {
  return pathname === base || pathname.startsWith(`${base}/`);
}

export function areaOf(pathname: string): DashboardArea | null {
  if (isUnder(pathname, '/admin')) return 'admin';
  if (isUnder(pathname, '/staff')) return 'staff';
  return null;
}

/** `/admin/orders/1` → `/staff/orders/1`; trang không thuộc bán hàng → `null`. */
export function toStaffPath(pathname: string): string | null {
  const [, root, segment] = pathname.split('/');
  if (root !== 'admin' || !SALES_SEGMENTS.includes(segment ?? '')) return null;
  return `/staff${pathname.slice('/admin'.length)}`;
}

export function homeForRole(role: string | undefined): string {
  if (role === 'admin') return '/admin/dashboard';
  if (role === 'staff') return '/staff/dashboard';
  return '/';
}

export function canAccessPath(pathname: string, role: string | undefined) {
  const area = areaOf(toStaffPath(pathname) ?? pathname);
  return !area || AREA_ROLES[area].includes(role ?? '');
}

/** Trang đến sau khi đăng nhập: `redirect` nếu hợp lệ với vai trò. */
export function resolveLoginRedirect(
  redirect: string | null,
  role: string | undefined,
): string {
  // Chỉ nhận đường dẫn nội bộ.
  if (!redirect || !/^\/(?![/\\])/.test(redirect)) return homeForRole(role);
  const pathname = redirect.split(/[?#]/)[0];
  return canAccessPath(pathname, role) ? redirect : homeForRole(role);
}
