import { Module } from '@nestjs/common';
import { CartsModule } from '../carts/carts.module';
import { InvoicesModule } from '../invoices/invoices.module';
import { ProductsModule } from '../products/products.module';
import { VouchersModule } from '../vouchers/vouchers.module';
import { OrderController } from './controllers/order.controller';
import { OrderRepository } from './repositories/order.repository';
import { OrderLifecycleService } from './services/order-lifecycle.service';
import { OrderService } from './services/order.service';

@Module({
  imports: [CartsModule, ProductsModule, VouchersModule, InvoicesModule],
  controllers: [OrderController],
  providers: [OrderService, OrderLifecycleService, OrderRepository],
  exports: [OrderService, OrderLifecycleService, OrderRepository],
})
export class OrdersModule {}
