import { sql } from 'kysely';
import type { Database } from '../database/database.module.js';
import { headline } from '../modules/entries/headline.js';
import type { GamificationService } from '../modules/gamification/gamification.service.js';
import type { MemoryJobs } from '../modules/memories/memory-jobs.js';
import type { DemoEntry } from './demo-diary.js';

type Services = {
  db: Database;
  gamification: GamificationService;
  jobs: MemoryJobs;
};

/** Adds past entries as if each had been saved in the evening of its day. */
export async function fillDiary(
  { db, gamification, jobs }: Services,
  userId: string,
  entries: DemoEntry[],
): Promise<void> {
  const hour = 20;
  await db.transaction().execute(async (trx) => {
    const { timezone } = await trx
      .selectFrom('users')
      .select('timezone')
      .where('id', '=', userId)
      .executeTakeFirstOrThrow();
    const months = new Set<string>();
    for (const [daysAgo, mood, category, text, more = {}] of entries) {
      const { day, at } = await trx
        .selectNoFrom([
          sql<string>`(now() AT TIME ZONE ${timezone})::date - ${daysAgo}::int`.as(
            'day',
          ),
          sql<Date>`((now() AT TIME ZONE ${timezone})::date - ${daysAgo}::int
            + make_interval(hours => ${hour})) AT TIME ZONE ${timezone}`.as(
            'at',
          ),
        ])
        .executeTakeFirstOrThrow();
      const entry = await trx
        .insertInto('entries')
        .values({
          user_id: userId,
          entry_date: day,
          input_type: 'text',
          raw_text: text,
          refined_text: text,
          mood,
          category,
          is_milestone: more.milestone !== undefined,
          is_bookmarked: more.bookmarked ?? false,
          created_at: at,
        })
        .returning('id')
        .executeTakeFirstOrThrow();
      const memory = await trx
        .insertInto('memories')
        .values({
          user_id: userId,
          entry_id: entry.id,
          summary: headline(text),
          emotions: JSON.stringify([mood]),
          learnings: JSON.stringify(more.learnings ?? []),
        })
        .returning('id')
        .executeTakeFirstOrThrow();
      if (more.milestone) {
        await trx
          .insertInto('milestones')
          .values({
            user_id: userId,
            entry_id: entry.id,
            title: more.milestone,
            occurred_on: day,
          })
          .execute();
      }
      await gamification.recordEntry(trx, userId, { today: day, hour });
      await jobs.embed(trx, userId, memory.id);
      months.add(day.slice(0, 7));
    }
    for (const month of months) await jobs.updateBiography(trx, userId, month);
  });
}
