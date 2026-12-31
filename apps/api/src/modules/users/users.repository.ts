import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

@Injectable()
export class UsersRepository {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  async profile(userId: string) {
    const user = await this.db
      .selectFrom('users')
      .innerJoin('gamification', 'gamification.user_id', 'users.id')
      .select((eb) => [
        'users.id',
        'users.email',
        'users.display_name',
        'users.email_verified_at',
        'users.timezone',
        'users.tagline',
        'gamification.level',
        'gamification.xp',
        'gamification.streak',
        eb
          .selectFrom('entries')
          .select(sql<number>`count(*)::int`.as('count'))
          .whereRef('entries.user_id', '=', 'users.id')
          .as('entries'),
        eb
          .selectFrom('entries')
          .select(sql<number>`count(*)::int`.as('count'))
          .whereRef('entries.user_id', '=', 'users.id')
          .where(
            'entries.entry_date',
            '=',
            sql<string>`(now() AT TIME ZONE users.timezone)::date`,
          )
          .as('entries_today'),
        eb
          .selectFrom('milestones')
          .select(sql<number>`count(*)::int`.as('count'))
          .whereRef('milestones.user_id', '=', 'users.id')
          .as('milestones'),
        eb
          .exists(
            eb
              .selectFrom('subscriptions')
              .select('subscriptions.id')
              .whereRef('subscriptions.user_id', '=', 'users.id')
              .where('subscriptions.status', '=', 'active')
              .where('subscriptions.expires_at', '>', new Date()),
          )
          .as('premium'),
      ])
      .where('users.id', '=', userId)
      .where('users.status', '=', 'active')
      .executeTakeFirst();
    if (!user) throw new AppError('NOT_FOUND', 'Not found');

    return {
      id: user.id,
      email: user.email,
      emailVerified: user.email_verified_at !== null,
      displayName: user.display_name,
      timezone: user.timezone,
      tagline: user.tagline,
      // Photos arrive with media upload in Sprint 6.
      photoUrl: null,
      accountType: user.premium ? 'premium' : 'free',
      stats: {
        entries: user.entries ?? 0,
        entriesToday: user.entries_today ?? 0,
        streak: user.streak,
        milestones: user.milestones ?? 0,
      },
      // The XP needed for each level is not decided yet (D-19).
      gamification: { level: user.level, xp: user.xp, xpToNext: null },
    };
  }

  async update(
    userId: string,
    changes: { displayName?: string; timezone?: string; tagline?: string },
  ): Promise<void> {
    await this.db
      .updateTable('users')
      .set({
        display_name: changes.displayName,
        timezone: changes.timezone,
        tagline: changes.tagline === '' ? null : changes.tagline,
        updated_at: new Date(),
      })
      .where('id', '=', userId)
      .where('status', '=', 'active')
      .execute();
  }
}
