'use client';

import { useState } from 'react';
import { Plus } from 'lucide-react';
import { PageHeader } from '@/components/common/PageHeader';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { FormField } from '@/components/common/FormField';
import { AdminDataTable } from '@/components/admin/AdminDataTable';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  useCreateRoleMutation,
  useDeleteRoleMutation,
  useGetPermissionCatalogQuery,
  useGetRolesQuery,
  useUpdateRoleMutation,
  type SaveRoleBody,
  type StaffRole,
} from '@/store/api/roleApi';
import { PermissionChecklist } from './PermissionChecklist';
import { apiErrorMessage } from '@/lib/api-error';

const emptyForm: SaveRoleBody = { name: '', description: '', permissions: [] };

export function AdminRolesPage() {
  const { data, isLoading, isError } = useGetRolesQuery();
  const { data: catalog } = useGetPermissionCatalogQuery();
  const [createRole, { isLoading: creating }] = useCreateRoleMutation();
  const [updateRole, { isLoading: updating }] = useUpdateRoleMutation();
  const [deleteRole, { isLoading: deleting }] = useDeleteRoleMutation();

  const [dialog, setDialog] = useState<{ editing: StaffRole | null } | null>(
    null,
  );
  const [form, setForm] = useState<SaveRoleBody>(emptyForm);
  const [formError, setFormError] = useState('');
  const [removing, setRemoving] = useState<StaffRole | null>(null);
  const [error, setError] = useState('');

  const roles = Array.isArray(data?.data) ? data.data : [];
  const groups = Array.isArray(catalog?.data) ? catalog.data : [];
  const allKeys = groups.flatMap((g) => g.items.map((i) => i.key));
  const allSelected =
    allKeys.length > 0 && allKeys.every((k) => form.permissions.includes(k));
  const saving = creating || updating;

  const openForm = (role: StaffRole | null) => {
    setForm(
      role
        ? {
            name: role.name,
            description: role.description ?? '',
            permissions: role.permissions,
          }
        : emptyForm,
    );
    setFormError('');
    setError('');
    setDialog({ editing: role });
  };

  const toggle = (key: string, checked: boolean) =>
    setForm((f) => ({
      ...f,
      permissions: checked
        ? [...f.permissions, key]
        : f.permissions.filter((p) => p !== key),
    }));

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (form.name.trim().length < 2) {
      return setFormError('Tên vai trò tối thiểu 2 ký tự');
    }
    if (!form.permissions.length) {
      return setFormError('Hãy tick ít nhất một quyền');
    }
    try {
      const editing = dialog?.editing;
      if (editing) {
        await updateRole({ id: editing.id, body: form }).unwrap();
      } else {
        await createRole(form).unwrap();
      }
      setDialog(null);
    } catch (err) {
      setFormError(apiErrorMessage(err, 'Thao tác không thành công.'));
    }
  };

  const confirmRemove = async () => {
    if (!removing) return;
    try {
      await deleteRole(removing.id).unwrap();
    } catch (err) {
      setError(apiErrorMessage(err, 'Thao tác không thành công.'));
    }
    setRemoving(null);
  };

  return (
    <div>
      <PageHeader
        title="Vai trò & quyền"
        description="Tạo vai trò cho nhân viên và tick các quyền được dùng."
        action={
          <Button onClick={() => openForm(null)}>
            <Plus className="mr-2 h-4 w-4" />
            Tạo vai trò
          </Button>
        }
      />

      <p className="mb-4 rounded-xl border border-blue-100 bg-blue-50 px-4 py-3 text-sm text-blue-900">
        Quản trị viên luôn có toàn quyền. Nhân viên không gán vai trò riêng có
        toàn quyền bán hàng. Quản lý người dùng, vai trò và cài đặt chỉ dành cho
        quản trị viên.
      </p>

      {error && <ApiErrorAlert className="mb-4" message={error} />}
      {isError && (
        <ApiErrorAlert
          className="mb-4"
          message="Không tải được danh sách vai trò."
        />
      )}

      <AdminDataTable<StaffRole>
        data={roles}
        isLoading={isLoading}
        emptyMessage="Chưa có vai trò nào"
        columns={[
          { key: 'name', header: 'Tên vai trò' },
          {
            key: 'description',
            header: 'Mô tả',
            render: (r) => r.description || '—',
          },
          {
            key: 'permissions',
            header: 'Số quyền',
            render: (r) => `${r.permissions.length}/${allKeys.length}`,
          },
          { key: 'userCount', header: 'Số tài khoản' },
          {
            key: 'id',
            header: 'Thao tác',
            render: (r) => (
              <div className="flex gap-2 whitespace-nowrap">
                <Button size="sm" variant="outline" onClick={() => openForm(r)}>
                  Sửa
                </Button>
                <Button
                  size="sm"
                  variant="ghost"
                  className="text-red-600"
                  onClick={() => {
                    setError('');
                    setRemoving(r);
                  }}
                >
                  Xoá
                </Button>
              </div>
            ),
          },
        ]}
      />

      <Dialog open={!!dialog} onOpenChange={(open) => !open && setDialog(null)}>
        <DialogContent className="max-h-[90vh] max-w-2xl overflow-y-auto">
          <DialogHeader>
            <DialogTitle>
              {dialog?.editing ? 'Sửa vai trò' : 'Tạo vai trò'}
            </DialogTitle>
            <DialogDescription>
              Thay đổi quyền áp dụng ngay cho các tài khoản đang giữ vai trò.
              Menu của họ cập nhật khi tải lại trang.
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleSubmit} className="space-y-4" noValidate>
            <FormField label="Tên vai trò" htmlFor="role-name">
              <Input
                id="role-name"
                value={form.name}
                maxLength={100}
                placeholder="Ví dụ: Thu ngân"
                onChange={(e) => setForm({ ...form, name: e.target.value })}
              />
            </FormField>
            <FormField label="Mô tả" htmlFor="role-desc">
              <Input
                id="role-desc"
                value={form.description}
                maxLength={500}
                onChange={(e) =>
                  setForm({ ...form, description: e.target.value })
                }
              />
            </FormField>
            <div className="space-y-3 rounded-xl border border-slate-200 p-4">
              <label className="flex items-center gap-2 border-b border-slate-100 pb-3 text-sm font-medium">
                <input
                  type="checkbox"
                  className="h-4 w-4"
                  checked={allSelected}
                  onChange={(e) =>
                    setForm({
                      ...form,
                      permissions: e.target.checked ? allKeys : [],
                    })
                  }
                />
                Chọn tất cả quyền
              </label>
              <PermissionChecklist
                groups={groups}
                selected={form.permissions}
                onToggle={toggle}
              />
              <p className="text-xs text-slate-500">
                Quyền duyệt và huỷ đơn tự kèm quyền xem đơn; quyền xoá sản phẩm
                tự kèm quyền thêm, sửa sản phẩm.
              </p>
            </div>
            {formError && (
              <p role="alert" className="text-sm text-red-600">
                {formError}
              </p>
            )}
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => setDialog(null)}
              >
                Huỷ
              </Button>
              <Button type="submit" disabled={saving}>
                {saving ? 'Đang lưu...' : 'Lưu'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <Dialog
        open={!!removing}
        onOpenChange={(open) => !open && setRemoving(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Xoá vai trò {removing?.name}?</DialogTitle>
            <DialogDescription>
              Chỉ xoá được vai trò chưa gán cho tài khoản nào.
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="outline" onClick={() => setRemoving(null)}>
              Huỷ
            </Button>
            <Button variant="danger" disabled={deleting} onClick={confirmRemove}>
              Xoá
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
