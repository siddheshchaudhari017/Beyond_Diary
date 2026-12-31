import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import { PUSH } from '../../adapters/ports.js';
import type { PushPort } from '../../adapters/ports.js';
import { Periodic } from '../../common/periodic.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { JobQueue } from '../jobs/job-queue.js';

export const SEND_REMINDER = 'send_reminder';
const PER_RUN = 500;

/**
 * Adds one reminder per channel and local day (document 06, section 12). A
 * reminder more than an hour late, for example after an outage, is left out.
 */
@Injectable()
export class ReminderScheduler extends Periodic {
  protected readonly everyMs = 60 * 1000;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(PUSH) private readonly push: PushPort | null,
    private readonly queue: JobQueue,
  ) {
    super();
  }

  async run(now = new Date()): Promise<void> {
    await this.db.transaction().execute(async (trx) => {
      // The two dates cover times just before midnight. PostgreSQL moves a
      // time that a clock change skips, and the unique local date stops a
      // repeated hour from sending twice.
      const { rows } = await sql<{ id: string; user_id: string }>`
        WITH due AS (
          SELECT u.id AS user_id, day.d::date AS local_date,
            (day.d::date + p.reminder_time) AT TIME ZONE u.timezone AS at,
            p.email_reminders AND u.email_verified_at IS NOT NULL AS email,
            p.push_reminders AND ${this.push !== null}::boolean
              AND EXISTS (SELECT 1 FROM device_tokens t WHERE t.user_id = u.id)
              AS push,
            p.updated_at
          FROM users u
          JOIN preferences p ON p.user_id = u.id
          CROSS JOIN LATERAL (
            VALUES (${now}::timestamptz AT TIME ZONE u.timezone),
              ((${now}::timestamptz AT TIME ZONE u.timezone) - interval '1 day')
          ) AS day(d)
          WHERE u.status = 'active' AND p.reminder_time IS NOT NULL
        )
        INSERT INTO reminders (user_id, scheduled_for, local_date, channel)
        SELECT due.user_id, due.at, due.local_date, channel.name
        FROM due
        CROSS JOIN LATERAL (
          VALUES ('email', due.email), ('push', due.push)
        ) AS channel(name, wanted)
        WHERE channel.wanted
          AND due.at <= ${now}::timestamptz
          AND due.at > ${now}::timestamptz - interval '1 hour'
          -- A time chosen just now that already passed starts tomorrow.
          AND due.updated_at <= due.at
        ORDER BY due.at
        LIMIT ${PER_RUN}
        ON CONFLICT (user_id, local_date, channel) DO NOTHING
        RETURNING id, user_id`.execute(trx);
      for (const { id, user_id } of rows) {
        await this.queue.enqueue(trx, {
          type: SEND_REMINDER,
          userId: user_id,
          payload: { reminderId: id },
          idempotencyKey: `reminder:${id}`,
        });
      }
    });
  }
}
