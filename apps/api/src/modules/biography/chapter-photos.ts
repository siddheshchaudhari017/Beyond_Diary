import type { Database } from '../../database/database.module.js';

/** The most photos one chapter shows, in the app and in the PDF. */
const PHOTOS = 3;

/** The first photos of the entries that a chapter was written from. */
export const chapterPhotos = async (
  db: Database,
  userId: string,
  memoryIds: string[],
): Promise<{ id: string; object_key: string }[]> =>
  memoryIds.length === 0
    ? []
    : db
        .selectFrom('media_objects')
        .innerJoin('memories', 'memories.entry_id', 'media_objects.entry_id')
        .select(['media_objects.id', 'media_objects.object_key'])
        .where('memories.id', 'in', memoryIds)
        .where('memories.user_id', '=', userId)
        .where('media_objects.user_id', '=', userId)
        .where('media_objects.purpose', '=', 'entry_photo')
        .where('media_objects.status', '=', 'ready')
        .orderBy('media_objects.created_at')
        .limit(PHOTOS)
        .execute();
