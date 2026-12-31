import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { z } from 'zod';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { isNamed, isSupported } from '../capture/faithfulness.js';
import { MemoryJobs } from '../memories/memory-jobs.js';
import type { EditEntry, ListEntries } from './entries.schemas.js';
import { headline } from './headline.js';

const cursorSchema = z.tuple([z.iso.date(), z.string().max(40), z.uuid()]);

@Injectable()
export class EntriesRepository {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
    private readonly jobs: MemoryJobs,
  ) {}

  /** Newest first. The cursor marks the last entry already shown. */
  async list(userId: string, options: ListEntries) {
    let query = this.db
      .selectFrom('entries')
      .select([
        'id',
        'entry_date',
        'refined_text',
        'category',
        'mood',
        'is_bookmarked',
        'is_milestone',
        'input_type',
        // Text keeps the microseconds, so no entry is skipped or repeated.
        sql<string>`created_at::text`.as('created'),
      ])
      .where('user_id', '=', userId)
      .orderBy('entry_date', 'desc')
      .orderBy('created_at', 'desc')
      .orderBy('id', 'desc')
      .limit(options.limit + 1);
    if (options.bookmarked) query = query.where('is_bookmarked', '=', true);
    if (options.date) query = query.where('entry_date', '=', options.date);
    if (options.cursor) {
      const [date, created, id] = readCursor(options.cursor);
      query = query.where(
        sql<boolean>`(entry_date, created_at, id) < (${date}::date, ${created}::timestamptz, ${id}::uuid)`,
      );
    }
    const rows = await query.execute();
    const page = rows.slice(0, options.limit);
    const last = page.at(-1);
    return {
      items: page.map((row) => ({
        id: row.id,
        entryDate: row.entry_date,
        title: headline(row.refined_text),
        category: row.category,
        mood: row.mood,
        isBookmarked: row.is_bookmarked,
        isMilestone: row.is_milestone,
        inputType: row.input_type,
      })),
      nextCursor:
        rows.length > options.limit && last
          ? Buffer.from(
              JSON.stringify([last.entry_date, last.created, last.id]),
            ).toString('base64url')
          : null,
    };
  }

  async calendar(userId: string, month: string) {
    const first = `${month}-01`;
    const rows = await this.db
      .selectFrom('entries')
      .select([
        'entry_date',
        sql<number>`count(*)::int`.as('count'),
        // The day shows how it ended.
        sql<
          string | null
        >`(array_agg(mood ORDER BY created_at DESC) FILTER (WHERE mood IS NOT NULL))[1]`.as(
          'mood',
        ),
      ])
      .where('user_id', '=', userId)
      .where('entry_date', '>=', first)
      .where(
        'entry_date',
        '<',
        sql<string>`(${first}::date + interval '1 month')::date`,
      )
      .groupBy('entry_date')
      .orderBy('entry_date')
      .execute();
    return {
      month,
      days: rows.map((row) => ({
        date: row.entry_date,
        mood: row.mood,
        entryCount: row.count,
      })),
    };
  }

  async find(userId: string, entryId: string) {
    const entry = await this.db
      .selectFrom('entries')
      .selectAll()
      .where('id', '=', entryId)
      .where('user_id', '=', userId)
      .executeTakeFirst();
    if (!entry) throw new AppError('NOT_FOUND', 'Not found');
    const media = await this.db
      .selectFrom('media_objects')
      .select(['id', 'object_key', 'purpose'])
      .where('entry_id', '=', entryId)
      .where('user_id', '=', userId)
      .where('status', '=', 'ready')
      .orderBy('created_at')
      .orderBy('id')
      .execute();
    const sign = (key: string) =>
      this.storage.signDownload(key, this.env.SIGNED_URL_TTL);
    const audio = media.find((item) => item.purpose === 'entry_audio');
    return {
      id: entry.id,
      entryDate: entry.entry_date,
      createdAt: entry.created_at,
      inputType: entry.input_type,
      title: headline(entry.refined_text),
      rawText: entry.raw_text,
      refinedText: entry.refined_text,
      mood: entry.mood,
      category: entry.category,
      isBookmarked: entry.is_bookmarked,
      isMilestone: entry.is_milestone,
      audioUrl: audio ? await sign(audio.object_key) : null,
      photos: await Promise.all(
        media
          .filter((item) => item.purpose === 'entry_photo')
          .map(async (item) => ({
            id: item.id,
            url: await sign(item.object_key),
          })),
      ),
    };
  }

  edit(userId: string, entryId: string, changes: EditEntry): Promise<void> {
    return this.db.transaction().execute(async (trx) => {
      const before = await trx
        .selectFrom('entries')
        .select(['refined_text', 'entry_date'])
        .where('id', '=', entryId)
        .where('user_id', '=', userId)
        .forUpdate()
        .executeTakeFirst();
      if (!before) throw new AppError('NOT_FOUND', 'Not found');
      await trx
        .updateTable('entries')
        .set({
          refined_text: changes.refinedText,
          mood: changes.mood,
          category: changes.category,
          is_bookmarked: changes.isBookmarked,
          updated_at: new Date(),
        })
        .where('id', '=', entryId)
        .where('user_id', '=', userId)
        .execute();

      const text = changes.refinedText;
      if (text === undefined || text === before.refined_text) return;
      const memory = await trx
        .selectFrom('memories')
        .select(['id', 'events', 'people'])
        .where('entry_id', '=', entryId)
        .where('user_id', '=', userId)
        .executeTakeFirst();
      if (!memory) return;
      const events = (memory.events as string[]).filter((event) =>
        isSupported(event, text),
      );
      const people = (memory.people as string[]).filter((person) =>
        isNamed(person, text),
      );
      await trx
        .updateTable('memories')
        .set({
          summary: headline(text),
          events: JSON.stringify(events),
          people: JSON.stringify(people),
          updated_at: new Date(),
        })
        .where('id', '=', memory.id)
        .where('user_id', '=', userId)
        .execute();
      await this.jobs.changed(trx, userId, {
        entryDate: before.entry_date,
        memoryId: memory.id,
      });
    });
  }

  /** The memory and its search data go with the entry. Earned XP stays. */
  async remove(userId: string, entryId: string): Promise<void> {
    const files = await this.db.transaction().execute(async (trx) => {
      const media = await trx
        .selectFrom('media_objects')
        .select('object_key')
        .where('entry_id', '=', entryId)
        .where('user_id', '=', userId)
        .execute();
      await trx
        .deleteFrom('milestones')
        .where('entry_id', '=', entryId)
        .where('user_id', '=', userId)
        .execute();
      await trx
        .deleteFrom('preview_sessions')
        .where('user_id', '=', userId)
        .where('id', '=', (eb) =>
          eb
            .selectFrom('entries')
            .select('preview_id')
            .where('entries.id', '=', entryId)
            .where('entries.user_id', '=', userId),
        )
        .execute();
      const removed = await trx
        .deleteFrom('entries')
        .where('id', '=', entryId)
        .where('user_id', '=', userId)
        .returning('entry_date')
        .executeTakeFirst();
      if (!removed) throw new AppError('NOT_FOUND', 'Not found');
      // The book must not keep telling what the user removed.
      await this.jobs.changed(trx, userId, { entryDate: removed.entry_date });
      return media.map((item) => item.object_key);
    });
    // If this fails, the rows remain and the cleanup job tries again.
    for (const key of files) {
      await this.storage.deletePrefix(key);
      await this.db
        .deleteFrom('media_objects')
        .where('object_key', '=', key)
        .where('user_id', '=', userId)
        .execute();
    }
  }

  async milestones(userId: string) {
    const rows = await this.db
      .selectFrom('milestones')
      .select(['id', 'title', 'occurred_on', 'entry_id'])
      .where('user_id', '=', userId)
      .orderBy('occurred_on', 'desc')
      .orderBy('created_at', 'desc')
      .execute();
    return {
      items: rows.map((row) => ({
        id: row.id,
        title: row.title,
        occurredOn: row.occurred_on,
        entryId: row.entry_id,
      })),
    };
  }
}

function readCursor(cursor: string): z.infer<typeof cursorSchema> {
  try {
    return cursorSchema.parse(
      JSON.parse(Buffer.from(cursor, 'base64url').toString()),
    );
  } catch {
    throw new AppError('VALIDATION_ERROR', 'Start again from the first page', [
      { field: 'cursor', issue: 'Not valid' },
    ]);
  }
}
