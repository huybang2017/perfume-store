/*
 * Ô DÀNH CHO TRANG HOÁ ĐƠN (đang được làm ở nhánh khác, tại
 * app/(admin)/admin/invoices/).
 *
 * Sau khi ghép nhánh, thay TOÀN BỘ file này bằng một dòng:
 *   export { default } from '@/app/(admin)/admin/invoices/page';
 *
 * Nếu có trang con (ví dụ invoices/[id]), thêm file re-export tương ứng dưới
 * app/(staff)/staff/invoices/. Mục menu và chuyển hướng /admin/invoices →
 * /staff/invoices đã có sẵn.
 */
import { PageHeader } from '@/components/common/PageHeader';
import { viUsers } from '@/lib/i18n/vi.users';

export default function StaffInvoicesPage() {
  return (
    <PageHeader
      title={viUsers.invoices.title}
      description={viUsers.invoices.pending}
    />
  );
}
