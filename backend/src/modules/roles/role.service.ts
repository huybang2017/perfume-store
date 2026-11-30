import { Injectable } from '@nestjs/common';
import { randomUUID } from 'crypto';
import {
  PERMISSION_GROUPS,
  withRequiredPermissions,
} from '../../common/constants/permissions';
import { BusinessException } from '../../common/exceptions/business.exception';
import { successResponse } from '../../common/utils/api-response.util';
import { SaveRoleDto } from './role.dto';
import { RoleRepository } from './role.repository';

const NOT_FOUND = 'Không tìm thấy vai trò';
const NAME_EXISTS = 'Tên vai trò đã tồn tại';

@Injectable()
export class RoleService {
  constructor(private readonly roles: RoleRepository) {}

  getPermissionCatalog() {
    return successResponse(PERMISSION_GROUPS);
  }

  async findAll() {
    return successResponse(await this.roles.findAll());
  }

  async create(dto: SaveRoleDto) {
    if (await this.roles.nameExists(dto.name)) {
      throw new BusinessException(NAME_EXISTS, 409);
    }
    const role = await this.roles.create({
      id: randomUUID(),
      ...this.toData(dto),
    });
    return successResponse(role, 'Đã tạo vai trò');
  }

  async update(id: string, dto: SaveRoleDto) {
    if (!(await this.roles.findById(id))) {
      throw new BusinessException(NOT_FOUND, 404);
    }
    if (await this.roles.nameExists(dto.name, id)) {
      throw new BusinessException(NAME_EXISTS, 409);
    }
    const role = await this.roles.update(id, this.toData(dto));
    return successResponse(role, 'Đã cập nhật vai trò');
  }

  async remove(id: string) {
    if (!(await this.roles.findById(id))) {
      throw new BusinessException(NOT_FOUND, 404);
    }
    // Nếu gỡ vai trò, nhân viên sẽ trở lại toàn quyền, nên phải chặn.
    const userCount = await this.roles.countUsers(id);
    if (userCount > 0) {
      throw new BusinessException(
        `Vai trò đang được gán cho ${userCount} tài khoản. Hãy đổi vai trò của họ trước khi xoá.`,
        409,
      );
    }
    await this.roles.delete(id);
    return successResponse(null, 'Đã xoá vai trò');
  }

  private toData(dto: SaveRoleDto) {
    return {
      name: dto.name,
      description: dto.description || null,
      permissions: withRequiredPermissions(dto.permissions),
    };
  }
}
