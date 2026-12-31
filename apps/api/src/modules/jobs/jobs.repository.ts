import { Inject, Injectable } from '@nestjs/common';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

@Injectable()
export class JobsRepository {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  find(userId: string, jobId: string) {
    return this.db
      .selectFrom('jobs')
      .select(['id', 'job_type', 'status', 'last_error'])
      .where('id', '=', jobId)
      .where('user_id', '=', userId)
      .executeTakeFirst();
  }
}
