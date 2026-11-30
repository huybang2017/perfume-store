import { Injectable, Inject } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { and, asc, desc, eq, inArray, lte, sql, ilike, or } from 'drizzle-orm';
import { DRIZZLE } from '../../../common/constants';
import { createDrizzleClient } from '../../../database';
import { products } from '../../../database/schema/products';
import { productVariants } from '../../../database/schema/product-variants';
import {
  inventories,
  inventoryReceipts,
  suppliers,
} from '../../../database/schema/inventory';
import { variantStock } from '../../products/utils/stock.sql';
import { priceFromMarkup } from '../../products/utils/pricing.util';
import { CreateReceiptDto } from '../dto/create-receipt.dto';
import { BusinessException } from '../../../common/exceptions/business.exception';
import {
  paginationMeta,
  successResponse,
} from '../../../common/utils/api-response.util';
import { VariantRepository } from '../../products/repositories/variant.repository';
import { ProductMapper } from '../../products/mappers/product.mapper';
import { UpdateStockDto } from '../dto/update-stock.dto';
import {
  InventoryQueryDto,
  InventorySortOption,
  InventoryStockFilter,
} from '../dto/inventory-query.dto';

type DrizzleDB = ReturnType<typeof createDrizzleClient>;

const LOW_STOCK_THRESHOLD = 10;

@Injectable()
export class InventoryService {
  constructor(
    @Inject(DRIZZLE) private readonly db: DrizzleDB,
    private readonly variantRepository: VariantRepository,
  ) {}

  async getStats() {
    const [totalRow, lowRow, outRow] = await Promise.all([
      this.db
        .select({
          total: sql<number>`coalesce(sum(${variantStock}), 0)`,
        })
        .from(productVariants)
        .innerJoin(products, eq(productVariants.productId, products.id))
        .where(
          and(eq(productVariants.isActive, true), eq(products.isActive, true)),
        ),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(productVariants)
        .innerJoin(products, eq(productVariants.productId, products.id))
        .where(
          and(
            eq(productVariants.isActive, true),
            eq(products.isActive, true),
            lte(variantStock, LOW_STOCK_THRESHOLD),
            sql`${variantStock} > 0`,
          ),
        ),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(productVariants)
        .innerJoin(products, eq(productVariants.productId, products.id))
        .where(
          and(
            eq(productVariants.isActive, true),
            eq(products.isActive, true),
            eq(variantStock, 0),
          ),
        ),
    ]);

    return successResponse({
      totalStock: Number(totalRow[0]?.total ?? 0),
      lowStockItems: Number(lowRow[0]?.count ?? 0),
      outOfStockItems: Number(outRow[0]?.count ?? 0),
    });
  }

  async getFilterOptions() {
    const options = await this.variantRepository.getShopFilterOptions();
    return successResponse(options, 'Variant filter options');
  }

