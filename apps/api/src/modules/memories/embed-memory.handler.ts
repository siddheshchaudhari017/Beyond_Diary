import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { z } from 'zod';
import { Missing } from '../../adapters/ai/missing.js';
import { EMBEDDING } from '../../adapters/ports.js';
import type { EmbeddingPort } from '../../adapters/ports.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { writeForActiveUser } from '../jobs/job-handler.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { EMBED_MEMORY } from './memory-jobs.js';
import { documentText, textHash } from './memory-text.js';

const payloadSchema = z.object({ memoryId: z.uuid() });

@Injectable()
export class EmbedMemoryHandler implements JobHandler {
  readonly type = EMBED_MEMORY;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(EMBEDDING) private readonly embedding: EmbeddingPort,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    // The sweeper adds these memories once a key is set.
    if (this.embedding instanceof Missing) return;
    const { memoryId } = payloadSchema.parse(payload);
    const memory = await this.read(this.db, userId, memoryId);
    if (!memory || memory.stored === memory.hash) return;

    const { vectors, model, dimensions } = await this.embedding.embedDocuments([
      memory.text,
    ]);
    await writeForActiveUser(this.db, userId, async (trx) => {
      // The text can change or go away meanwhile. That change has its own job.
      const now = await this.read(trx, userId, memoryId, true);
      if (now?.hash !== memory.hash) return;
      const values = {
        embedding: JSON.stringify(vectors[0]),
        embedding_model: model,
        embedding_dimensions: dimensions,
        source_text_hash: memory.hash,
        embedded_at: sql<Date>`now()`,
      };
      await trx
        .insertInto('memory_embeddings')
        .values({ memory_id: memoryId, user_id: userId, ...values })
        .onConflict((conflict) =>
          conflict.column('memory_id').doUpdateSet(values),
        )
        .execute();
    });
  }

  private async read(
    db: Database,
    userId: string,
    memoryId: string,
    lock = false,
  ) {
    let query = db
      .selectFrom('memories')
      .innerJoin('entries', 'entries.id', 'memories.entry_id')
      .leftJoin(
        'memory_embeddings',
        'memory_embeddings.memory_id',
        'memories.id',
      )
      .select([
        'entries.refined_text',
        'memories.summary',
        'memory_embeddings.source_text_hash as stored',
      ])
      .where('memories.id', '=', memoryId)
      .where('memories.user_id', '=', userId)
      .where('entries.user_id', '=', userId);
    if (lock) query = query.forShare(['memories', 'entries']);
    const row = await query.executeTakeFirst();
    if (!row) return undefined;
    const text = documentText(row.refined_text, row.summary);
    return { text, hash: textHash(text), stored: row.stored };
  }
}
