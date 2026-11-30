'use client';

import { useState } from 'react';
import Link from 'next/link';
import { Plus } from 'lucide-react';
import { PageHeader } from '@/components/common/PageHeader';
import { ApiErrorAlert } from '@/components/common/ApiErrorAlert';
import { FormField } from '@/components/common/FormField';
import { AdminDataTable } from '@/components/admin/AdminDataTable';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { useAuth } from '@/hooks/useAuth';
import { useDebouncedValue } from '@/hooks/useDebouncedValue';
import {
  useCreateUserMutation,
  useDeleteUserMutation,
  useGetUsersQuery,
  useUpdateUserMutation,
  type UpdateUserBody,
} from '@/store/api/userApi';
import { viUsers as t } from '@/lib/i18n/vi.users';
import { apiErrorMessage } from '@/lib/api-error';
import {
  useGetPermissionCatalogQuery,
  useGetRolesQuery,
} from '@/store/api/roleApi';
import { ROUTES } from '@/constants/routes';
import { RolePicker } from './RolePicker';
import type { User } from '@/types/api';

type Role = User['role'];
const ROLES: Role[] = ['admin', 'staff', 'customer'];
const PAGE_SIZE = 10;

interface FormState {
  email: string;
  password: string;
  fullName: string;
  phone: string;
  role: Role;
  staffRoleId: string | null;
}

const emptyForm: FormState = {
  email: '',
  password: '',
  fullName: '',
  phone: '',
  role: 'customer',
  staffRoleId: null,
};

type Pending = { type: 'lock' | 'delete'; user: User } | null;
type Notice = { tone: 'success' | 'error'; text: string } | null;

