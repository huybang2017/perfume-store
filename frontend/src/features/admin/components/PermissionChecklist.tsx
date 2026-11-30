'use client';

import type { PermissionGroup } from '@/store/api/roleApi';

/** Danh sách quyền theo nhóm, mỗi quyền một ô tick. */
export function PermissionChecklist({
  groups,
  selected,
  onToggle,
}: {
  groups: PermissionGroup[];
  selected: string[];
  /** Bỏ trống thì chỉ xem. */
  onToggle?: (key: string, checked: boolean) => void;
}) {
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      {groups.map((g) => (
        <fieldset key={g.group} className="space-y-2">
          <legend className="mb-1 text-sm font-semibold text-slate-900">
            {g.group}
          </legend>
          {g.items.map((item) => (
            <label
              key={item.key}
              className="flex items-start gap-2 text-sm text-slate-700"
            >
              <input
                type="checkbox"
                className="mt-0.5 h-4 w-4 shrink-0"
                checked={selected.includes(item.key)}
                disabled={!onToggle}
                onChange={(e) => onToggle?.(item.key, e.target.checked)}
              />
              <span>{item.label}</span>
            </label>
          ))}
        </fieldset>
      ))}
    </div>
  );
}
