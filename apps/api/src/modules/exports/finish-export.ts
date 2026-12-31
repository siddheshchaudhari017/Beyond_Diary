import { Inject, Injectable } from '@nestjs/common';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { writeForActiveUser } from '../jobs/job-handler.js';

type ExportTable = 'biography_exports' | 'data_export_requests';

/** Stores a finished export and removes the user's earlier one. */
@Injectable()
export class FinishExport {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
  ) {}

  async isWaiting(table: ExportTable, userId: string, id: string) {
    const row = await this.db
      .selectFrom(table)
      .select('id')
      .where('id', '=', id)
      .where('user_id', '=', userId)
      .where('status', 'in', ['queued', 'failed'])
      .executeTakeFirst();
    return row !== undefined;
  }

  async store(
    table: ExportTable,
    userId: string,
    id: string,
    file: { extension: string; type: string; body: Uint8Array },
  ): Promise<void> {
    const key = `users/${userId}/exports/${id}.${file.extension}`;
    await this.storage.write(key, file.body, file.type);
    let old: { id: string; object_key: string | null }[];
    try {
      old = await writeForActiveUser(this.db, userId, async (trx) => {
        await trx
          .updateTable(table)
          .set({ status: 'ready', object_key: key })
          .where('id', '=', id)
          .where('user_id', '=', userId)
          .execute();
        return trx
          .updateTable(table)
          .set({ status: 'replaced' })
          .where('user_id', '=', userId)
          .where('id', '!=', id)
          .where('object_key', 'is not', null)
          .returning(['id', 'object_key'])
          .execute();
      });
    } catch (error) {
      // The account may be gone. Its file must not stay behind.
      await this.storage.deletePrefix(key);
      throw error;
    }
    for (const row of old) {
      await this.storage.deletePrefix(row.object_key!);
      await this.db
        .updateTable(table)
        .set({ object_key: null })
        .where('id', '=', row.id)
        .where('user_id', '=', userId)
        .execute();
    }
  }

  async fail(table: ExportTable, userId: string, id: string): Promise<void> {
    await this.db
      .updateTable(table)
      .set({ status: 'failed' })
      .where('id', '=', id)
      .where('user_id', '=', userId)
      .where('status', '=', 'queued')
      .execute();
  }
}
