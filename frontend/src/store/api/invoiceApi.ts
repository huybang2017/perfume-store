import type { ApiResponse, PaginationMeta } from '@/types/api';
import { baseApi } from './baseApi';

export interface InvoiceItem {
  productId: string;
  variantId: string | null;
  productName: string;
  variantName: string | null;
  sku: string | null;
  quantity: number;
  unitPrice: number;
  totalPrice: number;
}

export type InvoiceStatus = 'issued' | 'void';

export interface Invoice {
  id: string;
  invoiceNumber: string;
  orderId: string;
  orderNumber: string;
  customerName: string | null;
  customerPhone: string | null;
  customerEmail: string | null;
  customerAddress: string | null;
  items: InvoiceItem[];
  subtotal: number;
  discount: number;
  shippingFee: number;
  total: number;
  voucherCode: string | null;
  paymentMethod: string | null;
  paymentStatus: string | null;
  status: InvoiceStatus;
  issuedByName: string | null;
  issuedBy: string | null;
  issuedAt: string;
  voidedAt: string | null;
  voidReason: string | null;
}

export interface InvoiceListMeta extends PaginationMeta {
  issuedCount: number;
  voidCount: number;
  issuedAmount: number;
}

export interface InvoiceListParams {
  page?: number;
  limit?: number;
  search?: string;
  status?: InvoiceStatus;
  dateFrom?: string;
  dateTo?: string;
}

export const invoiceApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getInvoices: builder.query<
      ApiResponse<Invoice[]> & { meta?: InvoiceListMeta },
      InvoiceListParams
    >({
      query: (params) => ({ url: '/invoices', params }),
      providesTags: ['Invoice'],
    }),
    getInvoice: builder.query<ApiResponse<Invoice>, string>({
      query: (id) => `/invoices/${id}`,
      providesTags: ['Invoice'],
    }),
    getInvoiceByOrder: builder.query<ApiResponse<Invoice | null>, string>({
      query: (orderId) => `/invoices/by-order/${orderId}`,
      providesTags: ['Invoice'],
    }),
  }),
});

export const {
  useGetInvoicesQuery,
  useGetInvoiceQuery,
  useGetInvoiceByOrderQuery,
} = invoiceApi;
