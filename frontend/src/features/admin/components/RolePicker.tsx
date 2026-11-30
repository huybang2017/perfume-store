'use client';

import type { PermissionGroup, StaffRole } from '@/store/api/roleApi';
import { viUsers as t } from '@/lib/i18n/vi.users';
import type { User } from '@/types/api';
import { PermissionChecklist } from './PermissionChecklist';

type Role = User['role'];

/** Tick chọn một vai trò cho tài khoản và xem các quyền đi kèm. */
export function RolePicker({
  role,
  staffRoleId,
  staffRoles,
  groups,
  disabled,
  onChange,
}: {
  role: Role;
  staffRoleId: string | null;
  staffRoles: StaffRole[];
  groups: PermissionGroup[];
  disabled?: boolean;
  onChange: (role: Role, staffRoleId: string | null) => void;
}) {
  const options: {
    role: Role;
    staffRoleId: string | null;
    label: string;
    hint: string;
  }[] = [
    {
      role: 'admin',
      staffRoleId: null,
      label: t.roles.admin,
      hint: 'Toàn quyền, gồm người dùng, vai trò và cài đặt',
    },
    {
      role: 'staff',
      staffRoleId: null,
      label: t.roles.staff,
      hint: 'Toàn quyền bán hàng',
    },
    ...staffRoles.map((r) => ({
      role: 'staff' as const,
      staffRoleId: r.id,
      label: r.name,
      hint: r.description || `Nhân viên, ${r.permissions.length} quyền`,
    })),
    {
      role: 'customer',
      staffRoleId: null,
      label: t.roles.customer,
      hint: 'Chỉ mua hàng, không vào khu quản lý',
    },
  ];

  const allKeys = groups.flatMap((g) => g.items.map((i) => i.key));
  const granted =
    role === 'customer'
      ? []
      : staffRoleId
        ? (staffRoles.find((r) => r.id === staffRoleId)?.permissions ?? [])
        : allKeys;

  return (
    <div className="space-y-3">
      <fieldset className="space-y-2" disabled={disabled}>
        <legend className="mb-1 text-sm font-medium">{t.columns.role}</legend>
        {options.map((o) => {
          const checked = o.role === role && o.staffRoleId === staffRoleId;
          return (
            <label
              key={o.staffRoleId ?? o.role}
              className="flex cursor-pointer items-start gap-3 rounded-xl border border-slate-200 px-3 py-2"
            >
              <input
                type="checkbox"
                className="mt-1 h-4 w-4 shrink-0"
                checked={checked}
                // Mỗi tài khoản giữ đúng một vai trò: tick ô khác để đổi.
                onChange={() => onChange(o.role, o.staffRoleId)}
              />
              <span>
                <span className="block text-sm font-medium">{o.label}</span>
                <span className="block text-xs text-slate-500">{o.hint}</span>
              </span>
            </label>
          );
        })}
      </fieldset>
      {role === 'staff' && (
        <div className="rounded-xl bg-slate-50 p-3">
          <p className="mb-3 text-xs text-slate-500">
            Quyền của vai trò đang chọn (chỉ xem):
          </p>
          <PermissionChecklist groups={groups} selected={granted} />
        </div>
      )}
    </div>
  );
}
