import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { Missing } from '../../adapters/ai/missing.js';
import { EMBEDDING } from '../../adapters/ports.js';
import type { EmbeddingPort } from '../../adapters/ports.js';
import { Periodic } from '../../common/periodic.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { EMBED_MEMORY, MemoryJobs, UPDATE_BIOGRAPHY } from './memory-jobs.js';

const PER_RUN = 200;
/** Work that failed is tried again later, not on every run. */
const REST = sql`interval '6 hours'`;

/** Finds memories that a lost or failed job left behind. */
@Injectable()
export class CatchUpService extends Periodic {
  protected readonly everyMs = 10 * 60 * 1000;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(EMBEDDING) private readonly embedding: EmbeddingPort,
    private readonly jobs: MemoryJobs,
  ) {
    super();
  }

  async run(): Promise<void> {
    const queued = await this.db.transaction().execute(async (trx) => {
      // Two workers would otherwise find and queue the same work.
      await sql`SELECT pg_advisory_xact_lock(hashtext('catch_up'))`.execute(
        trx,
      );
      const memories =
        this.embedding instanceof Missing ? [] : await this.notEmbedded(trx);
      for (const memory of memories) {
        await this.jobs.embed(trx, memory.user_id, memory.id);
      }
      const periods = await this.notInBook(trx);
      for (const { user_id, period } of periods) {
        await this.jobs.updateBiography(trx, user_id, period);
      }
      return memories.length + periods.length;
    });
    if (queued > 0) this.logger.log(`${queued} jobs queued`);
  }

  private async notEmbedded(db: Database) {
    const { rows } = await sql<{ id: string; user_id: string }>`
      SELECT m.id, m.user_id
      FROM memories m
      JOIN users u ON u.id = m.user_id AND u.status = 'active'
      LEFT JOIN memory_embeddings e ON e.memory_id = m.id
      WHERE (e.memory_id IS NULL OR e.embedded_at < m.updated_at)
        AND NOT EXISTS (
          SELECT 1 FROM jobs j
          WHERE j.user_id = m.user_id
            AND j.job_type = ${EMBED_MEMORY}
            AND j.payload->>'memoryId' = m.id::text
            AND (j.status IN ('queued', 'running')
              OR (j.status = 'failed' AND j.updated_at > now() - ${REST}))
        )
      ORDER BY m.created_at DESC
      LIMIT ${PER_RUN}`.execute(db);
    return rows;
  }

  private async notInBook(db: Database) {
    const { rows } = await sql<{ user_id: string; period: string }>`
      SELECT DISTINCT m.user_id, to_char(en.entry_date, 'YYYY-MM') AS period
      FROM memories m
      JOIN entries en ON en.id = m.entry_id
      JOIN users u ON u.id = m.user_id AND u.status = 'active'
      WHERE NOT EXISTS (
          SELECT 1 FROM chapters c
          WHERE c.user_id = m.user_id
            AND c.source_memory_ids @> to_jsonb(m.id::text)
        )
        AND NOT EXISTS (
          SELECT 1 FROM jobs j
          WHERE j.user_id = m.user_id
            AND j.job_type = ${UPDATE_BIOGRAPHY}
            AND j.payload->>'period' = to_char(en.entry_date, 'YYYY-MM')
            AND (j.status IN ('queued', 'running')
              OR (j.status = 'failed' AND j.updated_at > now() - ${REST}))
        )
      LIMIT ${PER_RUN}`.execute(db);
    return rows;
  }
}
