'use client';

import { useEffect } from 'react';
import { useDispatch } from 'react-redux';
import { useGetProfileQuery } from '@/store/api/authApi';
import { setCredentials, logout } from '@/store/slices/authSlice';
import { useAuth } from '@/hooks/useAuth';
import { tokenUserId } from '@/lib/token';

/** Restores Redux auth state from localStorage + profile API after refresh */
export function AuthHydrator({ children }: { children: React.ReactNode }) {
  const dispatch = useDispatch();
  const { token, user } = useAuth();
  const storedToken =
    typeof window !== 'undefined' ? localStorage.getItem('accessToken') : null;
  const activeToken = token ?? storedToken;

  const { data, isError, isSuccess } = useGetProfileQuery(undefined, {
    skip: !activeToken || !!user,
  });

  // Tab khác đăng xuất hoặc đổi tài khoản: tải lại để dùng đúng phiên hiện tại.
  // Làm mới token của cùng một tài khoản thì giữ nguyên trang.
  useEffect(() => {
    const onStorage = (event: StorageEvent) => {
      // `key === null` là khi tab khác gọi localStorage.clear().
      if (event.key !== null && event.key !== 'accessToken') return;
      if (
        event.key === null ||
        tokenUserId(event.oldValue) !== tokenUserId(event.newValue)
      ) {
        window.location.reload();
      }
    };
    window.addEventListener('storage', onStorage);
    return () => window.removeEventListener('storage', onStorage);
  }, []);

  useEffect(() => {
    if (!activeToken) return;
    if (isSuccess && data?.success && data.data) {
      dispatch(
        setCredentials({
          user: data.data,
          token: activeToken,
        }),
      );
    }
    if (isError) {
      dispatch(logout());
    }
  }, [activeToken, isSuccess, isError, data, dispatch]);

  return <>{children}</>;
}
