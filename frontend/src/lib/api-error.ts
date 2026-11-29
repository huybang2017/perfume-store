/** Lấy `message` từ phản hồi lỗi của API (`{ success: false, message }`). */
export function apiErrorMessage(error: unknown, fallback: string): string {
  const message = (error as { data?: { message?: unknown } } | undefined)?.data
    ?.message;
  return typeof message === 'string' && message ? message : fallback;
}
