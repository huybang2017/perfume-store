import type { ApiResponse } from '@/types/api';
import type { DateRange } from '@/lib/date-periods';
import { baseApi } from './baseApi';

export interface SalesReport extends DateRange {
  groupBy: 'day' | 'month';
  summary: {
    totalOrders: number;
    pendingOrders: number;
    approvedOrders: number;
    cancelledOrders: number;
    revenue: number;
    paidRevenue: number;
    averageOrderValue: number;
  };
  /** one entry per day or month of the whole range, zeros included */
  series: { period: string; orders: number; revenue: number }[];
  bestSellers: {
    productId: string;
    productName: string;
    quantity: number;
    amount: number;
  }[];
}

export const salesReportApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getSalesReport: builder.query<ApiResponse<SalesReport>, DateRange>({
      query: (params) => ({ url: '/dashboard/sales-report', params }),
      providesTags: ['Dashboard'],
    }),
  }),
});

export const { useGetSalesReportQuery } = salesReportApi;
