import type { Database } from '../../database/database.module.js';
import type { DB, JsonValue } from '../../database/schema.generated.js';
import type { Transaction } from 'kysely';

export const JOB_HANDLERS = Symbol('JOB_HANDLERS');

export type JobContext = {
  jobId: string;
  userId: string;
  payload: JsonValue;
};

/** Handlers can run twice for one job, so repeating the work must be safe. */
export interface JobHandler {
  readonly type: string;
  run(job: JobContext): Promise<void>;
}

/** Thrown when the account was deleted. The job ends without a retry. */
export class InactiveUserError extends Error {
  override name = 'InactiveUserError';
}

/**
 * Runs a job's database writes only while the account is active. The account
 * cannot be deleted until the writes finish.
 */
export function writeForActiveUser<T>(
  db: Database,
  userId: string,
  write: (trx: Transaction<DB>) => Promise<T>,
): Promise<T> {
  return db.transaction().execute(async (trx) => {
    const user = await trx
      .selectFrom('users')
      .select('id')
      .where('id', '=', userId)
      .where('status', '=', 'active')
      .forShare()
      .executeTakeFirst();
    if (!user) throw new InactiveUserError();
    return write(trx);
  });
}
