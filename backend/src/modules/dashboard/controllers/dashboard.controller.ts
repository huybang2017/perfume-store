import { RequirePermission } from '../../../common/decorators/require-permission.decorator';
import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Roles } from '../../../common/decorators/roles.decorator';
import { UserRole } from '../../../common/constants';
import { DashboardService } from '../services/dashboard.service';
import { SalesReportService } from '../services/sales-report.service';

@ApiTags('Dashboard')
@ApiBearerAuth()
@Controller('dashboard')
@Roles(UserRole.ADMIN, UserRole.STAFF)
@RequirePermission('dashboard.view')
export class DashboardController {
  constructor(
    private readonly dashboardService: DashboardService,
    private readonly salesReportService: SalesReportService,
  ) {}

  @Get('sales-report')
  getSalesReport(
    @Query('dateFrom') dateFrom?: string,
    @Query('dateTo') dateTo?: string,
  ) {
    return this.salesReportService.getReport(dateFrom, dateTo);
  }

  @Get('stats')
  getStats() {
    return this.dashboardService.getStats();
  }

  @Get('analytics')
  getAnalytics(@Query('period') period?: string) {
    return this.dashboardService.getAnalytics(period ?? '30d');
  }
}
