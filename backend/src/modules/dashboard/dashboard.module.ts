import { Module } from '@nestjs/common';
import { DashboardController } from './controllers/dashboard.controller';
import { DashboardService } from './services/dashboard.service';
import { SalesReportService } from './services/sales-report.service';

@Module({
  controllers: [DashboardController],
  providers: [DashboardService, SalesReportService],
})
export class DashboardModule {}