  async findAll(query: InventoryQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const offset = (page - 1) * limit;
    const search = query.search?.trim();

    const colorIds = query.color
      ? await this.variantRepository.findVariantIdsByOptionValue(
          ['Màu sắc', 'Color', 'Màu'],
          query.color,
        )
      : null;
    const sizeIds = query.size
      ? await this.variantRepository.findVariantIdsByOptionValue(
          ['Size', 'Kích thước', 'Kích cỡ'],
          query.size,
        )
      : null;

    if (colorIds && !colorIds.length) {
      return successResponse(
        [],
        'Inventory list',
        paginationMeta(page, limit, 0),
      );
    }
    if (sizeIds && !sizeIds.length) {
      return successResponse(
        [],
        'Inventory list',
        paginationMeta(page, limit, 0),
      );
    }

    let variantIdFilter: string[] | undefined;
    if (colorIds && sizeIds) {
      const sizeSet = new Set(sizeIds);
      variantIdFilter = colorIds.filter((id) => sizeSet.has(id));
      if (!variantIdFilter.length) {
        return successResponse(
          [],
          'Inventory list',
          paginationMeta(page, limit, 0),
        );
      }
    } else if (colorIds) {
      variantIdFilter = colorIds;
    } else if (sizeIds) {
      variantIdFilter = sizeIds;
    }

    const stockFilter = query.stockFilter ?? InventoryStockFilter.ALL;
    const stockConditions = [
      query.variantStatus === 'active'
        ? eq(productVariants.isActive, true)
        : query.variantStatus === 'inactive'
          ? eq(productVariants.isActive, false)
          : undefined,
      query.productId ? eq(products.id, query.productId) : undefined,
      stockFilter === InventoryStockFilter.LOW
        ? and(
            lte(variantStock, LOW_STOCK_THRESHOLD),
            sql`${variantStock} > 0`,
          )
        : undefined,
      stockFilter === InventoryStockFilter.OUT
        ? eq(variantStock, 0)
        : undefined,
      query.categoryId ? eq(products.categoryId, query.categoryId) : undefined,
      query.brandId ? eq(products.brandId, query.brandId) : undefined,
      search
        ? or(
            ilike(productVariants.sku, `%${search}%`),
            ilike(products.name, `%${search}%`),
            ilike(products.sku, `%${search}%`),
          )
        : undefined,
      variantIdFilter
        ? inArray(productVariants.id, variantIdFilter)
        : undefined,
    ].filter(Boolean);

    const whereClause = stockConditions.length
      ? and(...stockConditions)
      : undefined;

    const sort = query.sort ?? InventorySortOption.STOCK_ASC;
    const orderBy =
      sort === InventorySortOption.STOCK_DESC
        ? desc(variantStock)
        : sort === InventorySortOption.NAME_ASC
          ? asc(products.name)
          : sort === InventorySortOption.NAME_DESC
            ? desc(products.name)
            : asc(variantStock);

    const [rows, countResult] = await Promise.all([
      this.db
        .select({
          product: products,
          variantId: productVariants.id,
          variantSku: productVariants.sku,
          variantStock,
          purchasePrice: inventories.purchasePrice,
          supplierId: inventories.supplierId,
          supplierName: suppliers.name,
          priceMode: productVariants.priceMode,
          markupPercent: productVariants.markupPercent,
          variantPrice: productVariants.price,
          variantComparePrice: productVariants.comparePrice,
          variantImageUrl: productVariants.imageUrl,
          variantIsActive: productVariants.isActive,
          variantUpdatedAt: productVariants.updatedAt,
        })
        .from(productVariants)
        .innerJoin(products, eq(productVariants.productId, products.id))
        .leftJoin(inventories, eq(inventories.variantId, productVariants.id))
        .leftJoin(suppliers, eq(suppliers.id, inventories.supplierId))
        .where(whereClause)
        .orderBy(orderBy, asc(productVariants.id))
        .limit(limit)
        .offset(offset),
      this.db
        .select({ count: sql<number>`count(*)` })
        .from(productVariants)
        .innerJoin(products, eq(productVariants.productId, products.id))
        .where(whereClause),
    ]);

    const variantIds = rows.map((r) => r.variantId);
    const optionsMap =
      await this.variantRepository.getVariantOptionsMap(variantIds);

    const mapped = rows.map((row) => ({
      ...ProductMapper.toResponse(row.product, {
        totalStock: row.variantStock,
      }),
      variantId: row.variantId,
      variantSku: row.variantSku,
      variantStock: row.variantStock,
      purchasePrice:
        row.purchasePrice == null ? null : Number(row.purchasePrice),
      supplierId: row.supplierId,
      supplierName: row.supplierName,
      priceMode: row.priceMode,
      markupPercent:
        row.markupPercent == null ? null : Number(row.markupPercent),
      variantPrice: Number(row.variantPrice),
      variantComparePrice: row.variantComparePrice
        ? Number(row.variantComparePrice)
        : undefined,
      variantOptions: optionsMap[row.variantId] ?? {},
      variantImageUrl: row.variantImageUrl ?? null,
      variantIsActive: row.variantIsActive,
      variantUpdatedAt: row.variantUpdatedAt,
      thumbnailUrl: ProductMapper.resolveThumbnail(
        row.product,
        [
          {
            id: row.variantId,
            sku: row.variantSku,
            price: Number(row.variantPrice),
            comparePrice: row.variantComparePrice
              ? Number(row.variantComparePrice)
              : null,
            stock: row.variantStock,
            weight: null,
            isActive: row.variantIsActive,
            options: optionsMap[row.variantId] ?? {},
            imageUrl: row.variantImageUrl ?? null,
            imageUrls: row.variantImageUrl ? [row.variantImageUrl] : [],
          },
        ],
      ),
    }));

    return successResponse(
      mapped,
      'Inventory list',
      paginationMeta(page, limit, Number(countResult[0]?.count ?? 0)),
    );
  }

