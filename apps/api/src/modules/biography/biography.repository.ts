import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { MemoryJobs, UPDATE_BIOGRAPHY } from '../memories/memory-jobs.js';
import { periodOf } from './periods.js';

const PHOTOS = 3;

@Injectable()
export class BiographyRepository {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
    private readonly jobs: MemoryJobs,
  ) {}

  async overview(userId: string) {
    const { rows } = await sql<{
      chapters: number;
      pages: number;
      completion: number | null;
      updating: boolean;
    }>`
      SELECT count(*)::int AS chapters,
        coalesce(sum(greatest(1, ceil(
          array_length(regexp_split_to_array(trim(content), '\\s+'), 1)
            / ${this.env.BOOK_WORDS_PER_PAGE}::numeric))), 0)::int AS pages,
        (SELECT round(completion_pct)::int FROM biographies
          WHERE user_id = ${userId}) AS completion,
        EXISTS (SELECT 1 FROM jobs WHERE user_id = ${userId}
          AND job_type = ${UPDATE_BIOGRAPHY}
          AND status IN ('queued', 'running')) AS updating
      FROM chapters WHERE user_id = ${userId}`.execute(this.db);
    const [row] = rows;
    return {
      chapters: row!.chapters,
      pages: row!.pages,
      completionPct: row!.completion ?? 0,
      updating: row!.updating,
    };
  }

  async chapters(userId: string) {
    const rows = await this.db
      .selectFrom('chapters')
      .select(['id', 'title', 'sort_order', 'user_edited', 'updated_at'])
      .where('user_id', '=', userId)
      .orderBy('sort_order')
      .execute();
    return {
      items: rows.map((row, index) => ({
        id: row.id,
        number: index + 1,
        title: row.title,
        sortOrder: row.sort_order,
        period: periodOf(row.sort_order),
        userEdited: row.user_edited,
        updatedAt: row.updated_at,
      })),
    };
  }

  async chapter(userId: string, chapterId: string) {
    const row = await this.db
      .selectFrom('chapters')
      .selectAll()
      .where('id', '=', chapterId)
      .where('user_id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');
    const sources = row.source_memory_ids as string[];
    const photos = sources.length
      ? await this.db
          .selectFrom('media_objects')
          .innerJoin('memories', 'memories.entry_id', 'media_objects.entry_id')
          .select(['media_objects.id', 'media_objects.object_key'])
          .where('memories.id', 'in', sources)
          .where('memories.user_id', '=', userId)
          .where('media_objects.user_id', '=', userId)
          .where('media_objects.purpose', '=', 'entry_photo')
          .where('media_objects.status', '=', 'ready')
          .orderBy('media_objects.created_at')
          .limit(PHOTOS)
          .execute()
      : [];
    return {
      id: row.id,
      title: row.title,
      content: row.content,
      period: periodOf(row.sort_order),
      sortOrder: row.sort_order,
      userEdited: row.user_edited,
      sourceMemoryIds: sources,
      updatedAt: row.updated_at,
      photos: await Promise.all(
        photos.map(async (photo) => ({
          id: photo.id,
          url: await this.storage.signDownload(
            photo.object_key,
            this.env.SIGNED_URL_TTL,
          ),
        })),
      ),
    };
  }

  /** From now on the chapter is the user's own and stays as it is. */
  async edit(
    userId: string,
    chapterId: string,
    changes: { title?: string; content?: string },
  ): Promise<void> {
    const { numUpdatedRows } = await this.db
      .updateTable('chapters')
      .set({ ...changes, user_edited: true, updated_at: new Date() })
      .where('id', '=', chapterId)
      .where('user_id', '=', userId)
      .executeTakeFirstOrThrow();
    if (numUpdatedRows === 0n) throw new AppError('NOT_FOUND', 'Not found');
  }

  /**
   * One chapter is written again even when the user edited it: the app has
   * asked first. For the whole book, edited chapters stay unless
   * `includeEdited` is set. The old text stays until the new one is ready.
   */
  regenerate(
    userId: string,
    options: { chapterId: string | null; includeEdited: boolean },
  ): Promise<{ queued: number }> {
    return this.db.transaction().execute(async (trx) => {
      let chosen = trx
        .selectFrom('chapters')
        .select(['id', 'sort_order', 'user_edited'])
        .where('user_id', '=', userId)
        .forUpdate();
      if (options.chapterId)
        chosen = chosen.where('id', '=', options.chapterId);
      const chapters = await chosen.execute();
      if (options.chapterId && chapters.length === 0) {
        throw new AppError('NOT_FOUND', 'Not found');
      }
      const overwrite = options.chapterId !== null || options.includeEdited;
      const edited = chapters.filter((c) => c.user_edited).map((c) => c.id);
      if (overwrite && edited.length > 0) {
        await trx
          .updateTable('chapters')
          .set({ user_edited: false })
          .where('id', 'in', edited)
          .where('user_id', '=', userId)
          .execute();
      }
      const periods = new Set(
        chapters
          .filter((chapter) => overwrite || !chapter.user_edited)
          .map((chapter) => periodOf(chapter.sort_order)),
      );
      for (const period of periods) {
        await this.jobs.updateBiography(trx, userId, period);
      }
      return { queued: periods.size };
    });
  }
}
