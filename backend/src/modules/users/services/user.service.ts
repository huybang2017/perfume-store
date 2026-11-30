import { Injectable } from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { randomUUID } from 'crypto';
import { BusinessException } from '../../../common/exceptions/business.exception';
import { UserQueryDto } from '../dto/user-query.dto';
import {
  paginationMeta,
  successResponse,
} from '../../../common/utils/api-response.util';
import { UserRole } from '../../../common/constants';
import { ChatGateway } from '../../chat/gateways/chat.gateway';
import type { NewUser, User } from '../../../database/schema/users';
import { CreateUserDto } from '../dto/create-user.dto';
import { UpdateUserDto } from '../dto/update-user.dto';
import { RoleRepository } from '../../roles/role.repository';
import { UserMapper } from '../mappers/user.mapper';
import { UserRepository } from '../repositories/user.repository';

/** Người đang gọi API (JwtStrategy đọc lại từ CSDL ở mỗi request). */
export interface Actor {
  id: string;
  role: User['role'];
}

const NOT_FOUND = 'Không tìm thấy người dùng';
const EMAIL_EXISTS = 'Email đã được sử dụng';

@Injectable()
export class UserService {
  constructor(
    private readonly userRepository: UserRepository,
    private readonly chatGateway: ChatGateway,
    private readonly roles: RoleRepository,
  ) {}

  async getStats(actor: Actor, role?: string) {
    const stats = await this.userRepository.getStats(
      this.isAdmin(actor) ? role : UserRole.CUSTOMER,
    );
    return successResponse(stats, 'Thống kê người dùng');
  }

  async findAll(actor: Actor, query: UserQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    // Nhân viên chỉ được xem dữ liệu khách hàng.
    if (!this.isAdmin(actor)) query.role = UserRole.CUSTOMER;
    const { data, total } = await this.userRepository.findAll(query);
    return successResponse(
      UserMapper.toResponseList(data),
      'Users retrieved',
      paginationMeta(page, limit, total),
    );
  }

  async findOne(actor: Actor, id: string) {
    const user = await this.userRepository.findById(id);
    if (!user || (!this.isAdmin(actor) && user.role !== UserRole.CUSTOMER)) {
      throw new BusinessException(NOT_FOUND, 404);
    }
    return successResponse(UserMapper.toResponse(user));
  }

  async create(dto: CreateUserDto) {
    const existing = await this.userRepository.findByEmailInsensitive(
      dto.email,
    );
    if (existing) throw new BusinessException(EMAIL_EXISTS, 409);

    const role = dto.role ?? UserRole.CUSTOMER;
    if (dto.staffRoleId) await this.assertStaffRole(role, dto.staffRoleId);

    const hashed = await bcrypt.hash(dto.password, 10);
    const user = await this.userRepository.create({
      id: randomUUID(),
      email: dto.email,
      password: hashed,
      fullName: dto.fullName,
      phone: dto.phone || null,
      role,
      staffRoleId: dto.staffRoleId ?? null,
    });
    return successResponse(UserMapper.toResponse(user), 'Đã tạo người dùng');
  }

