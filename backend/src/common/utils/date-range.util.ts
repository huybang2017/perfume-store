import { BusinessException } from '../exceptions/business.exception';

/**
 * The shop works on Vietnam time (UTC+7, no daylight saving). Timestamp columns
 * hold UTC wall-clock time, so a calendar day picked in the UI has to be turned
 * into UTC instants before it is compared with them.
 */
export const BUSINESS_UTC_OFFSET_HOURS = 7;

const DAY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const DAY_MS = 24 * 60 * 60 * 1000;
const OFFSET_MS = BUSINESS_UTC_OFFSET_HOURS * 60 * 60 * 1000;

function parseDay(day: string): number {
  const utcMidnight = Date.parse(`${day}T00:00:00Z`);
  if (
    !DAY_PATTERN.test(day) ||
    Number.isNaN(utcMidnight) ||
    new Date(utcMidnight).toISOString().slice(0, 10) !== day
  ) {
    throw new BusinessException(
      `Ngày không hợp lệ: "${day}" (định dạng YYYY-MM-DD)`,
    );
  }
  return utcMidnight;
}

export interface DayRange {
  /** inclusive lower bound */
  from?: Date;
  /** exclusive upper bound: start of the day after dateTo */
  toExclusive?: Date;
}

/** Turns inclusive calendar days into a half-open [from, toExclusive) range. */
export function parseDayRange(dateFrom?: string, dateTo?: string): DayRange {
  const from = dateFrom ? parseDay(dateFrom) : undefined;
  const to = dateTo ? parseDay(dateTo) : undefined;
  if (from !== undefined && to !== undefined && from > to) {
    throw new BusinessException(
      'Ngày bắt đầu phải trước hoặc bằng ngày kết thúc',
    );
  }
  return {
    from: from === undefined ? undefined : new Date(from - OFFSET_MS),
    toExclusive:
      to === undefined ? undefined : new Date(to + DAY_MS - OFFSET_MS),
  };
}
