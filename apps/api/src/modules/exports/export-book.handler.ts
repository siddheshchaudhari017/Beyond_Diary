import { Inject, Injectable } from '@nestjs/common';
import { z } from 'zod';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { BillingService } from '../billing/billing.service.js';
import { periodOf } from '../biography/periods.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { renderBook } from './book-pdf.js';
import { EXPORT_BOOK } from './exports.repository.js';
import { FinishExport } from './finish-export.js';

const payloadSchema = z.object({ exportId: z.uuid() });

@Injectable()
export class ExportBookHandler implements JobHandler {
  readonly type = EXPORT_BOOK;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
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
      const [user, chapters] = await Promise.all([
        this.db
          .selectFrom('users')
          .innerJoin('preferences', 'preferences.user_id', 'users.id')
          .select(['display_name', 'language'])
          .where('users.id', '=', userId)
          .executeTakeFirstOrThrow(),
        this.db
          .selectFrom('chapters')
          .select(['title', 'content', 'sort_order'])
          .where('user_id', '=', userId)
          .orderBy('sort_order')
          .execute(),
      ]);
      const body = await renderBook({
        author: user.display_name,
        title: 'My Life Story',
        language: user.language,
        chapters: chapters.map((chapter) => ({
          ...chapter,
          period: periodOf(chapter.sort_order),
        })),
      });
      await this.finish.store(table, userId, exportId, {
        extension: 'pdf',
        type: 'application/pdf',
        body,
      });
    } catch (error) {
      await this.finish.fail(table, userId, exportId);
      throw error;
    }
  }
}