  async findLowStock(query: InventoryQueryDto) {
    return this.findAll({
      ...query,
      stockFilter: InventoryStockFilter.LOW,
      limit: query.limit ?? 10,
    });
  }

  /**
   * Nhập hàng từ nhà cung cấp: cộng số lượng, ghi giá mua mới nhất và tính lại
   * giá bán của biến thể đang đặt giá theo phần trăm.
   */
  async receive(dto: CreateReceiptDto, userId: string) {
    const productId = await this.db.transaction(async (tx) => {
      const [variant] = await tx
        .select()
        .from(productVariants)
        .where(eq(productVariants.id, dto.variantId))
        .for('update');
      if (!variant) throw new BusinessException('Không tìm thấy biến thể', 404);

      const [supplier] = await tx
        .select()
        .from(suppliers)
        .where(eq(suppliers.id, dto.supplierId));
      if (!supplier?.isActive) {
        throw new BusinessException('Nhà cung cấp không tồn tại hoặc đã ngừng');
      }

      const latest = {
        supplierId: dto.supplierId,
        purchasePrice: String(dto.purchasePrice),
      };
      await tx
        .insert(inventories)
        .values({
          variantId: dto.variantId,
          quantity: dto.quantity,
          ...latest,
        })
        .onConflictDoUpdate({
          target: inventories.variantId,
          set: {
            quantity: sql`${inventories.quantity} + ${dto.quantity}`,
            updatedAt: new Date(),
            ...latest,
          },
        });
      await tx.insert(inventoryReceipts).values({
        id: randomUUID(),
        variantId: dto.variantId,
        quantity: dto.quantity,
        note: dto.note?.trim() || null,
        createdBy: userId,
        ...latest,
      });

      if (variant.priceMode === 'percent' && variant.markupPercent != null) {
        await tx
          .update(productVariants)
          .set({
            price: String(
              priceFromMarkup(
                dto.purchasePrice,
                Number(variant.markupPercent),
              ),
            ),
          })
          .where(eq(productVariants.id, variant.id));
        await this.variantRepository.syncProductAggregates(
          variant.productId,
          tx,
        );
      }
      return variant.productId;
    });
    return successResponse({ productId }, 'Đã nhập kho');
  }

  async findReceipts(variantId: string) {
    const rows = await this.db
      .select({
        id: inventoryReceipts.id,
        quantity: inventoryReceipts.quantity,
        purchasePrice: inventoryReceipts.purchasePrice,
        note: inventoryReceipts.note,
        createdAt: inventoryReceipts.createdAt,
        supplierName: suppliers.name,
      })
      .from(inventoryReceipts)
      .innerJoin(suppliers, eq(suppliers.id, inventoryReceipts.supplierId))
      .where(eq(inventoryReceipts.variantId, variantId))
      .orderBy(desc(inventoryReceipts.createdAt))
      .limit(50);
    return successResponse(
      rows.map((r) => ({ ...r, purchasePrice: Number(r.purchasePrice) })),
    );
  }

  /** Kiểm kê: đặt lại số lượng thực tế, không đổi giá mua. */
  async adjustQuantity(variantId: string, dto: UpdateStockDto) {
    if (!(await this.variantRepository.findById(variantId))) {
      throw new BusinessException('Không tìm thấy biến thể', 404);
    }
    await this.db
      .insert(inventories)
      .values({ variantId, quantity: dto.quantity })
      .onConflictDoUpdate({
        target: inventories.variantId,
        set: { quantity: dto.quantity, updatedAt: new Date() },
      });
    return successResponse(null, 'Đã cập nhật tồn kho');
  }
}
