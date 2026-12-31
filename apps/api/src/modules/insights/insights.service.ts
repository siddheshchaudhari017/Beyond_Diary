import { createHash } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { Missing } from '../../adapters/ai/missing.js';
import { LLM } from '../../adapters/ports.js';
import type { LlmPort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import type { Mood } from '../../common/diary-options.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { JobQueue } from '../jobs/job-queue.js';
import { ALL_TIME, rangeOf } from './period.js';
import type { Period, Range } from './period.js';

export const REFRESH_INSIGHT = 'refresh_insight';
export const NARRATIVE = 'summary';

/** 1 is the best day and 0 the hardest, as in the app's four moods. */
const MOOD_LEVEL: Record<Mood, number> = {
  happy: 1,
  excited: 1,
  grateful: 0.75,
  calm: 0.75,
  reflective: 0.5,
  tired: 0.5,
  sad: 0,
  stressed: 0,
  angry: 0,
};

export type Figures = {
  entries: number;
  recordedDays: number;
  productiveDays: number;
  newLearnings: number;
  achievements: number;
};
export type Narrative = { text: string; basedOn: string };

/** Every figure is counted in the database. The AI only describes them. */
@Injectable()
export class InsightsService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(LLM) private readonly llm: LlmPort,
    private readonly queue: JobQueue,
  ) {}

  async insights(userId: string, period: Period) {
    const range = rangeOf(period, await this.today(userId));
    const [{ figures, version }, moods, stored] = await Promise.all([
      this.figures(userId, range),
      this.moods(userId, range),
      this.stored(userId, range),
    ]);
    const outdated = figures.entries > 0 && stored?.basedOn !== version;
    if (outdated && !(this.llm instanceof Missing)) {
      await this.db.transaction().execute((trx) =>
        this.queue.enqueue(trx, {
          type: REFRESH_INSIGHT,
          userId,
          payload: { start: range.start, end: range.end },
          // Looking again does not pay for the same text twice.
          idempotencyKey: `insight:${userId}:${range.start}:${range.end}:${version}`,
        }),
      );
    }
    return {
      period,
      from: range.start,
      to: range.end,
      days: range.days,
      ...figures,
      mood: moodOf(moods.map((point) => point.mood)),
      summary: figures.entries > 0 ? (stored?.text ?? null) : null,
    };
  }

  async mood(userId: string, period: Period | typeof ALL_TIME) {
    const today = await this.today(userId);
    const range =
      period === ALL_TIME
        ? { start: '1900-01-01', end: today }
        : rangeOf(period, today);
    const points = await this.moods(userId, range);
    const summary: Record<string, number> = {};
    for (const { mood } of points) summary[mood] = (summary[mood] ?? 0) + 1;
    return { period, from: range.start, to: range.end, points, summary };
  }

  async figures(
    userId: string,
    range: Pick<Range, 'start' | 'end'>,
  ): Promise<{ figures: Figures; version: string }> {
    const { rows } = await sql<Figures & { changed: string | null }>`
      SELECT count(*)::int AS entries,
        count(DISTINCT e.entry_date)::int AS "recordedDays",
        count(DISTINCT e.entry_date) FILTER (
          WHERE e.category IN ('achievement', 'learning', 'work')
            OR e.is_milestone)::int AS "productiveDays",
        count(*) FILTER (
          WHERE e.category = 'learning'
            OR jsonb_array_length(m.learnings) > 0)::int AS "newLearnings",
        count(*) FILTER (
          WHERE e.category = 'achievement' OR e.is_milestone)::int
          AS achievements,
        max(e.updated_at)::text AS changed
      FROM entries e
      LEFT JOIN memories m ON m.entry_id = e.id AND m.user_id = ${userId}
      WHERE e.user_id = ${userId}
        AND e.entry_date BETWEEN ${range.start} AND ${range.end}`.execute(
      this.db,
    );
    const { changed, ...figures } = rows[0]!;
    const version = createHash('sha256')
      .update(JSON.stringify([figures, changed]))
      .digest('hex')
      .slice(0, 32);
    return { figures, version };
  }

  /** How each day ended. Days without a mood are missing, never guessed. */
  private async moods(userId: string, range: Pick<Range, 'start' | 'end'>) {
    const rows = await this.db
      .selectFrom('entries')
      .distinctOn('entry_date')
      .select(['entry_date as date', 'mood'])
      .where('user_id', '=', userId)
      .where('mood', 'is not', null)
      .where('entry_date', '>=', range.start)
      .where('entry_date', '<=', range.end)
      .orderBy('entry_date')
      .orderBy('created_at', 'desc')
      .execute();
    return rows.map((row) => ({ date: row.date, mood: row.mood as Mood }));
  }

  private async stored(
    userId: string,
    range: Range,
  ): Promise<Narrative | null> {
    const row = await this.db
      .selectFrom('insights')
      .select('content')
      .where('user_id', '=', userId)
      .where('period_start', '=', range.start)
      .where('period_end', '=', range.end)
      .where('insight_type', '=', NARRATIVE)
      .executeTakeFirst();
    return row ? (row.content as Narrative) : null;
  }

  private async today(userId: string): Promise<string> {
    const row = await this.db
      .selectFrom('users')
      .select(sql<string>`(now() AT TIME ZONE timezone)::date`.as('today'))
      .where('id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');
    return row.today;
  }
}

/** The mood of most days, and the average of all. Null without any mood. */
export function moodOf(moods: Mood[]) {
  if (moods.length === 0) return null;
  const counts = new Map<Mood, number>();
  for (const mood of moods) counts.set(mood, (counts.get(mood) ?? 0) + 1);
  const [label] = [...counts].reduce((a, b) => (b[1] > a[1] ? b : a));
  const sum = moods.reduce((total, mood) => total + MOOD_LEVEL[mood], 0);
  return { label, score: Math.round((sum / moods.length) * 100) / 100 };
}
