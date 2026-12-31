import { Inject, Injectable } from '@nestjs/common';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { Periodic } from '../../common/periodic.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

/** Longer than a preview lives, so its audio is never removed early. */
const UNUSED_AFTER_MS = 2 * 24 * 60 * 60 * 1000;

/** Removes expired previews and files that never became part of the diary. */
@Injectable()
export class CleanupService extends Periodic {
  protected readonly everyMs = 60 * 60 * 1000;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
  ) {
    super();
  }

  async run(now = new Date()): Promise<void> {
    await this.db
      .deleteFrom('preview_sessions')
      .where((eb) =>
        eb.or([eb('expires_at', '<', now), eb('consumed_at', 'is not', null)]),
      )
      .execute();

    const unused = await this.db
      .selectFrom('media_objects')
      .select(['id', 'object_key'])
      .where('entry_id', 'is', null)
      .where('purpose', 'in', ['profile_photo', 'entry_audio', 'entry_photo'])
      .where('created_at', '<', new Date(now.getTime() - UNUSED_AFTER_MS))
      .where((eb) =>
        eb.not(
          eb.exists(
            eb
              .selectFrom('users')
              .select('users.id')
              .whereRef(
                'users.photo_object_key',
                '=',
                'media_objects.object_key',
              ),
          ),
        ),
      )
      .limit(500)
      .execute();
    for (const media of unused) {
      await this.storage.deletePrefix(media.object_key);
      await this.db
        .deleteFrom('media_objects')
        .where('id', '=', media.id)
        .execute();
    }
    if (unused.length > 0) this.logger.log(`${unused.length} files removed`);
  }
}
