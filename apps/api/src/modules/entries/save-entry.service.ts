import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import type { Transaction } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { DB } from '../../database/schema.generated.js';
import type { Extraction } from '../capture/extraction.js';
import { isNamed, isSupported } from '../capture/faithfulness.js';
import { GamificationService } from '../gamification/gamification.service.js';
import { MemoryJobs } from '../memories/memory-jobs.js';
import type { SaveEntry } from './entries.schemas.js';
import { headline } from './headline.js';

@Injectable()
export class SaveEntryService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(ENV) private readonly env: Env,
    private readonly gamification: GamificationService,
    private readonly jobs: MemoryJobs,
  ) {}

  /** Turns a preview into an entry, once. */
  save(userId: string, body: SaveEntry) {
    return this.db.transaction().execute(async (trx) => {
      const user = await trx
        .selectFrom('users')
        .select([
          sql<string>`(now() AT TIME ZONE timezone)::date`.as('today'),
          sql<number>`extract(hour FROM now() AT TIME ZONE timezone)::int`.as(
            'hour',
          ),
        ])
        .where('id', '=', userId)
        .where('status', '=', 'active')
        .forShare()
        .executeTakeFirst();
      if (!user) throw new AppError('NOT_FOUND', 'Not found');

      // The lock makes a second save of the same preview wait, then fail.
      const preview = await trx
        .selectFrom('preview_sessions')
        .selectAll()
        .where('id', '=', body.previewId)
        .where('user_id', '=', userId)
        .forUpdate()
        .executeTakeFirst();
      if (!preview || preview.consumed_at) {
        const saved = await trx
          .selectFrom('entries')
          .select('id')
          .where('preview_id', '=', body.previewId)
          .where('user_id', '=', userId)
          .executeTakeFirst();
        if (saved) throw new AppError('CONFLICT', 'Already saved');
      }
      if (!preview || new Date(preview.expires_at) < new Date()) {
        throw new AppError('NOT_FOUND', 'This preview has expired');
      }

      const refinedText = body.refinedText ?? preview.refined_text;
      const extraction = preview.extraction as unknown as Extraction;
      const milestoneTitle = body.isMilestone
        ? (body.milestoneTitle ??
          preview.milestone_title ??
          headline(refinedText))
        : null;
      const entry = await trx
        .insertInto('entries')
        .values({
          user_id: userId,
          preview_id: preview.id,
          entry_date: user.today,
          input_type: preview.input_type,
          // Always the stored original, never what the app sends.
          raw_text: preview.raw_text,
          refined_text: refinedText,
          language: preview.language,
          mood: body.mood,
          category: body.category,
          is_milestone: body.isMilestone,
          is_bookmarked: body.isBookmarked,
          audio_object_key: preview.audio_object_key,
        })
        .returning(['id', 'entry_date'])
        .executeTakeFirstOrThrow();

      // What the user removed from the text must not return in the biography.
      const edited = refinedText !== preview.refined_text;
      const { id: memoryId } = await trx
        .insertInto('memories')
        .values({
          user_id: userId,
          entry_id: entry.id,
          summary: headline(refinedText),
          events: JSON.stringify(
            edited
              ? extraction.events.filter((e) => isSupported(e, refinedText))
              : extraction.events,
          ),
          people: JSON.stringify(
            edited
              ? extraction.people.filter((p) => isNamed(p, refinedText))
              : extraction.people,
          ),
          emotions: JSON.stringify(extraction.emotions),
          learnings: JSON.stringify(extraction.learnings),
          challenges: JSON.stringify(extraction.challenges),
          prompt_version: preview.prompt_version,
        })
        .returning('id')
        .executeTakeFirstOrThrow();

      if (milestoneTitle) {
        await trx
          .insertInto('milestones')
          .values({
            user_id: userId,
            entry_id: entry.id,
            title: milestoneTitle,
            occurred_on: user.today,
          })
          .execute();
      }
      await this.attachMedia(trx, userId, entry.id, body.photoIds);
      if (preview.audio_object_key) {
        await trx
          .updateTable('media_objects')
          .set({ entry_id: entry.id })
          .where('object_key', '=', preview.audio_object_key)
          .where('user_id', '=', userId)
          .execute();
      }
      await trx
        .updateTable('preview_sessions')
        .set({ consumed_at: new Date() })
        .where('id', '=', preview.id)
        .execute();

      const rewards = await this.gamification.recordEntry(trx, userId, user);
      await this.jobs.changed(trx, userId, {
        entryDate: entry.entry_date,
        memoryId,
      });
      return { entryId: entry.id, rewards };
    });
  }

  private async attachMedia(
    trx: Transaction<DB>,
    userId: string,
    entryId: string,
    photoIds: string[],
  ): Promise<void> {
    if (photoIds.length === 0) return;
    if (photoIds.length > this.env.PHOTOS_PER_ENTRY) {
      throw new AppError('VALIDATION_ERROR', 'Too many photos', [
        { field: 'photoIds', issue: `At most ${this.env.PHOTOS_PER_ENTRY}` },
      ]);
    }
    const attached = await trx
      .updateTable('media_objects')
      .set({ entry_id: entryId })
      .where('id', 'in', photoIds)
      .where('user_id', '=', userId)
      .where('purpose', '=', 'entry_photo')
      .where('status', '=', 'ready')
      .where('entry_id', 'is', null)
      .returning('id')
      .execute();
    if (attached.length !== new Set(photoIds).size) {
      throw new AppError('NOT_FOUND', 'A photo was not found');
    }
  }
}
