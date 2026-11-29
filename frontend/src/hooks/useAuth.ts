'use client';

import { useSelector } from 'react-redux';
import type { RootState } from '@/store';

export function useAuth() {
  const { user, token } = useSelector((state: RootState) => state.auth);
  const storedToken =
    typeof window !== 'undefined' ? localStorage.getItem('accessToken') : null;
  const accessToken = token ?? storedToken;

  return {
    user,
    token: accessToken,
    isAuthenticated: !!accessToken,
    /** Có khu làm việc nội bộ (quản trị viên hoặc nhân viên). */
    isAdmin: user?.role === 'admin' || user?.role === 'staff',
    /** Chỉ quản trị viên: các thao tác API giới hạn cho `admin`. */
    isSystemAdmin: user?.role === 'admin',
  };
}
