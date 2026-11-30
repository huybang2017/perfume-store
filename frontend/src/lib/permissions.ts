/**
 * Quyền cần có để mở từng trang khu bán hàng. Chỉ để ẩn menu và nút bấm;
 * việc chặn thật do API thực hiện.
 */
const PAGE_PERMISSIONS: Record<string, string> = {
  dashboard: 'dashboard.view',
  products: 'products.manage',
  variants: 'products.manage',
  categories: 'catalog.manage',
  brands: 'catalog.manage',
  inventory: 'inventory.manage',
  suppliers: 'inventory.manage',
  orders: 'orders.view',
  invoices: 'invoices.view',
  payments: 'payments.manage',
  customers: 'customers.view',
  reviews: 'reviews.manage',
  vouchers: 'vouchers.view',
  chat: 'chat.support',
};

export function can(
  user: { role: string; permissions?: string[] } | null | undefined,
  permission: string,
) {
  if (!user) return false;
  if (user.role === 'admin') return true;
  return !!user.permissions?.includes(permission);
}

/** Quyền của một đường dẫn `/staff/<trang>`; trang khác trả về `undefined`. */
export function permissionForPath(pathname: string) {
  const [, root, segment] = pathname.split('/');
  return root === 'staff' ? PAGE_PERMISSIONS[segment ?? ''] : undefined;
}
