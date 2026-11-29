import { Invoice } from '../../../database/schema/invoices';

export class InvoiceMapper {
  static toResponse(invoice: Invoice) {
    return {
      ...invoice,
      subtotal: Number(invoice.subtotal),
      discount: Number(invoice.discount),
      shippingFee: Number(invoice.shippingFee),
      total: Number(invoice.total),
    };
  }
}