  async update(actor: Actor, id: string, dto: UpdateUserDto) {
    const patch: Partial<NewUser> = {};
    if (dto.fullName !== undefined) patch.fullName = dto.fullName;
    if (dto.phone !== undefined) patch.phone = dto.phone || null;
    if (dto.avatar !== undefined) patch.avatar = dto.avatar;
    if (dto.role !== undefined) patch.role = dto.role;
    if (dto.isActive !== undefined) patch.isActive = dto.isActive;
    if (dto.password !== undefined) {
      patch.password = await bcrypt.hash(dto.password, 10);
    }
    if (dto.email !== undefined) {
      const owner = await this.userRepository.findByEmailInsensitive(dto.email);
      if (owner && owner.id !== id) {
        throw new BusinessException(EMAIL_EXISTS, 409);
      }
      patch.email = dto.email;
    }

    const { user, sessionsRevoked } = await this.userRepository.withAdminLock(
      async (tx, activeAdminIds) => {
        this.assertActorStillAdmin(actor, activeAdminIds);
        const target = await this.userRepository.findForUpdate(tx, id);
        if (!target) throw new BusinessException(NOT_FOUND, 404);

        const nextRole = patch.role ?? target.role;
        if (dto.staffRoleId) {
          await this.assertStaffRole(nextRole, dto.staffRoleId);
        }
        if (nextRole !== UserRole.STAFF) patch.staffRoleId = null;
        else if (dto.staffRoleId !== undefined) {
          patch.staffRoleId = dto.staffRoleId;
        }

        const roleChanged = !!patch.role && patch.role !== target.role;
        const locking = patch.isActive === false && target.isActive;

        if (id === actor.id) {
          if (roleChanged) {
            throw new BusinessException(
              'Bạn không thể tự đổi vai trò của mình',
            );
          }
          if (patch.isActive === false) {
            throw new BusinessException(
              'Bạn không thể tự khoá tài khoản của mình',
            );
          }
          if (patch.password) {
            throw new BusinessException(
              'Hãy dùng chức năng đổi mật khẩu cho tài khoản của chính bạn',
            );
          }
        }
        if (roleChanged || locking) {
          this.assertNotLastAdmin(id, activeAdminIds);
        }

        if (!Object.keys(patch).length) {
          return { user: target, sessionsRevoked: false };
        }
        const updated = await this.userRepository.updateInTx(tx, id, patch);
        const revoke = roleChanged || locking || !!patch.password;
        if (revoke) await this.userRepository.revokeSessions(tx, id);
        return { user: updated, sessionsRevoked: revoke };
      },
    );

    if (sessionsRevoked) this.chatGateway.disconnectUser(id);
    return successResponse(
      UserMapper.toResponse(user),
      'Đã cập nhật người dùng',
    );
  }

  /**
   * Xoá tài khoản. Tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn chỉ bị vô
   * hiệu hoá để dữ liệu lịch sử không bị mồ côi.
   */
  async remove(actor: Actor, id: string) {
    const result = await this.userRepository.withAdminLock(
      async (tx, activeAdminIds) => {
        this.assertActorStillAdmin(actor, activeAdminIds);
        const target = await this.userRepository.findForUpdate(tx, id);
        if (!target) throw new BusinessException(NOT_FOUND, 404);
        if (id === actor.id) {
          throw new BusinessException(
            'Bạn không thể tự xoá tài khoản của mình',
          );
        }
        this.assertNotLastAdmin(id, activeAdminIds);

        const history = await this.userRepository.countHistory(tx, id);
        if (Object.values(history).some((n) => n > 0)) {
          await this.userRepository.updateInTx(tx, id, { isActive: false });
          await this.userRepository.revokeSessions(tx, id);
          return { mode: 'deactivated' as const, history };
        }
        await this.userRepository.hardDelete(tx, id);
        return { mode: 'deleted' as const, history };
      },
    );

    this.chatGateway.disconnectUser(id);
    return successResponse(
      result,
      result.mode === 'deleted'
        ? 'Đã xoá người dùng'
        : 'Tài khoản có dữ liệu lịch sử nên đã được vô hiệu hoá thay vì xoá',
    );
  }

  private async assertStaffRole(role: string, staffRoleId: string) {
    if (role !== UserRole.STAFF) {
      throw new BusinessException('Chỉ nhân viên mới gán được vai trò này');
    }
    if (!(await this.roles.findById(staffRoleId))) {
      throw new BusinessException('Vai trò không tồn tại');
    }
  }

  private isAdmin(actor: Actor) {
    return actor.role === UserRole.ADMIN;
  }

  private assertActorStillAdmin(actor: Actor, activeAdminIds: string[]) {
    if (!activeAdminIds.includes(actor.id)) {
      throw new BusinessException('Bạn không còn quyền quản trị', 403);
    }
  }

  private assertNotLastAdmin(targetId: string, activeAdminIds: string[]) {
    if (
      activeAdminIds.includes(targetId) &&
      activeAdminIds.every((adminId) => adminId === targetId)
    ) {
      throw new BusinessException(
        'Phải còn ít nhất một quản trị viên đang hoạt động',
      );
    }
  }
}
