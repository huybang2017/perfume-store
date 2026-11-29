import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';
import {
  areaOf,
  canAccessPath,
  homeForRole,
  toStaffPath,
} from '@/lib/role-routes';

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const token = request.cookies.get('accessToken')?.value;
  const role = request.cookies.get('userRole')?.value;

  if (pathname.startsWith('/auth')) {
    if (token) {
      return NextResponse.redirect(new URL(homeForRole(role), request.url));
    }
    return NextResponse.next();
  }

  if (areaOf(pathname)) {
    if (!token) {
      const loginUrl = new URL('/auth/login', request.url);
      loginUrl.searchParams.set('redirect', pathname);
      return NextResponse.redirect(loginUrl);
    }
    if (!canAccessPath(pathname, role)) {
      return NextResponse.redirect(new URL(homeForRole(role), request.url));
    }
    // URL cũ của trang bán hàng: /admin/orders → /staff/orders.
    const staffPath = toStaffPath(pathname);
    if (staffPath) {
      const url = request.nextUrl.clone();
      url.pathname = staffPath;
      return NextResponse.redirect(url);
    }
    return NextResponse.next();
  }

  const needsAuth =
    pathname === '/cart' ||
    pathname === '/checkout' ||
    pathname.startsWith('/orders/');

  if (needsAuth && !token) {
    const loginUrl = new URL('/auth/login', request.url);
    loginUrl.searchParams.set('redirect', pathname);
    return NextResponse.redirect(loginUrl);
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    '/admin/:path*',
    '/staff/:path*',
    '/auth/:path*',
    '/cart',
    '/checkout',
    '/orders/:path*',
  ],
};
