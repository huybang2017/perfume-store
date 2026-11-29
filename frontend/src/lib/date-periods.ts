/**
 * Calendar periods as inclusive YYYY-MM-DD ranges, in Vietnam time (UTC+7),
 * the same time zone the API uses to interpret them.
 */
export interface DateRange {
  dateFrom: string;
  dateTo: string;
}

export function todayInVietnam(): string {
  return new Date(Date.now() + 7 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

/** month is 1-12; values outside roll over into the neighbouring year */
export function monthRange(year: number, month: number): DateRange {
  return {
    dateFrom: new Date(Date.UTC(year, month - 1, 1)).toISOString().slice(0, 10),
    // day 0 of the next month is the last day of this one
    dateTo: new Date(Date.UTC(year, month, 0)).toISOString().slice(0, 10),
  };
}

export function yearRange(year: number): DateRange {
  return { dateFrom: `${year}-01-01`, dateTo: `${year}-12-31` };
}
