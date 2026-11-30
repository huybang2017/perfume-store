import { ForbiddenException } from '@nestjs/common';

/**
 * Danh sách quyền của khu bán hàng, dùng để tick khi tạo vai trò.
 * Quản trị người dùng, vai trò và cài đặt luôn chỉ dành cho `admin`.
 */
export const PERMISSION_GROUPS = [
  {
    group: 'Tổng quan',
    items: [
      { key: 'dashboard.view', label: 'Xem tổng quan và báo cáo bán hàng' },
    ],
  },
  {
    group: 'Đơn hàng và hoá đơn',
    items: [
      { key: 'orders.view', label: 'Xem đơn hàng' },
      { key: 'orders.approve', label: 'Duyệt và cập nhật trạng thái đơn' },
      { key: 'orders.cancel', label: 'Huỷ đơn hàng' },
      { key: 'invoices.view', label: 'Xem và in hoá đơn' },
      { key: 'payments.manage', label: 'Quản lý thanh toán, hoàn tiền' },
    ],
  },
  {
    group: 'Hàng hoá',
    items: [
      { key: 'products.manage', label: 'Thêm, sửa sản phẩm và biến thể' },
      { key: 'products.delete', label: 'Xoá sản phẩm' },
      { key: 'catalog.manage', label: 'Thêm, sửa danh mục; sửa thương hiệu' },
      { key: 'inventory.manage', label: 'Quản lý tồn kho' },
    ],
  },
  {
    group: 'Khách hàng',
    items: [
      { key: 'customers.view', label: 'Xem khách hàng' },
      { key: 'reviews.manage', label: 'Duyệt và xoá đánh giá' },
      { key: 'vouchers.view', label: 'Xem mã giảm giá' },
      { key: 'chat.support', label: 'Trò chuyện hỗ trợ' },
    ],
  },
] as const;

export type Permission =
  (typeof PERMISSION_GROUPS)[number]['items'][number]['key'];

export const ALL_PERMISSIONS: Permission[] = PERMISSION_GROUPS.flatMap((g) =>
  g.items.map((i): Permission => i.key),
);

/** Quyền phải đi kèm: không thể duyệt đơn nếu không xem được đơn. */
const REQUIRES: Partial<Record<Permission, Permission>> = {
  'orders.approve': 'orders.view',
  'orders.cancel': 'orders.view',
  'products.delete': 'products.manage',
};

export function withRequiredPermissions(list: Permission[]): Permission[] {
  const set = new Set(list);
  for (const key of list) {
    const required = REQUIRES[key];
    if (required) set.add(required);
  }
  return ALL_PERMISSIONS.filter((p) => set.has(p));
}

export interface PermissionHolder {
  role: string;
  permissions?: string[];
}

export function hasPermission(user: PermissionHolder, permission: Permission) {
  if (user.role === 'admin') return true;
  return user.role === 'staff' && !!user.permissions?.includes(permission);
}

/** Nhân viên thiếu quyền được đối xử như khách hàng (chỉ thấy dữ liệu của mình). */
export function roleFor(user: PermissionHolder, permission: Permission): string {
  return hasPermission(user, permission) ? user.role : 'customer';
}

export function assertPermission(
  user: PermissionHolder,
  permission: Permission,
) {
  if (!hasPermission(user, permission)) {
    throw new ForbiddenException('Bạn chưa được cấp quyền cho chức năng này');
  }
}
