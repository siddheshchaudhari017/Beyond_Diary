import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ObjectStoragePort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { headline } from '../entries/headline.js';
import { snippet } from '../search/search.service.js';

const SCENES = 12;

@Injectable()
export class MagicalRepository {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(OBJECT_STORAGE) private readonly storage: ObjectStoragePort,
    @Inject(ENV) private readonly env: Env,
  ) {}

  /**
   * This day in earlier years. In a year without 29 February, that day's
   * entries come up on the 28th, so they are not hidden for four years.
   */
  async timeMachine(userId: string, monthDay?: string) {
    const today = await this.today(userId);
    const day = monthDay ?? today.slice(5);
    const year = Number(today.slice(0, 4));
    const leap = new Date(Date.UTC(year, 1, 29)).getUTCMonth() === 1;
    const days = day === '02-28' && !leap ? ['02-28', '02-29'] : [day];
    const rows = await this.db
      .selectFrom('entries')
      .select(['id', 'entry_date', 'refined_text', 'mood'])
      .where('user_id', '=', userId)
      .where(sql<string>`to_char(entry_date, 'MM-DD')`, 'in', days)
      .where('entry_date', '<', `${year}-01-01`)
      .orderBy('entry_date', 'desc')
      .orderBy('created_at', 'desc')
      .limit(100)
      .execute();
    return {
      monthDay: day,
      items: rows.map((row) => ({
        year: Number(row.entry_date.slice(0, 4)),
        entryId: row.id,
        entryDate: row.entry_date,
        mood: row.mood,
        snippet: snippet(row.refined_text, []),
      })),
    };
  }

  async writeLetter(
    userId: string,
    letter: { body: string; deliverOn: string | null },
  ) {
    if (letter.deliverOn && letter.deliverOn <= (await this.today(userId))) {
      throw new AppError('VALIDATION_ERROR', 'Choose a day in the future', [
        { field: 'deliverOn', issue: 'Must be after today' },
      ]);
    }
    const { id } = await this.db
      .insertInto('future_letters')
      .values({
        user_id: userId,
        body: letter.body,
        deliver_on: letter.deliverOn,
      })
      .returning('id')
      .executeTakeFirstOrThrow();
    return this.letter(userId, id);
  }

  /** The list never has the text, so a letter is not read by accident. */
  async letters(userId: string) {
    const today = await this.today(userId);
    const rows = await this.db
      .selectFrom('future_letters')
      .select(['id', 'deliver_on', 'created_at'])
      .where('user_id', '=', userId)
      .orderBy(sql`deliver_on NULLS LAST`)
      .orderBy('created_at')
      .execute();
    return { items: rows.map((row) => letterOf(row, today)) };
  }

  async letter(userId: string, id: string) {
    const today = await this.today(userId);
    const row = await this.db
      .selectFrom('future_letters')
      .select(['id', 'body', 'deliver_on', 'created_at'])
      .where('id', '=', id)
      .where('user_id', '=', userId)
      .executeTakeFirst();
    if (!row) throw new AppError('NOT_FOUND', 'Not found');
    return { ...letterOf(row, today), body: row.body };
  }

  async removeLetter(userId: string, id: string): Promise<void> {
    const { numDeletedRows } = await this.db
      .deleteFrom('future_letters')
      .where('id', '=', id)
      .where('user_id', '=', userId)
      .executeTakeFirstOrThrow();
    if (numDeletedRows === 0n) throw new AppError('NOT_FOUND', 'Not found');
  }

  /** Text for the phone's share sheet. It has only what the user chose. */
  async highlights(userId: string, entryIds: string[]) {
    const ids = [...new Set(entryIds)];
    const rows = await this.db
      .selectFrom('entries')
      .select(['id', 'entry_date', 'refined_text'])
      .where('user_id', '=', userId)
      .where('id', 'in', ids)
      .orderBy('entry_date')
      .orderBy('created_at')
      .execute();
    if (rows.length !== ids.length)
      throw new AppError('NOT_FOUND', 'Not found');
    return {
      items: rows.map((row) => ({
        entryId: row.id,
        entryDate: row.entry_date,
        text: headline(row.refined_text),
      })),
    };
  }

  /**
   * The moments for the movie and the podcast, both made on the phone from
   * the user's own words (OD-26). Milestones and bookmarks come first, then
   * entries with photos, then the newest. They are shown in order of date.
   */
  async recap(userId: string) {
    const { rows } = await sql<{
      id: string;
      entry_date: string;
      refined_text: string;
      mood: string | null;
      milestone: string | null;
      photo: string | null;
    }>`
      SELECT e.id, e.entry_date, e.refined_text, e.mood,
        (SELECT title FROM milestones m
          WHERE m.entry_id = e.id AND m.user_id = ${userId} LIMIT 1)
          AS milestone,
        photo.object_key AS photo
      FROM entries e
      LEFT JOIN LATERAL (
        SELECT object_key FROM media_objects o
        WHERE o.entry_id = e.id AND o.user_id = ${userId}
          AND o.purpose = 'entry_photo' AND o.status = 'ready'
        ORDER BY o.created_at LIMIT 1
      ) photo ON true
      WHERE e.user_id = ${userId}
      ORDER BY e.is_milestone DESC, e.is_bookmarked DESC,
        photo.object_key IS NOT NULL DESC, e.entry_date DESC, e.created_at DESC
      LIMIT ${SCENES}`.execute(this.db);
    rows.sort((a, b) => a.entry_date.localeCompare(b.entry_date));
    return {
      scenes: await Promise.all(
        rows.map(async (row) => ({
          entryId: row.id,
          entryDate: row.entry_date,
          title: row.milestone,
          text: headline(row.refined_text, 200),
          mood: row.mood,
          photoUrl: row.photo
            ? await this.storage.signDownload(
                row.photo,
                this.env.SIGNED_URL_TTL,
              )
            : null,
        })),
      ),
    };
  }

  private async today(userId: string): Promise<string> {
    const { today } = await this.db
      .selectFrom('users')
      .select(sql<string>`(now() AT TIME ZONE timezone)::date`.as('today'))
      .where('id', '=', userId)
      .executeTakeFirstOrThrow();
    return today;
  }
}

const letterOf = (
  row: { id: string; deliver_on: string | null; created_at: unknown },
  today: string,
) => ({
  id: row.id,
  deliverOn: row.deliver_on,
  createdAt: row.created_at,
  ready: row.deliver_on === null || row.deliver_on <= today,
});
