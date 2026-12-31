import { Injectable } from '@nestjs/common';
import type { Transaction } from 'kysely';
import type { DB } from '../../database/schema.generated.js';
import { JobQueue } from '../jobs/job-queue.js';

export const EMBED_MEMORY = 'embed_memory';
export const UPDATE_BIOGRAPHY = 'update_biography';

/** Queues what follows a change in the diary. Saving never waits for it. */
@Injectable()
export class MemoryJobs {
  constructor(private readonly queue: JobQueue) {}

  /** Call in the transaction that changes the entry. */
  async changed(
    trx: Transaction<DB>,
    userId: string,
    change: { entryDate: string; memoryId?: string },
  ): Promise<void> {
    if (change.memoryId) await this.embed(trx, userId, change.memoryId);
    await this.updateBiography(trx, userId, change.entryDate.slice(0, 7));
  }

  // No idempotency key: text changed back to an earlier version must be
  // embedded again. The job itself skips text that is already embedded.
  embed(trx: Transaction<DB>, userId: string, memoryId: string) {
    return this.queue.enqueue(trx, {
      type: EMBED_MEMORY,
      userId,
      payload: { memoryId },
    });
  }

  /** `period` is a month, such as 2026-05. */
  updateBiography(trx: Transaction<DB>, userId: string, period: string) {
    return this.queue.enqueue(trx, {
      type: UPDATE_BIOGRAPHY,
      userId,
      payload: { period },
    });
  }
}
