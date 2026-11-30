import { RequirePermission } from '../../../common/decorators/require-permission.decorator';
import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../../common/decorators/current-user.decorator';
import { Roles } from '../../../common/decorators/roles.decorator';
import { OrderStatus, UserRole } from '../../../common/constants';
import {
  assertPermission,
  roleFor,
} from '../../../common/constants/permissions';
import type { PermissionHolder } from '../../../common/constants/permissions';
import { CreateOrderDto } from '../dto/create-order.dto';
import { CancelOrderDto } from '../dto/cancel-order.dto';
import { OrderQueryDto } from '../dto/order-query.dto';
import { UpdateOrderStatusDto } from '../dto/update-order-status.dto';
import { BulkOrderDto, OrderBulkAction } from '../dto/bulk-order.dto';
import { OrderService } from '../services/order.service';

@ApiTags('Orders')
@ApiBearerAuth()
@Controller('orders')
export class OrderController {
  constructor(private readonly orderService: OrderService) {}

  @RequirePermission('orders.view')
  @Get('stats')
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  getAdminStats() {
    return this.orderService.getAdminStats();
  }

  @Get('my-stats')
  getMyStats(@CurrentUser('id') userId: string) {
    return this.orderService.getMyStats(userId);
  }

  @Get('my-orders')
  findMyOrders(
    @Query() query: OrderQueryDto,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    return this.orderService.findAll(query, userId, roleFor(user, 'orders.view'));
  }

  @Get()
  findAll(
    @Query() query: OrderQueryDto,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    return this.orderService.findAll(query, userId, roleFor(user, 'orders.view'));
  }

  @Patch('bulk')
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  bulkOrders(
    @Body() dto: BulkOrderDto,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    assertPermission(
      user,
      dto.action === OrderBulkAction.CANCEL ? 'orders.cancel' : 'orders.approve',
    );
    return this.orderService.bulkAction(dto, userId);
  }

  @Post('checkout')
  checkout(@CurrentUser('id') userId: string, @Body() dto: CreateOrderDto) {
    return this.orderService.checkout(userId, dto);
  }

  @Get(':id')
  findOne(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    return this.orderService.findOne(id, userId, roleFor(user, 'orders.view'));
  }

  @Patch(':id/status')
  @Roles(UserRole.ADMIN, UserRole.STAFF)
  updateStatus(
    @Param('id') id: string,
    @Body() dto: UpdateOrderStatusDto,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    assertPermission(
      user,
      dto.status === OrderStatus.CANCELLED ? 'orders.cancel' : 'orders.approve',
    );
    return this.orderService.updateStatus(id, dto, userId);
  }

  @Patch(':id/cancel')
  cancel(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
    @Body() dto: CancelOrderDto,
  ) {
    return this.orderService.cancel(id, userId, roleFor(user, 'orders.cancel'), dto);
  }

  @Post(':id/cancel')
  cancelLegacy(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
    @Body() dto?: CancelOrderDto,
  ) {
    return this.orderService.cancel(
      id,
      userId,
      roleFor(user, 'orders.cancel'),
      dto ?? { reason: 'Khách hàng hủy đơn' },
    );
  }

  @Post(':id/reorder')
  reorder(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser() user: PermissionHolder,
  ) {
    return this.orderService.reorder(id, userId, roleFor(user, 'orders.view'));
  }
}
