/** The `message` field of a failed API response, if the server sent one */
export function apiErrorMessage(error: unknown): string | undefined {
  const message = (error as { data?: { message?: unknown } } | undefined)?.data
    ?.message;
  return typeof message === 'string' ? message : undefined;
}
