import sharp from 'sharp';
import { AppError } from '../../common/app-error.js';

/** One picture for each user, replaced by every new book. */
export const characterKey = (userId: string) =>
  `users/${userId}/exports/character.png`;

/** Draws the picture again, so nothing but its pixels is kept. */
export async function cleanCharacter(picture: Buffer): Promise<Buffer> {
  try {
    const image = sharp(picture, { limitInputPixels: 4_000_000 });
    const { format } = await image.metadata();
    if (format !== 'png') throw new Error('Not a PNG');
    return await image
      .resize(700, 1300, { fit: 'inside', withoutEnlargement: true })
      .png()
      .toBuffer();
  } catch {
    throw new AppError('VALIDATION_ERROR', 'The character is not a PNG');
  }
}
