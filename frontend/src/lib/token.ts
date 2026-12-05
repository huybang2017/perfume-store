/** `sub` trong JWT. Chỉ để so sánh tài khoản, không xác minh chữ ký. */
export function tokenUserId(token: string | null): string | null {
  if (!token) return null;
  try {
    const payload = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/');
    return (JSON.parse(atob(payload)) as { sub?: string }).sub ?? null;
  } catch {
    return null;
  }
}
