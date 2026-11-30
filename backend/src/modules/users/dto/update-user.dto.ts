import { ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  IsBoolean,
  IsEmail,
  IsEnum,
  IsString,
  MaxLength,
  MinLength,
  ValidateIf,
} from 'class-validator';
import { UserRole } from '../../../common/constants';
import { trimString } from './create-user.dto';

/** Bỏ qua trường không gửi lên; `null` vẫn bị kiểm tra và từ chối. */
const present = (_: object, value: unknown) => value !== undefined;

export class UpdateUserDto {
  @ApiPropertyOptional()
  @ValidateIf(present)
  @Transform(trimString)
  @IsEmail({}, { message: 'Email không hợp lệ' })
  @MaxLength(255, { message: 'Email tối đa 255 ký tự' })
  email?: string;

  @ApiPropertyOptional({ description: 'Đặt lại mật khẩu' })
  @ValidateIf(present)
  @IsString()
  @MinLength(8, { message: 'Mật khẩu tối thiểu 8 ký tự' })
  @MaxLength(72, { message: 'Mật khẩu tối đa 72 ký tự' })
  password?: string;

  @ApiPropertyOptional()
  @ValidateIf(present)
  @Transform(trimString)
  @IsString()
  @MinLength(2, { message: 'Họ tên tối thiểu 2 ký tự' })
  @MaxLength(255, { message: 'Họ tên tối đa 255 ký tự' })
  fullName?: string;

  @ApiPropertyOptional({ description: 'Chuỗi rỗng để xoá số điện thoại' })
  @ValidateIf(present)
  @Transform(trimString)
  @IsString()
  @MaxLength(20, { message: 'Số điện thoại tối đa 20 ký tự' })
  phone?: string;

  @ApiPropertyOptional()
  @ValidateIf(present)
  @IsString()
  @MaxLength(500)
  avatar?: string;

  @ApiPropertyOptional({ enum: UserRole })
  @ValidateIf(present)
  @IsEnum(UserRole, { message: 'Vai trò không hợp lệ' })
  role?: UserRole;

  @ApiPropertyOptional({
    nullable: true,
    description: 'Vai trò nhân viên tự tạo; null = toàn quyền bán hàng',
  })
  @ValidateIf((_, value) => value !== undefined && value !== null)
  @IsString()
  @MaxLength(36)
  staffRoleId?: string | null;

  @ApiPropertyOptional()
  @ValidateIf(present)
  @IsBoolean()
  isActive?: boolean;
}
