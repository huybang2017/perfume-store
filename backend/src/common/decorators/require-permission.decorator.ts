import { SetMetadata } from '@nestjs/common';
import type { Permission } from '../constants/permissions';

export const PERMISSION_KEY = 'permission';

/** Nhân viên phải được tick quyền này; quản trị viên luôn được phép. */
export const RequirePermission = (permission: Permission) =>
  SetMetadata(PERMISSION_KEY, permission);
