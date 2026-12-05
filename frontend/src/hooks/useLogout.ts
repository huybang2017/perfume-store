'use client';

import { useCallback } from 'react';
import { useDispatch } from 'react-redux';
import { logout } from '@/store/slices/authSlice';

const API_URL = process.env.NEXT_PUBLIC_API_URL ?? '/api/v1';

/** Đăng xuất trên trình duyệt và thu hồi refresh token trên server. */
export function useLogout() {
  const dispatch = useDispatch();

  return useCallback(() => {
    const accessToken = localStorage.getItem('accessToken');
    const refreshToken = localStorage.getItem('refreshToken');
    // Gọi fetch trực tiếp, không qua baseApi: khi gặp 401, baseApi sẽ làm mới
    // token rồi lưu lại phiên vừa đăng xuất.
    if (accessToken && refreshToken) {
      void fetch(`${API_URL}/auth/logout`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${accessToken}`,
        },
        body: JSON.stringify({ refreshToken }),
        keepalive: true,
      }).catch(() => undefined);
    }
    dispatch(logout());
  }, [dispatch]);
}
