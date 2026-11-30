import type { ApiResponse, Product } from '@/types/api';
import { baseApi } from './baseApi';

export interface InventoryItem extends Product {
  variantId?: string;
  variantSku?: string;
  variantStock?: number;
  variantPrice?: number;
  variantComparePrice?: number;
  variantOptions?: Record<string, string>;
  variantImageUrl?: string | null;
  variantIsActive?: boolean;
  variantUpdatedAt?: string;
  purchasePrice?: number | null;
  supplierId?: string | null;
  supplierName?: string | null;
  priceMode?: 'manual' | 'percent';
  markupPercent?: number | null;
}

export interface StockReceipt {
  id: string;
  quantity: number;
  purchasePrice: number;
  note?: string | null;
  createdAt: string;
  supplierName: string;
}

export interface InventoryListParams {
  page?: number;
  limit?: number;
  search?: string;
  stockFilter?: 'all' | 'low' | 'out';
  categoryId?: string;
  brandId?: string;
  color?: string;
  size?: string;
  productId?: string;
  variantStatus?: 'active' | 'inactive';
  sort?: 'stock_asc' | 'stock_desc' | 'name_asc' | 'name_desc';
}

export interface InventoryFilterOptions {
  colors: string[];
  sizes: string[];
}

export interface InventoryStats {
  totalStock: number;
  lowStockItems: number;
  outOfStockItems: number;
}

export const inventoryApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getInventoryStats: builder.query<ApiResponse<InventoryStats>, void>({
      query: () => '/inventory/stats',
      providesTags: ['Product'],
    }),
    getInventoryFilterOptions: builder.query<
      ApiResponse<InventoryFilterOptions>,
      void
    >({
      query: () => '/inventory/filter-options',
    }),
    getInventory: builder.query<ApiResponse<InventoryItem[]>, InventoryListParams>({
      query: (params) => ({ url: '/inventory', params }),
      providesTags: ['Product'],
    }),
    getLowStock: builder.query<ApiResponse<InventoryItem[]>, InventoryListParams | void>({
      query: (params) => ({ url: '/inventory/low-stock', params: params ?? {} }),
      providesTags: ['Product'],
    }),
    getReceipts: builder.query<ApiResponse<StockReceipt[]>, string>({
      query: (variantId) => `/inventory/${variantId}/receipts`,
      providesTags: ['Product'],
    }),
    receiveStock: builder.mutation<
      ApiResponse<{ productId: string }>,
      {
        variantId: string;
        supplierId: string;
        quantity: number;
        purchasePrice: number;
        note?: string;
      }
    >({
      query: (body) => ({ url: '/inventory/receipts', method: 'POST', body }),
      invalidatesTags: ['Product'],
    }),
    adjustQuantity: builder.mutation<
      ApiResponse<null>,
      { variantId: string; quantity: number }
    >({
      query: ({ variantId, quantity }) => ({
        url: `/inventory/${variantId}/quantity`,
        method: 'PATCH',
        body: { quantity },
      }),
      invalidatesTags: ['Product'],
    }),
  }),
});

export const {
  useGetInventoryStatsQuery,
  useGetInventoryFilterOptionsQuery,
  useGetInventoryQuery,
  useGetLowStockQuery,
  useGetReceiptsQuery,
  useReceiveStockMutation,
  useAdjustQuantityMutation,
} = inventoryApi;
