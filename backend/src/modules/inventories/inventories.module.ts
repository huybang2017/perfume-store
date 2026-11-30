import { Module } from '@nestjs/common';
import { ProductsModule } from '../products/products.module';
import { InventoryController } from './controllers/inventory.controller';
import { SupplierController } from './controllers/supplier.controller';
import { InventoryService } from './services/inventory.service';
import { SupplierService } from './services/supplier.service';

@Module({
  imports: [ProductsModule],
  controllers: [InventoryController, SupplierController],
  providers: [InventoryService, SupplierService],
})
export class InventoriesModule {}
