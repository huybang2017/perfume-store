import { RequirePermission } from '../../../common/decorators/require-permission.decorator';
import { Body, Controller, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Roles } from '../../../common/decorators/roles.decorator';
import { UserRole } from '../../../common/constants';
import { InventoryQueryDto } from '../dto/inventory-query.dto';
import { CurrentUser } from '../../../common/decorators/current-user.decorator';
import { CreateReceiptDto } from '../dto/create-receipt.dto';
import { UpdateStockDto } from '../dto/update-stock.dto';
import { InventoryService } from '../services/inventory.service';

@ApiTags('Inventory')
@ApiBearerAuth()
@Controller('inventory')
@Roles(UserRole.ADMIN, UserRole.STAFF)
@RequirePermission('inventory.manage')
export class InventoryController {
  constructor(private readonly inventoryService: InventoryService) {}

  @Get('stats')
  getStats() {
    return this.inventoryService.getStats();
  }

  @Get('filter-options')
  getFilterOptions() {
    return this.inventoryService.getFilterOptions();
  }

  @Get('low-stock')
  findLowStock(@Query() query: InventoryQueryDto) {
    return this.inventoryService.findLowStock(query);
  }

  @Get()
  findAll(@Query() query: InventoryQueryDto) {
    return this.inventoryService.findAll(query);
  }

  @Post('receipts')
  receive(@Body() dto: CreateReceiptDto, @CurrentUser('id') userId: string) {
    return this.inventoryService.receive(dto, userId);
  }

  @Get(':variantId/receipts')
  findReceipts(@Param('variantId') variantId: string) {
    return this.inventoryService.findReceipts(variantId);
  }

  @Patch(':variantId/quantity')
  adjustQuantity(
    @Param('variantId') variantId: string,
    @Body() dto: UpdateStockDto,
  ) {
    return this.inventoryService.adjustQuantity(variantId, dto);
  }
}
