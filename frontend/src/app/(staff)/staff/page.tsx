import { redirect } from 'next/navigation';
import { ROUTES } from '@/constants/routes';

export default function StaffIndexPage() {
  redirect(ROUTES.staff.dashboard);
}
