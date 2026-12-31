import { Inject, Injectable } from '@nestjs/common';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { Periodic } from '../../common/periodic.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

/** Removes deleted accounts for good: their files first, then every row. */
@Injectable()
export class PurgeService extends Periodic {
  protected readonly everyMs = 5 * 60 * 1000;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
  ) {
    super();
  }

  async run(now = new Date()): Promise<void> {
    // Upload links given out before the deletion must have expired, or a file
    // could arrive after the folder was removed.
    const before = new Date(now.getTime() - 2 * this.env.SIGNED_URL_TTL * 1000);
    const users = await this.db
      .selectFrom('users')
      .select('id')
      .where('status', '=', 'deleted')
      .where('deleted_at', '<', before)
      .limit(50)
      .execute();
    for (const { id } of users) {
      await this.storage.deletePrefix(`users/${id}/`);
      await this.db
        .deleteFrom('users')
        .where('id', '=', id)
        .where('status', '=', 'deleted')
        .execute();
    }
    if (users.length > 0) this.logger.log(`${users.length} accounts removed`);
  }
}
