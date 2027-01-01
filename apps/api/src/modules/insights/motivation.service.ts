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
import { currentStreak } from '../gamification/gamification.service.js';
import { JobQueue } from '../jobs/job-queue.js';
import { moodOf } from './insights.service.js';
import { isHard, motivate } from './motivation.js';
import type { DiaryFacts, MotivationReply } from './motivation.js';

export const REFRESH_MOTIVATION = 'refresh_motivation';
export const MOTIVATION = 'motivation';

export type StoredMotivation = MotivationReply & { basedOn: string };

/** How the user's own character greets them on the Home page. */
@Injectable()
export class MotivationService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(LLM) private readonly llm: LlmPort,
    private readonly queue: JobQueue,
  ) {}

  async motivation(userId: string) {
    const [{ facts, version }, stored] = await Promise.all([
      this.facts(userId),
      this.stored(userId),
    ]);
    const counted = motivate(facts);
    // Words about yesterday are not shown today.
    if (stored?.basedOn === version) {
      const { message, feeling, gesture } = stored;
      return {
        ...counted,
        source: 'ai',
        message,
        feeling,
        gesture,
        updating: false,
      };
    }
    const asks = facts.entries > 0 && !(this.llm instanceof Missing);
    if (asks) {
      await this.db.transaction().execute((trx) =>
        this.queue.enqueue(trx, {
          type: REFRESH_MOTIVATION,
          userId,
          payload: {},
          idempotencyKey: `motivation:${userId}:${version}`,
        }),
      );
    }
    // The app looks again in a moment when the AI was asked.
    return { ...counted, source: 'figures', message: null, updating: asks };
  }

  /** The version changes with the diary and with the day. */
  async facts(
    userId: string,
  ): Promise<{ facts: DiaryFacts; version: string; today: string }> {
    const user = await this.db
      .selectFrom('users')
      .innerJoin('gamification', 'gamification.user_id', 'users.id')
      .select([
        'gamification.streak',
        'gamification.last_entry_date',
        sql<string>`(now() AT TIME ZONE users.timezone)::date`.as('today'),
      ])
      .where('users.id', '=', userId)
      .executeTakeFirst();
    if (!user) throw new AppError('NOT_FOUND', 'Not found');
    const { today } = user;
    const [counted, moods] = await Promise.all([
      sql<{
        entries: number;
        entriesToday: number;
        daysSinceLastEntry: number | null;
        newAchievements: number;
        achievements: number;
        changed: string | null;
      }>`
        SELECT count(*)::int AS entries,
          count(*) FILTER (WHERE entry_date = ${today}::date)::int
            AS "entriesToday",
          greatest(${today}::date - max(entry_date), 0)::int
            AS "daysSinceLastEntry",
          count(*) FILTER (
            WHERE (category = 'achievement' OR is_milestone)
              AND entry_date >= ${today}::date - 1)::int AS "newAchievements",
          count(*) FILTER (
            WHERE category = 'achievement' OR is_milestone)::int
            AS achievements,
          max(updated_at)::text AS changed
        FROM entries WHERE user_id = ${userId}`.execute(this.db),
      sql<{ mood: Mood; recent: boolean; today: boolean }>`
        SELECT mood, entry_date > ${today}::date - 7 AS recent,
          entry_date = ${today}::date AS today
        FROM entries
        WHERE user_id = ${userId} AND mood IS NOT NULL
          AND entry_date > ${today}::date - 28
        ORDER BY created_at DESC`.execute(this.db),
    ]);
    const { changed, ...figures } = counted.rows[0]!;
    const score = (recent: boolean) =>
      moodOf(
        moods.rows
          .filter((row) => row.recent === recent)
          .map((row) => row.mood),
      )?.score ?? null;
    const newest = moods.rows.find((row) => row.today);
    const facts: DiaryFacts = {
      ...figures,
      streak: currentStreak(user.streak, user.last_entry_date, today),
      recentMood: score(true),
      earlierMood: score(false),
      hardToday: isHard(newest && moodOf([newest.mood])?.score),
    };
    const version = createHash('sha256')
      .update(JSON.stringify([facts, changed, today]))
      .digest('hex')
      .slice(0, 32);
    return { facts, version, today };
  }

  private async stored(userId: string): Promise<StoredMotivation | null> {
    const row = await this.db
      .selectFrom('insights')
      .select('content')
      .where('user_id', '=', userId)
      .where('insight_type', '=', MOTIVATION)
      .orderBy('period_end', 'desc')
      .limit(1)
      .executeTakeFirst();
    return row ? (row.content as StoredMotivation) : null;
  }
}
