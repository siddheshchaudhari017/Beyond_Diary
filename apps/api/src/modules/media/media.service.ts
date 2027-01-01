import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import sharp from 'sharp';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

const AUDIO: Record<string, string> = {
  'audio/mp4': 'm4a',
  'audio/webm': 'webm',
  'audio/wav': 'wav',
  'audio/ogg': 'ogg',
};
const PHOTO = new Set(['image/jpeg', 'image/png', 'image/webp']);
/** Sharp on a phone and in the printed book, and small to keep. */
const LONGEST_SIDE = 1600;

export const UPLOAD_PURPOSES = [
  'profile_photo',
  'entry_audio',
  'entry_photo',
] as const;
export type Upload = {
  purpose: (typeof UPLOAD_PURPOSES)[number];
  contentType: string;
  byteSize: number;
};

@Injectable()
export class MediaService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
  ) {}

  async signUpload(userId: string, upload: Upload) {
    const isAudio = upload.purpose === 'entry_audio';
    const extension = isAudio
      ? AUDIO[upload.contentType]
      : PHOTO.has(upload.contentType)
        ? 'jpg'
        : undefined;
    if (!extension) {
      throw new AppError(
        'VALIDATION_ERROR',
        'This file type is not supported',
        [{ field: 'contentType', issue: 'Not supported' }],
      );
    }
    if (upload.byteSize > this.limit(upload.purpose)) this.tooLarge();

    const folder = isAudio ? 'audio' : 'photos';
    const objectKey = `users/${userId}/${folder}/${randomUUID()}.${extension}`;
    const { id } = await this.db
      .insertInto('media_objects')
      .values({
        user_id: userId,
        object_key: objectKey,
        content_type: upload.contentType,
        byte_size: upload.byteSize,
        purpose: upload.purpose,
      })
      .returning('id')
      .executeTakeFirstOrThrow();
    const expiresIn = this.env.SIGNED_URL_TTL;
    return {
      mediaId: id,
      objectKey,
      uploadUrl: await this.storage.signUpload(
        objectKey,
        upload.contentType,
        expiresIn,
      ),
      expiresIn,
    };
  }

  /** Checks what really arrived, instead of what the app said it would send. */
  async confirm(userId: string, mediaId: string) {
    const media = await this.db
      .selectFrom('media_objects')
      .select(['object_key', 'content_type', 'purpose', 'status'])
      .where('id', '=', mediaId)
      .where('user_id', '=', userId)
      .where('status', '!=', 'deleted')
      .executeTakeFirst();
    if (!media) throw new AppError('NOT_FOUND', 'Not found');
    if (media.status === 'ready') return { mediaId, status: 'ready' };

    const file = await this.storage.stat(media.object_key);
    if (!file || file.byteSize === 0) {
      throw new AppError('VALIDATION_ERROR', 'The file has not arrived');
    }
    if (file.byteSize > this.limit(media.purpose)) {
      await this.storage.deletePrefix(media.object_key);
      this.tooLarge();
    }
    let { byteSize, contentType } = file;
    if (media.purpose !== 'entry_audio') {
      const photo = await this.cleanPhoto(media.object_key);
      byteSize = photo.length;
      contentType = 'image/jpeg';
      await this.storage.write(media.object_key, photo, contentType);
    }
    await this.db
      .updateTable('media_objects')
      .set({ status: 'ready', byte_size: byteSize, content_type: contentType })
      .where('id', '=', mediaId)
      .where('user_id', '=', userId)
      .execute();
    return { mediaId, status: 'ready' };
  }

  async signDownload(userId: string, mediaId: string) {
    const media = await this.db
      .selectFrom('media_objects')
      .select('object_key')
      .where('id', '=', mediaId)
      .where('user_id', '=', userId)
      .where('status', '=', 'ready')
      .executeTakeFirst();
    if (!media) throw new AppError('NOT_FOUND', 'Not found');
    const expiresIn = this.env.SIGNED_URL_TTL;
    return {
      downloadUrl: await this.storage.signDownload(media.object_key, expiresIn),
      expiresIn,
    };
  }

  /**
   * Draws the picture again, which proves that it is one and leaves out the
   * place, time and camera hidden in the original file.
   */
  private async cleanPhoto(key: string): Promise<Buffer> {
    try {
      return await sharp(await this.storage.read(key), {
        limitInputPixels: 50_000_000,
      })
        .rotate()
        .resize(LONGEST_SIDE, LONGEST_SIDE, {
          fit: 'inside',
          withoutEnlargement: true,
        })
        .jpeg({ quality: 80 })
        .toBuffer();
    } catch {
      await this.storage.deletePrefix(key);
      throw new AppError('VALIDATION_ERROR', 'This picture cannot be opened');
    }
  }

  private limit(purpose: string): number {
    return purpose === 'entry_audio'
      ? this.env.AUDIO_MAX_BYTES
      : this.env.PHOTO_MAX_BYTES;
  }

  private tooLarge(): never {
    throw new AppError('VALIDATION_ERROR', 'The file is too large', [
      { field: 'byteSize', issue: 'Too large' },
    ]);
  }
}
