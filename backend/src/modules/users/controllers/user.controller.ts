import { RequirePermission } from '../../../common/decorators/require-permission.decorator';
import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Roles } from '../../../common/decorators/roles.decorator';
import { UserRole } from '../../../common/constants';
import { UserQueryDto } from '../dto/user-query.dto';
import { CreateUserDto } from '../dto/create-user.dto';
import { UpdateUserDto } from '../dto/update-user.dto';
import { CurrentUser } from '../../../common/decorators/current-user.decorator';
import { UserService } from '../services/user.service';
import type { Actor } from '../services/user.service';

@ApiTags('Users')
@ApiBearerAuth()
@Controller('users')
export class UserController {
  constructor(private readonly userService: UserService) {}

  @RequirePermission('customers.view')
  @Get('stats')
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  getStats(@CurrentUser() actor: Actor, @Query('role') role?: string) {
    return this.userService.getStats(actor, role);
  }

  @RequirePermission('customers.view')
  @Get()
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  findAll(@CurrentUser() actor: Actor, @Query() query: UserQueryDto) {
    return this.userService.findAll(actor, query);
  }

  @RequirePermission('customers.view')
  @Get(':id')
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  findOne(@CurrentUser() actor: Actor, @Param('id') id: string) {
    return this.userService.findOne(actor, id);
  }

  @Post()
  @Roles(UserRole.ADMIN)
  create(@Body() dto: CreateUserDto) {
    return this.userService.create(dto);
  }

  @Patch(':id')
  @Roles(UserRole.ADMIN)
  update(
    @CurrentUser() actor: Actor,
    @Param('id') id: string,
    @Body() dto: UpdateUserDto,
  ) {
    return this.userService.update(actor, id, dto);
  }

  @Delete(':id')
  @Roles(UserRole.ADMIN)
  remove(@CurrentUser() actor: Actor, @Param('id') id: string) {
    return this.userService.remove(actor, id);
  }
}
