import {
  Global,
  Inject,
  Logger,
  Module,
  OnApplicationShutdown,
} from '@nestjs/common';
import { Kysely, PostgresDialect } from 'kysely';
import { Pool, TypeOverrides, types } from 'pg';
import { describeError } from '../common/describe-error.js';
import { ENV } from '../config/config.module.js';
import type { Env } from '../config/env.js';
import type { DB } from './schema.generated.js';

export const DATABASE = Symbol('DATABASE');
export type Database = Kysely<DB>;

export function createDatabase(connectionString: string): Database {
  // Calendar dates stay as 'YYYY-MM-DD'. As a JavaScript Date they would shift
  // by a day in some timezones.
  const parsers = new TypeOverrides(types);
  parsers.setTypeParser(types.builtins.DATE, (value) => value);

  const pool = new Pool({
    connectionString,
    types: parsers,
    connectionTimeoutMillis: 3000,
  });
  // Without a listener, a database restart would stop the whole process.
  const logger = new Logger('Database');
  pool.on('error', (error) => logger.error(describeError(error)));
  return new Kysely<DB>({ dialect: new PostgresDialect({ pool }) });
}

@Global()
@Module({
  providers: [
    {
      provide: DATABASE,
      inject: [ENV],
      useFactory: (env: Env) => createDatabase(env.DATABASE_URL),
    },
  ],
  exports: [DATABASE],
})
export class DatabaseModule implements OnApplicationShutdown {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  onApplicationShutdown(): Promise<void> {
    return this.db.destroy();
  }
}
