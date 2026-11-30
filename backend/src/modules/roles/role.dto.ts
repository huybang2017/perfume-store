import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  ArrayNotEmpty,
  IsArray,
  IsIn,
  IsString,
  MaxLength,
  MinLength,
  ValidateIf,
} from 'class-validator';
import { ALL_PERMISSIONS } from '../../common/constants/permissions';
import type { Permission } from '../../common/constants/permissions';
import { trimString } from '../users/dto/create-user.dto';

export class SaveRoleDto {
  @ApiProperty()
  @Transform(trimString)
  @IsString()
  @MinLength(2, { message: 'Tên vai trò tối thiểu 2 ký tự' })
  @MaxLength(100, { message: 'Tên vai trò tối đa 100 ký tự' })
  name: string;

  @ApiPropertyOptional()
  @ValidateIf((_, value) => value !== undefined)
  @Transform(trimString)
  @IsString()
  @MaxLength(500, { message: 'Mô tả tối đa 500 ký tự' })
  description?: string;

  @ApiProperty({ type: [String] })
  @IsArray()
  @ArrayNotEmpty({ message: 'Hãy tick ít nhất một quyền' })
  @IsIn(ALL_PERMISSIONS, { each: true, message: 'Quyền không hợp lệ' })
  permissions: Permission[];
}
