import { Inject, Injectable, Logger } from '@nestjs/common';
import { sql } from 'kysely';
import { z } from 'zod';
import { Missing } from '../../adapters/ai/missing.js';
import { LLM } from '../../adapters/ports.js';
import type { LlmPort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { writeForActiveUser } from '../jobs/job-handler.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { UPDATE_BIOGRAPHY } from '../memories/memory-jobs.js';
import { composeChapter, writeChapter } from './chapter-writer.js';
import type { Draft, SourceMemory, Voice } from './chapter-writer.js';
import { firstPlace, lastPlace } from './periods.js';

const payloadSchema = z.object({ period: z.string().regex(/^\d{4}-\d{2}$/) });

type Chapter = {
  id: string;
  sort_order: number;
  user_edited: boolean;
  source_memory_ids: string[];
};
type Month = { memories: SourceMemory[]; chapters: Chapter[] };

/** Writes one month of the book again. Edited chapters are never touched. */
@Injectable()
export class UpdateBiographyHandler implements JobHandler {
  readonly type = UPDATE_BIOGRAPHY;
  private readonly logger = new Logger('Biography');

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(LLM) private readonly llm: LlmPort,
    @Inject(ENV) private readonly env: Env,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    const { period } = payloadSchema.parse(payload);
    const voice = await this.voice(userId);
    // The diary can change while the AI writes. Then the month is read again.
    for (let attempt = 0; attempt < 3; attempt++) {
      const month = await this.read(this.db, userId, period);
      const memories = notInEditedChapters(month);
      const draft = await this.write(voice, month, memories);
      const { problem } = draft;
      const saved = await this.save(userId, period, voice, month, draft.draft);
      if (saved) {
        // The queue tries again, so a passing problem does not stay.
        if (problem) throw problem;
        return;
      }
    }
    throw new AppError('CONFLICT', 'The diary keeps changing');
  }

  /** `draft` is undefined when the present chapter should stay. */
  private async write(
    voice: Voice,
    month: Month,
    memories: SourceMemory[],
  ): Promise<{ draft?: Draft | null; problem?: unknown }> {
    if (memories.length === 0) return { draft: null };
    if (this.llm instanceof Missing) {
      return { draft: composeChapter(voice, memories) };
    }
    let problem: unknown;
    try {
      const draft = await writeChapter(this.llm, voice, memories);
      if (draft) return { draft };
      this.logger.warn('a chapter was rejected as not faithful');
      problem = new AppError('AI_UNAVAILABLE', 'No faithful chapter');
    } catch (error) {
      if (!(error instanceof AppError)) throw error;
      problem = error;
    }
    const present = month.chapters.some((chapter) => !chapter.user_edited);
    return present
      ? { problem }
      : { draft: composeChapter(voice, memories), problem };
  }

  /** False when the diary changed since it was read. */
  private save(
    userId: string,
    period: string,
    voice: Voice,
    before: Month,
    draft: Draft | null | undefined,
  ): Promise<boolean> {
    return writeForActiveUser(this.db, userId, async (trx) => {
      // Holding the book's row also makes other jobs for this user wait.
      const book = await trx
        .insertInto('biographies')
        .values({ user_id: userId, ...voice })
        .onConflict((conflict) =>
          conflict
            .column('user_id')
            .doUpdateSet({ ...voice, updated_at: sql<Date>`now()` }),
        )
        .returning('id')
        .executeTakeFirstOrThrow();
      const now = await this.read(trx, userId, period, true);
      if (JSON.stringify(now) !== JSON.stringify(before)) return false;

      const [mine, ...extra] = now.chapters.filter((c) => !c.user_edited);
      const unneeded = draft === null ? [mine, ...extra] : extra;
      for (const chapter of unneeded) {
        if (draft === undefined || !chapter) continue;
        await trx
          .deleteFrom('chapters')
          .where('id', '=', chapter.id)
          .where('user_id', '=', userId)
          .execute();
      }
      if (draft) {
        const values = {
          ...draft,
          source_memory_ids: JSON.stringify(
            notInEditedChapters(now).map((memory) => memory.id),
          ),
          updated_at: sql<Date>`now()`,
        };
        if (mine) {
          await trx
            .updateTable('chapters')
            .set(values)
            .where('id', '=', mine.id)
            .where('user_id', '=', userId)
            .execute();
        } else {
          const last = now.chapters.at(-1)?.sort_order;
          await trx
            .insertInto('chapters')
            .values({
              biography_id: book.id,
              user_id: userId,
              sort_order: last === undefined ? firstPlace(period) : last + 1,
              ...values,
            })
            .execute();
        }
      }
      await sql`
        UPDATE biographies SET completion_pct = (
          SELECT least(100, 100.0 * count(DISTINCT entry_date)
            / ${this.env.BIOGRAPHY_COMPLETE_DAYS})
          FROM entries WHERE user_id = ${userId})
        WHERE id = ${book.id}`.execute(trx);
      return true;
    });
  }

  private async voice(userId: string): Promise<Voice> {
    const row = await this.db
      .selectFrom('preferences')
      .select(['biography_style', 'language'])
      .where('user_id', '=', userId)
      .executeTakeFirst();
    return {
      style: row?.biography_style ?? 'storytelling',
      language: row?.language ?? 'en',
    };
  }

  private async read(
    db: Database,
    userId: string,
    period: string,
    lock = false,
  ): Promise<Month> {
    const memories = await db
      .selectFrom('memories')
      .innerJoin('entries', 'entries.id', 'memories.entry_id')
      .leftJoin('milestones', (join) =>
        join
          .onRef('milestones.entry_id', '=', 'entries.id')
          .on('milestones.user_id', '=', userId),
      )
      .select([
        'memories.id',
        'entries.entry_date as date',
        'entries.refined_text as text',
        'milestones.title as milestone',
      ])
      .where('memories.user_id', '=', userId)
      .where('entries.user_id', '=', userId)
      .where(sql<string>`to_char(entries.entry_date, 'YYYY-MM')`, '=', period)
      .orderBy('entries.entry_date')
      .orderBy('entries.created_at')
      .orderBy('entries.id')
      .execute();
    let chapters = db
      .selectFrom('chapters')
      .select(['id', 'sort_order', 'user_edited', 'source_memory_ids'])
      .where('user_id', '=', userId)
      .where('sort_order', '>=', firstPlace(period))
      .where('sort_order', '<=', lastPlace(period))
      .orderBy('sort_order');
    if (lock) chapters = chapters.forUpdate();
    return {
      memories,
      chapters: (await chapters.execute()).map((chapter) => ({
        ...chapter,
        source_memory_ids: chapter.source_memory_ids as string[],
      })),
    };
  }
}

/** The user's edited chapters already tell these memories. */
function notInEditedChapters({ memories, chapters }: Month): SourceMemory[] {
  const told = new Set(
    chapters
      .filter((chapter) => chapter.user_edited)
      .flatMap((chapter) => chapter.source_memory_ids),
  );
  return memories.filter((memory) => !told.has(memory.id));
}
