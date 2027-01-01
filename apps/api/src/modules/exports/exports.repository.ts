import { Inject, Injectable } from '@nestjs/common';
import type { Transaction } from 'kysely';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { DB } from '../../database/schema.generated.js';
import { JobQueue } from '../jobs/job-queue.js';
import { characterKey } from './character.js';

export const EXPORT_BOOK = 'export_biography_pdf';
export const EXPORT_DATA = 'export_data';

type ExportTable = 'biography_exports' | 'data_export_requests';

@Injectable()
export class ExportsRepository {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
    private readonly queue: JobQueue,
  ) {}

  requestBook(userId: string, character: Uint8Array | null = null) {
    return this.request(
      userId,
      'biography_exports',
      EXPORT_BOOK,
      (trx) =>
        trx
          .insertInto('biography_exports')
          .values({ user_id: userId, format: 'pdf' })
          .returning('id')
          .executeTakeFirstOrThrow()
          .then((row) => row.id),
      // Ready before the job can start.
      async () => {
        const key = characterKey(userId);
        if (character) await this.storage.write(key, character, 'image/png');
        else await this.storage.deletePrefix(key);
      },
    );
  }

  requestData(userId: string) {
    return this.request(userId, 'data_export_requests', EXPORT_DATA, (trx) =>
      trx
        .insertInto('data_export_requests')
        .values({ user_id: userId })
        .returning('id')
        .executeTakeFirstOrThrow()
        .then((row) => row.id),
    );
  }

  /** Asking again while one is being made returns that one. */
  private request(
    userId: string,
    table: ExportTable,
    type: string,
    insert: (trx: Transaction<DB>) => Promise<string>,
    prepare?: () => Promise<void>,
  ) {
    return this.db.transaction().execute(async (trx) => {
      await trx
        .selectFrom('users')
        .select('id')
        .where('id', '=', userId)
        .forUpdate()
        .execute();
      const waiting = await trx
        .selectFrom(table)
        .select('id')
        .where('user_id', '=', userId)
        .where('status', '=', 'queued')
        .executeTakeFirst();
      if (!waiting) await prepare?.();
      const id = waiting?.id ?? (await insert(trx));
      const jobId = await this.queue.enqueue(trx, {
        type,
        userId,
        payload: { exportId: id },
        idempotencyKey: `${type}:${id}`,
      });
      return { exportId: id, jobId };
    });
  }

  async status(userId: string, table: ExportTable, id: string) {
    const row = await this.db
      .selectFrom(table)
      .select(['id', 'status', 'object_key', 'created_at'])
      .where('id', '=', id)
      .where('user_id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');
    const ready = row.status === 'ready' && row.object_key !== null;
    return {
      exportId: row.id,
      status: row.status,
      createdAt: row.created_at,
      downloadUrl: ready
        ? await this.storage.signDownload(
            row.object_key!,
            this.env.SIGNED_URL_TTL,
          )
        : null,
      expiresIn: ready ? this.env.SIGNED_URL_TTL : null,
    };
  }
}