export function AdminUsersPage() {
  const { user: me } = useAuth();
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [role, setRole] = useState('');
  const [status, setStatus] = useState('');
  const debouncedSearch = useDebouncedValue(search, 300);

  const { data, isLoading, isError } = useGetUsersQuery({
    page,
    limit: PAGE_SIZE,
    search: debouncedSearch.trim() || undefined,
    role: role || undefined,
    isActive:
      status === 'active' ? true : status === 'locked' ? false : undefined,
  });
  const { data: rolesData } = useGetRolesQuery();
  const { data: catalogData } = useGetPermissionCatalogQuery();
  const staffRoles = Array.isArray(rolesData?.data) ? rolesData.data : [];
  const permissionGroups = Array.isArray(catalogData?.data)
    ? catalogData.data
    : [];
  const roleLabel = (u: User) =>
    (u.role === 'staff' &&
      staffRoles.find((r) => r.id === u.staffRoleId)?.name) ||
    t.roles[u.role];
  const [createUser, { isLoading: creating }] = useCreateUserMutation();
  const [updateUser, { isLoading: updating }] = useUpdateUserMutation();
  const [deleteUser, { isLoading: deleting }] = useDeleteUserMutation();

  // `null`: đóng biểu mẫu; `{ editing: null }`: đang thêm mới.
  const [dialog, setDialog] = useState<{ editing: User | null } | null>(null);
  const [form, setForm] = useState<FormState>(emptyForm);
  const [formError, setFormError] = useState('');
  const [pending, setPending] = useState<Pending>(null);
  const [notice, setNotice] = useState<Notice>(null);

  const users = Array.isArray(data?.data) ? data.data : [];
  const total = data?.meta?.total ?? users.length;
  const totalPages = Math.max(1, data?.meta?.totalPages ?? 1);
  const editing = dialog?.editing ?? null;
  const editingSelf = !!editing && editing.id === me?.id;
  const saving = creating || updating;

  const fail = (error: unknown) =>
    setNotice({ tone: 'error', text: apiErrorMessage(error, t.result.error) });
  const succeed = (text: string) => setNotice({ tone: 'success', text });

  const openForm = (target: User | null) => {
    setForm(
      target
        ? {
            email: target.email,
            password: '',
            fullName: target.fullName,
            phone: target.phone ?? '',
            role: target.role,
            staffRoleId: target.staffRoleId ?? null,
          }
        : emptyForm,
    );
    setFormError('');
    setNotice(null);
    setDialog({ editing: target });
  };

  const set = <K extends keyof FormState>(key: K, value: FormState[K]) =>
    setForm((f) => ({ ...f, [key]: value }));

  const validate = () => {
    if (form.fullName.trim().length < 2) return t.form.requiredName;
    if (!/^\S+@\S+\.\S+$/.test(form.email.trim())) return t.form.requiredEmail;
    const needsPassword = !editing || form.password.length > 0;
    if (needsPassword && form.password.length < 8) {
      return t.form.requiredPassword;
    }
    return '';
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const invalid = validate();
    if (invalid) {
      setFormError(invalid);
      return;
    }
    const profile = {
      email: form.email.trim(),
      fullName: form.fullName.trim(),
      phone: form.phone.trim(),
    };
    try {
      if (editing) {
        const body: UpdateUserBody = { ...profile };
        if (!editingSelf) {
          body.role = form.role;
          body.staffRoleId = form.staffRoleId;
          if (form.password) body.password = form.password;
        }
        await updateUser({ id: editing.id, body }).unwrap();
        succeed(t.result.updated);
      } else {
        await createUser({
          ...profile,
          password: form.password,
          role: form.role,
          staffRoleId: form.staffRoleId,
        }).unwrap();
        succeed(t.result.created);
      }
      setDialog(null);
    } catch (error) {
      setFormError(apiErrorMessage(error, t.result.error));
    }
  };

  const setActive = async (target: User, isActive: boolean) => {
    setNotice(null);
    try {
      await updateUser({ id: target.id, body: { isActive } }).unwrap();
      succeed(isActive ? t.result.unlocked : t.result.locked);
    } catch (error) {
      fail(error);
    }
  };

  const confirmPending = async () => {
    if (!pending) return;
    const { type, user } = pending;
    if (type === 'lock') {
      await setActive(user, false);
    } else {
      setNotice(null);
      try {
        const res = await deleteUser(user.id).unwrap();
        if (res.data.mode === 'deleted') {
          succeed(t.result.deleted);
          // Xoá dòng cuối của trang thì lùi về trang trước.
          if (users.length === 1 && page > 1) setPage(page - 1);
        } else {
          const { orders, reviews, chatMessages } = res.data.history;
          succeed(
            t.result.deactivated
              .replace('{orders}', String(orders))
              .replace('{reviews}', String(reviews))
              .replace('{chatMessages}', String(chatMessages)),
          );
        }
      } catch (error) {
        fail(error);
      }
    }
    setPending(null);
  };

  const resetPage = (apply: () => void) => {
    apply();
    setPage(1);
  };

  return (
    <div>
      <PageHeader
        title={t.page.title}
        description={t.page.description}
        action={
          <Button onClick={() => openForm(null)}>
            <Plus className="mr-2 h-4 w-4" />
            {t.page.add}
          </Button>
        }
      />

      <p className="mb-4 rounded-xl border border-blue-100 bg-blue-50 px-4 py-3 text-sm text-blue-900">
        {t.page.deleteNote}
      </p>

      {notice &&
        (notice.tone === 'error' ? (
          <ApiErrorAlert className="mb-4" message={notice.text} />
        ) : (
          <p
            role="status"
            className="mb-4 rounded-xl bg-green-50 px-4 py-3 text-sm text-green-800"
          >
            {notice.text}
          </p>
        ))}

      <div className="mb-4 grid gap-3 sm:grid-cols-[1fr_220px_220px]">
        <Input
          aria-label={t.page.searchLabel}
          placeholder={t.page.search}
          value={search}
          onChange={(e) => resetPage(() => setSearch(e.target.value))}
        />
        <Select
          aria-label={t.columns.role}
          value={role}
          onChange={(e) => resetPage(() => setRole(e.target.value))}
        >
          <option value="">{t.page.allRoles}</option>
          {ROLES.map((r) => (
            <option key={r} value={r}>
              {t.roles[r]}
            </option>
          ))}
        </Select>
        <Select
          aria-label={t.columns.status}
          value={status}
          onChange={(e) => resetPage(() => setStatus(e.target.value))}
        >
          <option value="">{t.page.allStatuses}</option>
          <option value="active">{t.page.active}</option>
          <option value="locked">{t.page.locked}</option>
        </Select>
      </div>

      {isError && <ApiErrorAlert className="mb-4" message={t.page.loadError} />}

      <AdminDataTable<User>
        data={users}
        isLoading={isLoading}
        emptyMessage={t.page.empty}
        columns={[
          {
            key: 'fullName',
            header: t.columns.fullName,
            render: (r) => (
              <span className="flex items-center gap-2">
                {r.fullName}
                {r.id === me?.id && <Badge variant="info">{t.page.you}</Badge>}
              </span>
            ),
          },
          { key: 'email', header: t.columns.email },
          { key: 'phone', header: t.columns.phone },
          {
            key: 'role',
            header: t.columns.role,
            render: (r) => (
              <Badge
                className="whitespace-nowrap"
                variant={r.role === 'customer' ? 'neutral' : 'default'}
              >
                {roleLabel(r)}
              </Badge>
            ),
          },
          {
            key: 'isActive',
            header: t.columns.status,
            render: (r) => (
              <Badge
                className="whitespace-nowrap"
                variant={r.isActive ? 'success' : 'danger'}
              >
                {r.isActive ? t.page.active : t.page.locked}
              </Badge>
            ),
          },
          {
            key: 'id',
            header: t.columns.actions,
            render: (r) => {
              const self = r.id === me?.id;
              const blocked = self ? t.actions.selfBlocked : undefined;
              return (
                <div className="flex gap-2 whitespace-nowrap">
                  <Button size="sm" variant="outline" onClick={() => openForm(r)}>
                    {t.actions.edit}
                  </Button>
                  <span title={blocked} className="flex gap-2">
                    <Button
                      size="sm"
                      variant="ghost"
                      disabled={self || updating}
                      onClick={() =>
                        r.isActive
                          ? setPending({ type: 'lock', user: r })
                          : setActive(r, true)
                      }
                    >
                      {r.isActive ? t.actions.lock : t.actions.unlock}
                    </Button>
                    <Button
                      size="sm"
                      variant="ghost"
                      className="text-red-600"
                      disabled={self || deleting}
                      onClick={() => setPending({ type: 'delete', user: r })}
                    >
                      {t.actions.remove}
                    </Button>
                  </span>
                </div>
              );
            },
          },
        ]}
      />

      <div className="mt-4 flex flex-wrap items-center justify-between gap-3 text-sm text-slate-600">
        <span>{t.page.total.replace('{n}', String(total))}</span>
        <div className="flex items-center gap-2">
          <Button
            size="sm"
            variant="outline"
            disabled={page <= 1}
            onClick={() => setPage(page - 1)}
          >
            {t.page.prev}
          </Button>
          <span>
            {t.page.pageOf
              .replace('{page}', String(page))
              .replace('{total}', String(totalPages))}
          </span>
          <Button
            size="sm"
            variant="outline"
            disabled={page >= totalPages}
            onClick={() => setPage(page + 1)}
          >
            {t.page.next}
          </Button>
        </div>
      </div>

      <Dialog open={!!dialog} onOpenChange={(open) => !open && setDialog(null)}>
        <DialogContent className="max-h-[90vh] max-w-2xl overflow-y-auto">
          <DialogHeader>
            <DialogTitle>
              {editing ? t.form.editTitle : t.form.createTitle}
            </DialogTitle>
            <DialogDescription>
              {editingSelf ? t.form.selfHint : t.form.roleHint}
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleSubmit} className="space-y-4" noValidate>
            <FormField label={t.columns.fullName} htmlFor="user-name">
              <Input
                id="user-name"
                value={form.fullName}
                maxLength={255}
                onChange={(e) => set('fullName', e.target.value)}
              />
            </FormField>
            <FormField label={t.columns.email} htmlFor="user-email">
              <Input
                id="user-email"
                type="email"
                value={form.email}
                maxLength={255}
                onChange={(e) => set('email', e.target.value)}
              />
            </FormField>
            <FormField label={t.columns.phone} htmlFor="user-phone">
              <Input
                id="user-phone"
                value={form.phone}
                maxLength={20}
                onChange={(e) => set('phone', e.target.value)}
              />
            </FormField>
            <RolePicker
              role={form.role}
              staffRoleId={form.staffRoleId}
              staffRoles={staffRoles}
              groups={permissionGroups}
              disabled={editingSelf}
              onChange={(role, staffRoleId) =>
                setForm((f) => ({ ...f, role, staffRoleId }))
              }
            />
            {!editingSelf && (
              <p className="text-sm">
                <Link href={ROUTES.admin.roles} className="text-blue-700 underline">
                  Tạo hoặc sửa vai trò và quyền
                </Link>
              </p>
            )}
            {!editingSelf && (
              <FormField
                label={editing ? t.form.newPassword : t.form.password}
                htmlFor="user-password"
                hint={editing ? t.form.newPasswordHint : undefined}
              >
                <Input
                  id="user-password"
                  type="password"
                  autoComplete="new-password"
                  value={form.password}
                  maxLength={72}
                  onChange={(e) => set('password', e.target.value)}
                />
              </FormField>
            )}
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
                {t.form.cancel}
              </Button>
              <Button type="submit" disabled={saving}>
                {saving ? t.form.saving : t.form.save}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <Dialog
        open={!!pending}
        onOpenChange={(open) => !open && setPending(null)}
      >
        <DialogContent>
          <DialogHeader>
            <DialogTitle>
              {(pending?.type === 'delete'
                ? t.confirm.deleteTitle
                : t.confirm.lockTitle
              ).replace('{name}', pending?.user.fullName ?? '')}
            </DialogTitle>
            <DialogDescription>
              {pending?.type === 'delete'
                ? t.confirm.deleteDesc
                : t.confirm.lockDesc}
            </DialogDescription>
          </DialogHeader>
          <DialogFooter>
            <Button variant="outline" onClick={() => setPending(null)}>
              {t.form.cancel}
            </Button>
            <Button
              variant="danger"
              disabled={updating || deleting}
              onClick={confirmPending}
            >
              {updating || deleting
                ? t.confirm.working
                : pending?.type === 'delete'
                  ? t.actions.remove
                  : t.actions.lock}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
