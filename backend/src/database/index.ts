import { drizzle, NodePgDatabase } from 'drizzle-orm/node-postgres';
import { Pool } from 'pg';
import * as schema from './schema';

export type DrizzleDB = NodePgDatabase<typeof schema>;

/** Either the root client or the client of a running transaction */
export type DbExecutor =
  | DrizzleDB
  | Parameters<Parameters<DrizzleDB['transaction']>[0]>[0];

export function createDrizzleClient(databaseUrl: string): DrizzleDB {
  const pool = new Pool({ connectionString: databaseUrl });
  // Không có trình xử lý này, Node dừng cả tiến trình khi PostgreSQL ngắt một
  // kết nối đang rảnh (khởi động lại CSDL, mất mạng). Pool tự mở kết nối mới.
  pool.on('error', (error) => {
    console.error(`PostgreSQL connection lost: ${error.message}`);
  });
  return drizzle(pool, { schema });
}
