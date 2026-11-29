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
  return drizzle(pool, { schema });
}
