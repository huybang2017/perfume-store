import { Inject, Injectable } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { and, asc, eq, ne, sql } from 'drizzle-orm';
import { DRIZZLE } from '../../../common/constants';
import { BusinessException } from '../../../common/exceptions/business.exception';
import { successResponse } from '../../../common/utils/api-response.util';
import type { DrizzleDB } from '../../../database';
import {
  inventories,
  inventoryReceipts,
  suppliers,
} from '../../../database/schema/inventory';
import { CreateSupplierDto, UpdateSupplierDto } from '../dto/supplier.dto';

@Injectable()
export class SupplierService {
  constructor(@Inject(DRIZZLE) private readonly db: DrizzleDB) {}

  async findAll() {
    const rows = await this.db
      .select()
      .from(suppliers)
      .orderBy(asc(suppliers.name));
    return successResponse(rows);
  }

  async create(dto: CreateSupplierDto) {
    const name = dto.name.trim();
    await this.assertNameFree(name);
    const [row] = await this.db
      .insert(suppliers)
      .values({ ...dto, name, id: randomUUID() })
      .returning();
    return successResponse(row, 'Đã thêm nhà cung cấp');
  }

  async update(id: string, dto: UpdateSupplierDto) {
    const name = dto.name?.trim();
    if (name) await this.assertNameFree(name, id);
    const [row] = await this.db
      .update(suppliers)
      .set({ ...dto, ...(name && { name }), updatedAt: new Date() })
      .where(eq(suppliers.id, id))
      .returning();
    if (!row) throw new BusinessException('Không tìm thấy nhà cung cấp', 404);
    return successResponse(row, 'Đã cập nhật nhà cung cấp');
  }

  /** Nhà cung cấp đã có hàng nhập chỉ được ngừng, để giữ lịch sử. */
  async remove(id: string) {
    const [[stored], [received]] = await Promise.all([
      this.db
        .select({ id: inventories.variantId })
        .from(inventories)
        .where(eq(inventories.supplierId, id))
        .limit(1),
      this.db
        .select({ id: inventoryReceipts.id })
        .from(inventoryReceipts)
        .where(eq(inventoryReceipts.supplierId, id))
        .limit(1),
    ]);
    if (stored || received) {
      throw new BusinessException(
        'Nhà cung cấp đã có hàng nhập, hãy chuyển sang ngừng hợp tác',
      );
    }
    await this.db.delete(suppliers).where(eq(suppliers.id, id));
    return successResponse(null, 'Đã xoá nhà cung cấp');
  }

  private async assertNameFree(name: string, exceptId?: string) {
    const [row] = await this.db
      .select({ id: suppliers.id })
      .from(suppliers)
      .where(
        and(
          sql`lower(${suppliers.name}) = lower(${name})`,
          exceptId ? ne(suppliers.id, exceptId) : undefined,
        ),
      )
      .limit(1);
    if (row) throw new BusinessException('Tên nhà cung cấp đã tồn tại');
  }
}
