import {
  LayoutDashboard,
  Package,
  Tags,
  Award,
  Warehouse,
  Truck,
  ShoppingCart,
  CreditCard,
  Users,
  Ticket,
  MessageCircle,
  MessageSquare,
  Settings,
  UserCog,
  Layers,
  ShieldCheck,
  FileText,
  type LucideIcon,
} from 'lucide-react';
import { ROUTES } from '@/constants/routes';
import { viUsers } from '@/lib/i18n/vi.users';
import type { DashboardArea } from '@/lib/role-routes';

export interface SidebarLink {
  href: string;
  label: string;
  icon: LucideIcon;
}

const m = viUsers.menu;

export const SIDEBAR_MENUS: Record<DashboardArea, SidebarLink[]> = {
  admin: [
    { href: ROUTES.admin.dashboard, label: m.dashboard, icon: LayoutDashboard },
    { href: ROUTES.admin.users, label: m.users, icon: UserCog },
    { href: ROUTES.admin.roles, label: m.roles, icon: ShieldCheck },
    { href: ROUTES.admin.settings, label: m.settings, icon: Settings },
  ],
  staff: [
    { href: ROUTES.staff.dashboard, label: m.dashboard, icon: LayoutDashboard },
    { href: ROUTES.staff.products, label: m.products, icon: Package },
    { href: ROUTES.staff.variants, label: m.variants, icon: Layers },
    { href: ROUTES.staff.categories, label: m.categories, icon: Tags },
    { href: ROUTES.staff.brands, label: m.brands, icon: Award },
    { href: ROUTES.staff.inventory, label: m.inventory, icon: Warehouse },
    { href: ROUTES.staff.suppliers, label: m.suppliers, icon: Truck },
    { href: ROUTES.staff.orders, label: m.orders, icon: ShoppingCart },
    // ▼▼ Ô DÀNH CHO TRANG HOÁ ĐƠN — xem app/(staff)/staff/invoices/page.tsx ▼▼
    { href: ROUTES.staff.invoices, label: m.invoices, icon: FileText },
    // ▲▲ HẾT Ô HOÁ ĐƠN ▲▲
    { href: ROUTES.staff.payments, label: m.payments, icon: CreditCard },
    { href: ROUTES.staff.customers, label: m.customers, icon: Users },
    { href: ROUTES.staff.reviews, label: m.reviews, icon: MessageSquare },
    { href: ROUTES.staff.vouchers, label: m.vouchers, icon: Ticket },
    { href: ROUTES.staff.chat, label: m.chat, icon: MessageCircle },
  ],
};
