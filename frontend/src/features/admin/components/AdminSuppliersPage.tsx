'use client';

import { useState } from 'react';
import { PageHeader } from '@/components/common/PageHeader';
import { AdminDataTable } from '@/components/admin/AdminDataTable';
import { ConfirmDialog } from '@/components/admin/ConfirmDialog';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import {
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  useCreateSupplierMutation,
  useDeleteSupplierMutation,
  useGetSuppliersQuery,
  useUpdateSupplierMutation,
  type Supplier,
} from '@/store/api/supplierApi';
import { apiErrorMessage } from '@/lib/api-error';
import { vi } from '@/lib/i18n';

const FIELDS = [
  { key: 'name', label: 'Tên nhà cung cấp *' },
  { key: 'contactName', label: 'Người liên hệ' },
  { key: 'phone', label: 'Số điện thoại' },
  { key: 'email', label: 'Email' },
  { key: 'address', label: 'Địa chỉ' },
  { key: 'note', label: 'Ghi chú' },
] as const;

type FieldKey = (typeof FIELDS)[number]['key'];

function SupplierForm({ supplier, onClose }: { supplier?: Supplier; onClose: () => void }) {
  const [create, { isLoading: creating }] = useCreateSupplierMutation();
  const [update, { isLoading: updating }] = useUpdateSupplierMutation();
  const [values, setValues] = useState(
    () =>
      Object.fromEntries(
        FIELDS.map(({ key }) => [key, supplier?.[key] ?? '']),
      ) as Record<FieldKey, string>,
  );
  const [isActive, setIsActive] = useState(supplier?.isActive ?? true);
  const [error, setError] = useState('');

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    const body = { ...values, isActive };
    try {
      if (supplier) await update({ id: supplier.id, body }).unwrap();
      else await create(body).unwrap();
      onClose();
    } catch (err) {
      setError(apiErrorMessage(err, vi.common.apiError));
    }
  };

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>{supplier ? 'Sửa nhà cung cấp' : 'Thêm nhà cung cấp'}</DialogTitle>
        </DialogHeader>
        <form onSubmit={submit} className="space-y-3">
          {FIELDS.map(({ key, label }) => (
            <label key={key} className="block text-sm">
              {label}
              <Input
                className="mt-1"
                value={values[key]}
                onChange={(e) => setValues((prev) => ({ ...prev, [key]: e.target.value }))}
              />
            </label>
          ))}
          <label className="flex items-center gap-2 text-sm">
            <input type="checkbox" checked={isActive} onChange={(e) => setIsActive(e.target.checked)} />
            Đang hợp tác
          </label>
          {error && <ApiErrorAlert message={error} />}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              {vi.common.cancel}
            </Button>
            <Button type="submit" disabled={creating || updating || !values.name.trim()}>
              {creating || updating ? vi.common.saving : vi.common.save}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

export function AdminSuppliersPage() {
  const { data, isLoading, isError } = useGetSuppliersQuery();
  const [remove, { isLoading: removing }] = useDeleteSupplierMutation();
  const [editing, setEditing] = useState<Supplier | 'new' | null>(null);
  const [deleting, setDeleting] = useState<Supplier | null>(null);
  const [error, setError] = useState('');

  return (
    <div>
      <PageHeader
        title="Nhà cung cấp"
        description="Nguồn hàng nhập kho. Giá mua và số lượng được ghi khi nhập hàng ở trang Kho hàng."
        action={<Button onClick={() => setEditing('new')}>Thêm nhà cung cấp</Button>}
      />
      {error && <ApiErrorAlert message={error} className="mb-4" />}
      <AdminDataTable<Supplier>
        data={data?.data ?? []}
        isLoading={isLoading}
        isError={isError}
        emptyMessage={vi.common.noData}
        columns={[
          { key: 'name', header: 'Tên nhà cung cấp' },
          { key: 'contactName', header: 'Người liên hệ', render: (r) => r.contactName || '—' },
          { key: 'phone', header: 'Số điện thoại', render: (r) => r.phone || '—' },
          { key: 'email', header: 'Email', render: (r) => r.email || '—' },
          {
            key: 'isActive',
            header: vi.common.status,
            render: (r) => (
              <Badge variant={r.isActive ? 'success' : 'default'}>
                {r.isActive ? 'Đang hợp tác' : 'Đã ngừng'}
              </Badge>
            ),
          },
          {
            key: 'id',
            header: vi.common.actions,
            render: (r) => (
              <div className="flex gap-2">
                <Button size="sm" variant="outline" onClick={() => setEditing(r)}>
                  {vi.admin.edit}
                </Button>
                <Button size="sm" variant="outline" onClick={() => setDeleting(r)}>
                  Xoá
                </Button>
              </div>
            ),
          },
        ]}
      />
      {editing && (
        <SupplierForm
          supplier={editing === 'new' ? undefined : editing}
          onClose={() => setEditing(null)}
        />
      )}
      <ConfirmDialog
        open={!!deleting}
        onOpenChange={(open) => !open && setDeleting(null)}
        title="Xoá nhà cung cấp?"
        description={deleting?.name}
        loading={removing}
        onConfirm={async () => {
          setError('');
          try {
            await remove(deleting!.id).unwrap();
          } catch (err) {
            setError(apiErrorMessage(err, vi.common.apiError));
          }
        }}
      />
    </div>
  );
}
