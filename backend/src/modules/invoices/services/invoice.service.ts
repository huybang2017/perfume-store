import { Injectable } from '@nestjs/common';
import { BusinessException } from '../../../common/exceptions/business.exception';
import {
  paginationMeta,
  successResponse,
} from '../../../common/utils/api-response.util';
import { parseDayRange } from '../../../common/utils/date-range.util';
import { InvoiceQueryDto } from '../dto/invoice-query.dto';
import { InvoiceMapper } from '../mappers/invoice.mapper';
import { InvoiceRepository } from '../repositories/invoice.repository';

const NOT_FOUND = 'Không tìm thấy hóa đơn';

@Injectable()
export class InvoiceService {
  constructor(private readonly invoiceRepository: InvoiceRepository) {}

  async findAll(query: InvoiceQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const { data, total, summary } = await this.invoiceRepository.findAll({
      ...parseDayRange(query.dateFrom, query.dateTo),
      search: query.search,
      status: query.status,
      page,
      limit,
    });
    const meta = { ...paginationMeta(page, limit, total), ...summary };
    return successResponse(
      data.map((invoice) => InvoiceMapper.toResponse(invoice)),
      'Invoices retrieved',
      meta,
    );
  }

  async findOne(id: string) {
    const invoice = await this.invoiceRepository.findById(id);
    if (!invoice) throw new BusinessException(NOT_FOUND, 404);
    return successResponse(InvoiceMapper.toResponse(invoice));
  }

  /** data is null while the order has never been approved */
  async findByOrder(orderId: string) {
    const invoice = await this.invoiceRepository.findByOrderId(orderId);
    return successResponse(invoice ? InvoiceMapper.toResponse(invoice) : null);
  }
}
