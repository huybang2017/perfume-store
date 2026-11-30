import { RequirePermission } from '../../../common/decorators/require-permission.decorator';
import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { UserRole } from '../../../common/constants';
import { Roles } from '../../../common/decorators/roles.decorator';
import { InvoiceQueryDto } from '../dto/invoice-query.dto';
import { InvoiceService } from '../services/invoice.service';

@ApiTags('Invoices')
@ApiBearerAuth()
@Controller('invoices')
@Roles(UserRole.ADMIN, UserRole.STAFF)
@RequirePermission('invoices.view')
export class InvoiceController {
  constructor(private readonly invoiceService: InvoiceService) {}

  @Get()
  findAll(@Query() query: InvoiceQueryDto) {
    return this.invoiceService.findAll(query);
  }

  @Get('by-order/:orderId')
  findByOrder(@Param('orderId') orderId: string) {
    return this.invoiceService.findByOrder(orderId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.invoiceService.findOne(id);
  }
}
