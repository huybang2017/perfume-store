import type { ApiResponse } from '@/types/api';
import { baseApi } from './baseApi';

export interface PermissionGroup {
  group: string;
  items: { key: string; label: string }[];
}

export interface StaffRole {
  id: string;
  name: string;
  description: string | null;
  permissions: string[];
  userCount: number;
}

export interface SaveRoleBody {
  name: string;
  description: string;
  permissions: string[];
}

export const roleApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getPermissionCatalog: builder.query<ApiResponse<PermissionGroup[]>, void>({
      query: () => '/roles/permissions',
    }),
    getRoles: builder.query<ApiResponse<StaffRole[]>, void>({
      query: () => '/roles',
      // 'User' để số tài khoản được cập nhật khi đổi vai trò của người dùng.
      providesTags: ['Role', 'User'],
    }),
    createRole: builder.mutation<ApiResponse<StaffRole>, SaveRoleBody>({
      query: (body) => ({ url: '/roles', method: 'POST', body }),
      invalidatesTags: ['Role'],
    }),
    updateRole: builder.mutation<
      ApiResponse<StaffRole>,
      { id: string; body: SaveRoleBody }
    >({
      query: ({ id, body }) => ({ url: `/roles/${id}`, method: 'PATCH', body }),
      invalidatesTags: ['Role'],
    }),
    deleteRole: builder.mutation<ApiResponse<null>, string>({
      query: (id) => ({ url: `/roles/${id}`, method: 'DELETE' }),
      invalidatesTags: ['Role'],
    }),
  }),
});

export const {
  useGetPermissionCatalogQuery,
  useGetRolesQuery,
  useCreateRoleMutation,
  useUpdateRoleMutation,
  useDeleteRoleMutation,
} = roleApi;
