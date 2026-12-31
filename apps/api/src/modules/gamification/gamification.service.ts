import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import type { Transaction } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { DB } from '../../database/schema.generated.js';

const EARLY_BEFORE_HOUR = 8;

/** Whole days from one `YYYY-MM-DD` date to another. */
export const daysBetween = (from: string, to: string): number =>
  Math.round((Date.parse(to) - Date.parse(from)) / 86_400_000);

/** A streak stays alive until a whole day has passed without an entry. */
export const currentStreak = (
  streak: number,
  lastEntry: string | null,
  today: string,
): number => (lastEntry && daysBetween(lastEntry, today) <= 1 ? streak : 0);

/** The streak after writing today. */
export function nextStreak(
  streak: number,
  lastEntry: string | null,
  today: string,
): number {
  if (!lastEntry) return 1;
  const gap = daysBetween(lastEntry, today);
  // Zero or less: a second entry today, or a move to an earlier timezone.
  if (gap <= 0) return streak;
  return gap === 1 ? streak + 1 : 1;
}

type Counts = {
  entries: number;
  categories: number;
  streak: number;
  early_entries: number;
};

@Injectable()
export class GamificationService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(ENV) private readonly env: Env,
  ) {}

  /** `xpToNext` is the total XP at which the next level starts. */
  level(xp: number) {
    const level = Math.floor(xp / this.env.XP_PER_LEVEL) + 1;
    return { level, xp, xpToNext: level * this.env.XP_PER_LEVEL };
  }

  /** Call inside the save, after the entry was added. */
  async recordEntry(
    trx: Transaction<DB>,
    userId: string,
    local: { today: string; hour: number },
  ) {
    // The lock makes two saves at the same moment count one after the other.
    const before = await trx
      .selectFrom('gamification')
      .selectAll()
      .where('user_id', '=', userId)
      .forUpdate()
      .executeTakeFirstOrThrow();

    const last = before.last_entry_date;
    const streak = nextStreak(before.streak, last, local.today);
    const xp = before.xp + this.env.XP_PER_ENTRY;
    const { level } = this.level(xp);
    const early = local.hour < EARLY_BEFORE_HOUR ? 1 : 0;
    await trx
      .updateTable('gamification')
      .set({
        streak,
        xp,
        level,
        best_streak: Math.max(before.best_streak, streak),
        early_entries: before.early_entries + early,
        last_entry_date: last && last > local.today ? last : local.today,
        updated_at: new Date(),
      })
      .where('user_id', '=', userId)
      .execute();

    const counts = await this.counts(trx, userId);
    const locked = await trx
      .selectFrom('badges')
      .leftJoin('user_badges', (join) =>
        join
          .onRef('user_badges.badge_id', '=', 'badges.id')
          .on('user_badges.user_id', '=', userId),
      )
      .select(['badges.id', 'badges.code', 'badges.name', 'rule_type', 'goal'])
      .where('user_badges.badge_id', 'is', null)
      .orderBy('goal')
      .execute();
    const earned = locked.filter(
      (badge) => progress(badge.rule_type, counts) >= badge.goal,
    );
    if (earned.length > 0) {
      await trx
        .insertInto('user_badges')
        .values(earned.map(({ id }) => ({ user_id: userId, badge_id: id })))
        .onConflict((conflict) => conflict.doNothing())
        .execute();
    }
    return {
      xp: this.env.XP_PER_ENTRY,
      streak,
      streakGrew: streak > currentStreak(before.streak, last, local.today),
      level,
      levelUp: level > before.level,
      badges: earned.map(({ code, name }) => ({ code, name })),
    };
  }

  async overview(userId: string) {
    const row = await this.db
      .selectFrom('gamification')
      .innerJoin('users', 'users.id', 'gamification.user_id')
      .select([
        'streak',
        'best_streak',
        'xp',
        'last_entry_date',
        sql<string>`(now() AT TIME ZONE users.timezone)::date`.as('today'),
      ])
      .where('users.id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');

    // Monday first.
    const weekday = (new Date(row.today).getUTCDay() + 6) % 7;
    const monday = sql<string>`${row.today}::date - ${weekday}::int`;
    const written = await this.db
      .selectFrom('entries')
      .select('entry_date')
      .distinct()
      .where('user_id', '=', userId)
      .where('entry_date', '>=', monday)
      .execute();
    const week = Array.from({ length: 7 }, (_, day) =>
      written.some(
        (entry) => daysBetween(row.today, entry.entry_date) === day - weekday,
      ),
    );
    return {
      streak: currentStreak(row.streak, row.last_entry_date, row.today),
      bestStreak: row.best_streak,
      ...this.level(row.xp),
      week,
      today: weekday,
    };
  }

  async achievements(userId: string) {
    const [counts, badges] = await Promise.all([
      this.counts(this.db, userId),
      this.db
        .selectFrom('badges')
        .leftJoin('user_badges', (join) =>
          join
            .onRef('user_badges.badge_id', '=', 'badges.id')
            .on('user_badges.user_id', '=', userId),
        )
        .select([
          'code',
          'name',
          'description',
          'rule_type',
          'goal',
          'unlocked_at',
        ])
        .orderBy('goal')
        .orderBy('code')
        .execute(),
    ]);
    return {
      items: badges.map((badge) => ({
        code: badge.code,
        name: badge.name,
        description: badge.description,
        unlocked: badge.unlocked_at !== null,
        // A badge once earned stays complete.
        progress: badge.unlocked_at
          ? badge.goal
          : Math.min(progress(badge.rule_type, counts), badge.goal),
        goal: badge.goal,
      })),
    };
  }

  private async counts(
    db: Database | Transaction<DB>,
    userId: string,
  ): Promise<Counts> {
    const row = await db
      .selectFrom('gamification')
      .select((eb) => [
        'best_streak as streak',
        'early_entries',
        eb
          .selectFrom('entries')
          .select(sql<number>`count(*)::int`.as('count'))
          .where('entries.user_id', '=', userId)
          .as('entries'),
        eb
          .selectFrom('entries')
          .select(sql<number>`count(DISTINCT category)::int`.as('count'))
          .where('entries.user_id', '=', userId)
          .as('categories'),
      ])
      .where('gamification.user_id', '=', userId)
      .executeTakeFirstOrThrow();
    return {
      streak: row.streak,
      early_entries: row.early_entries,
      entries: row.entries ?? 0,
      categories: row.categories ?? 0,
    };
  }
}

const progress = (rule: string, counts: Counts): number =>
  counts[rule as keyof Counts] ?? 0;
