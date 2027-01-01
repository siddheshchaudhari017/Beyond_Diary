import { Inject, Injectable } from '@nestjs/common';
import { z } from 'zod';
import { AppError } from '../../common/app-error.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';

/**
 * Only choices that work today. The language is the one of the book; the
 * app's own text is in English until the launch list is approved (D-07b).
 * Backup and sync has no setting, because everything is already stored on the
 * server (D-44).
 */
export const preferencesSchema = z
  .object({
    language: z.enum(['en', 'hi', 'mr']),
    biographyStyle: z.enum(['storytelling']),
    theme: z.enum(['light', 'dark', 'cartoon']),
    /** Null turns the daily reminder off. */
    reminderTime: z
      .string()
      .regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'Use a time such as 19:30')
      .nullable(),
    reminderSound: z.enum(['chime', 'default', 'silent']),
    emailReminders: z.boolean(),
    pushReminders: z.boolean(),
  })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Nothing to change');
export type Preferences = z.infer<typeof preferencesSchema>;

@Injectable()
export class PreferencesRepository {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  async get(userId: string) {
    const row = await this.db
      .selectFrom('preferences')
      .selectAll()
      .where('user_id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');
    return {
      language: row.language,
      biographyStyle: row.biography_style,
      theme: row.theme,
      reminderTime: row.reminder_time?.slice(0, 5) ?? null,
      reminderSound: row.reminder_sound ?? 'chime',
      emailReminders: row.email_reminders,
      pushReminders: row.push_reminders,
    };
  }

  async update(userId: string, changes: Preferences): Promise<void> {
    await this.db
      .updateTable('preferences')
      .set({
        language: changes.language,
        biography_style: changes.biographyStyle,
        theme: changes.theme,
        reminder_time: changes.reminderTime,
        reminder_sound: changes.reminderSound,
        email_reminders: changes.emailReminders,
        push_reminders: changes.pushReminders,
        updated_at: new Date(),
      })
      .where('user_id', '=', userId)
      .execute();
  }
}
