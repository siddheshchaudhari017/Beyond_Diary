import { Inject, Injectable } from '@nestjs/common';
import sharp from 'sharp';
import { z } from 'zod';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { BillingService } from '../billing/billing.service.js';
import { chapterPhotos } from '../biography/chapter-photos.js';
import { periodOf } from '../biography/periods.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { characterKey } from './character.js';
import { renderBook } from './book-pdf.js';
import type { BookChapter, BookPhoto } from './book-pdf.js';
import { EXPORT_BOOK } from './exports.repository.js';
import { FinishExport } from './finish-export.js';

/** Sharp on a printed A5 page without making the file heavy. */
const PHOTO_PIXELS = 1300;

const payloadSchema = z.object({ exportId: z.uuid() });

@Injectable()
export class ExportBookHandler implements JobHandler {
  readonly type = EXPORT_BOOK;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    private readonly billing: BillingService,
    private readonly finish: FinishExport,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    const { exportId } = payloadSchema.parse(payload);
    const table = 'biography_exports';
    if (!(await this.finish.isWaiting(table, userId, exportId))) return;
    try {
      // Premium may have ended while the job was waiting.
      const { premium } = await this.billing.entitlement(userId);
      if (!premium) return await this.finish.fail(table, userId, exportId);
      const [user, rows] = await Promise.all([
        this.db
          .selectFrom('users')
          .innerJoin('preferences', 'preferences.user_id', 'users.id')
          .select(['display_name', 'language'])
          .where('users.id', '=', userId)
          .executeTakeFirstOrThrow(),
        this.db
          .selectFrom('chapters')
          .select(['title', 'content', 'sort_order', 'source_memory_ids'])
          .where('user_id', '=', userId)
          .orderBy('sort_order')
          .execute(),
      ]);
      const chapters: BookChapter[] = [];
      // One after the other, so that full-size photos never pile up in memory.
      for (const row of rows) {
        chapters.push({
          title: row.title,
          content: row.content,
          period: periodOf(row.sort_order),
          photos: await this.photos(userId, row.source_memory_ids as string[]),
        });
      }
      const character = await this.character(userId);
      const body = await renderBook({
        author: user.display_name,
        title: 'My Life Story',
        language: user.language,
        chapters,
        character,
      });
      await this.finish.store(table, userId, exportId, {
        extension: 'pdf',
        type: 'application/pdf',
        body,
      });
      await this.storage.deletePrefix(characterKey(userId));
    } catch (error) {
      await this.finish.fail(table, userId, exportId);
      throw error;
    }
  }

  /** What the app drew for this book. Older apps send nothing. */
  private async character(userId: string): Promise<BookPhoto | undefined> {
    const key = characterKey(userId);
    if (!(await this.storage.stat(key))) return undefined;
    const body = Buffer.from(await this.storage.read(key));
    const { width, height } = await sharp(body).metadata();
    return { body, width, height };
  }

  private async photos(userId: string, memoryIds: string[]) {
    const photos: BookPhoto[] = [];
    for (const photo of await chapterPhotos(this.db, userId, memoryIds)) {
      // A lost file must not keep the user from the rest of the book.
      if (!(await this.storage.stat(photo.object_key))) continue;
      const { data, info } = await sharp(
        await this.storage.read(photo.object_key),
      )
        .resize(PHOTO_PIXELS, PHOTO_PIXELS, {
          fit: 'inside',
          withoutEnlargement: true,
        })
        .flatten({ background: '#FFFFFF' })
        .toColourspace('srgb')
        .jpeg({ quality: 84 })
        .toBuffer({ resolveWithObject: true });
      photos.push({ body: data, width: info.width, height: info.height });
    }
    return photos;
  }
}
