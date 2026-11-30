import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UserRole } from '../../common/constants';
import { Roles } from '../../common/decorators/roles.decorator';
import { SaveRoleDto } from './role.dto';
import { RoleService } from './role.service';

@ApiTags('Roles')
@ApiBearerAuth()
@Controller('roles')
@Roles(UserRole.ADMIN)
export class RoleController {
  constructor(private readonly roleService: RoleService) {}

  @Get('permissions')
  getPermissionCatalog() {
    return this.roleService.getPermissionCatalog();
  }

  @Get()
  findAll() {
    return this.roleService.findAll();
  }

  @Post()
  create(@Body() dto: SaveRoleDto) {
    return this.roleService.create(dto);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: SaveRoleDto) {
    return this.roleService.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.roleService.remove(id);
  }
}
