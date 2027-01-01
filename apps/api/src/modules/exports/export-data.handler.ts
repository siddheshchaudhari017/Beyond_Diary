import { Inject, Injectable } from '@nestjs/common';
import { zipSync } from 'fflate';
import type { Zippable } from 'fflate';
import { z } from 'zod';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { EXPORT_DATA } from './exports.repository.js';
import { FinishExport } from './finish-export.js';

const payloadSchema = z.object({ exportId: z.uuid() });

/** Every record the user owns, except secrets and search vectors. */
const TABLES = [
  'preferences',
  'entries',
  'memories',
  'milestones',
  'biographies',
  'chapters',
  'insights',
  'gamification',
  'user_badges',
  'future_letters',
  'reminders',
  'subscriptions',
  'media_objects',
] as const;

@Injectable()
export class ExportDataHandler implements JobHandler {
  readonly type = EXPORT_DATA;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
    private readonly finish: FinishExport,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    const { exportId } = payloadSchema.parse(payload);
    const table = 'data_export_requests';
    if (!(await this.finish.isWaiting(table, userId, exportId))) return;
    try {
      const body = await this.collect(userId);
      await this.finish.store(table, userId, exportId, {
        extension: 'zip',
        type: 'application/zip',
        body,
      });
    } catch (error) {
      await this.finish.fail(table, userId, exportId);
      throw error;
    }
  }

  private async collect(userId: string): Promise<Uint8Array> {
    const data: Record<string, unknown> = {
      account: await this.db
        .selectFrom('users')
        .select([
          'id',
          'email',
          'email_verified_at',
          'display_name',
          'tagline',
          'avatar',
          'timezone',
          'created_at',
        ])
        .where('id', '=', userId)
        .executeTakeFirstOrThrow(),
      sign_in_methods: await this.db
        .selectFrom('identities')
        .select(['provider', 'created_at'])
        .where('user_id', '=', userId)
        .execute(),
    };
    for (const table of TABLES) {
      data[table] = await this.db
        .selectFrom(table)
        .selectAll()
        .where('user_id', '=', userId)
        .execute();
    }

    const files: Zippable = {};
    const media = await this.db
      .selectFrom('media_objects')
      .select(['id', 'object_key', 'purpose', 'byte_size'])
      .where('user_id', '=', userId)
      .where('status', '=', 'ready')
      .where('purpose', 'in', ['profile_photo', 'entry_audio', 'entry_photo'])
      .orderBy('created_at', 'desc')
      .execute();
    const left: string[] = [];
    let size = 0;
    for (const item of media) {
      size += Number(item.byte_size ?? 0);
      const name = `media/${item.object_key.split('/').slice(2).join('/')}`;
      if (size > this.env.DATA_EXPORT_MEDIA_BYTES) {
        left.push(name);
        continue;
      }
      // Photos and sound are already compressed.
      files[name] = [await this.storage.read(item.object_key), { level: 0 }];
    }
    data.media_not_included = left;

    const text = (value: string) => new TextEncoder().encode(value);
    files['data.json'] = text(JSON.stringify(data, null, 2));
    files['diary.txt'] = text(await this.diary(userId));
    return zipSync(files);
  }

  /** The diary for reading without any program. */
  private async diary(userId: string): Promise<string> {
    const entries = await this.db
      .selectFrom('entries')
      .select(['entry_date', 'refined_text'])
      .where('user_id', '=', userId)
      .orderBy('entry_date')
      .orderBy('created_at')
      .execute();
    return entries
      .map((entry) => `${entry.entry_date}\n\n${entry.refined_text}\n`)
      .join('\n----------\n\n');
  }
}
