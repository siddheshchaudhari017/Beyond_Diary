import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { BillingService } from '../billing/billing.service.js';
import { avatarSchema, needsPremium } from './avatar-catalogue.js';
import type { Avatar } from './avatar-catalogue.js';
import {
  currentStreak,
  GamificationService,
} from '../gamification/gamification.service.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

@Injectable()
export class UsersRepository {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
    private readonly gamification: GamificationService,
    private readonly billing: BillingService,
  ) {}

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
        'users.photo_object_key',
        'users.avatar',
        'users.setup_completed_at',
        'gamification.last_entry_date',
        sql<string>`(now() AT TIME ZONE users.timezone)::date`.as('today'),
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
      photoUrl: user.photo_object_key
        ? await this.storage.signDownload(
            user.photo_object_key,
            this.env.SIGNED_URL_TTL,
          )
        : null,
      avatar: storedAvatar(user.avatar),
      setupDone: user.setup_completed_at !== null,
      accountType:
        user.premium || this.env.FREE_PREMIUM === 'on' ? 'premium' : 'free',
      stats: {
        entries: user.entries ?? 0,
        entriesToday: user.entries_today ?? 0,
        streak: currentStreak(user.streak, user.last_entry_date, user.today),
        milestones: user.milestones ?? 0,
      },
      gamification: this.gamification.level(user.xp),
    };
  }

  async update(
    userId: string,
    changes: {
      displayName?: string;
      timezone?: string;
      tagline?: string;
      photoMediaId?: string | null;
      avatar?: Avatar | null;
      setupDone?: true;
    },
  ): Promise<void> {
    let photo: string | null | undefined;
    if (changes.photoMediaId) {
      const media = await this.db
        .selectFrom('media_objects')
        .select('object_key')
        .where('id', '=', changes.photoMediaId)
        .where('user_id', '=', userId)
        .where('purpose', '=', 'profile_photo')
        .where('status', '=', 'ready')
        .executeTakeFirst();
      if (!media) throw new AppError('NOT_FOUND', 'Not found');
      photo = media.object_key;
    } else {
      photo = changes.photoMediaId;
    }
    if (changes.avatar) await this.checkAvatar(userId, changes.avatar);
    // The cleanup job removes the photo that this replaces.
    await this.db
      .updateTable('users')
      .set({
        display_name: changes.displayName,
        timezone: changes.timezone,
        tagline: changes.tagline === '' ? null : changes.tagline,
        photo_object_key: photo,
        avatar: changes.avatar && JSON.stringify(changes.avatar),
        setup_completed_at: changes.setupDone && new Date(),
        updated_at: new Date(),
      })
      .where('id', '=', userId)
      .where('status', '=', 'active')
      .execute();
  }

  private async checkAvatar(userId: string, next: Avatar): Promise<void> {
    const user = await this.db
      .selectFrom('users')
      .select('avatar')
      .where('id', '=', userId)
      .where('status', '=', 'active')
      .executeTakeFirst();
    if (needsPremium(next, storedAvatar(user?.avatar))) {
      await this.billing.requirePremium(userId);
    }
  }
}

/** Null when nothing is stored, or when a part no longer exists. */
const storedAvatar = (value: unknown): Avatar | null =>
  avatarSchema.safeParse(value).data ?? null;
