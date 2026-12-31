import { Inject, Injectable } from '@nestjs/common';
import { z } from 'zod';
import { MAIL, PUSH } from '../../adapters/ports.js';
import type { MailPort, PushPort } from '../../adapters/ports.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { SEND_REMINDER } from './reminder-scheduler.service.js';

const payloadSchema = z.object({ reminderId: z.uuid() });

const TITLE = 'How was your day?';
const BODY = 'Take a minute to tell your diary about it.';

/** Each channel is its own job, so one that fails never stops the other. */
@Injectable()
export class SendReminderHandler implements JobHandler {
  readonly type = SEND_REMINDER;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(MAIL) private readonly mail: MailPort,
    @Inject(PUSH) private readonly push: PushPort | null,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    const { reminderId } = payloadSchema.parse(payload);
    const reminder = await this.db
      .selectFrom('reminders')
      .innerJoin('users', 'users.id', 'reminders.user_id')
      .innerJoin('preferences', 'preferences.user_id', 'reminders.user_id')
      .select((eb) => [
        'reminders.channel',
        'users.email',
        'users.display_name',
        'users.email_verified_at',
        'preferences.email_reminders',
        'preferences.push_reminders',
        eb
          .exists(
            eb
              .selectFrom('entries')
              .select('entries.id')
              .where('entries.user_id', '=', userId)
              .whereRef('entries.entry_date', '=', 'reminders.local_date'),
          )
          .as('written'),
      ])
      .where('reminders.id', '=', reminderId)
      .where('reminders.user_id', '=', userId)
      .where('reminders.status', 'in', ['pending', 'failed'])
      .executeTakeFirst();
    if (!reminder) return;

    const email = reminder.channel === 'email';
    const wanted = email
      ? reminder.email_reminders && reminder.email_verified_at !== null
      : reminder.push_reminders;
    // Nobody needs a reminder for something already done today.
    if (!wanted || reminder.written) {
      return this.setStatus(reminderId, 'skipped');
    }
    try {
      const sent = email
        ? await this.sendMail(reminder)
        : await this.sendPush(userId);
      await this.setStatus(reminderId, sent ? 'sent' : 'skipped');
    } catch (error) {
      await this.setStatus(reminderId, 'failed', 'DELIVERY_FAILED');
      throw error;
    }
  }

  /** Never contains anything from the diary. */
  private async sendMail(to: { email: string; display_name: string }) {
    await this.mail.send({
      to: to.email,
      subject: TITLE,
      text: [
        `Hello ${to.display_name},`,
        `${BODY} Open Beyond Diary and tap the plus button to begin.`,
        'You can change the time or turn off these emails in the app, under Settings.',
      ].join('\n\n'),
    });
    return true;
  }

  private async sendPush(userId: string): Promise<boolean> {
    const devices = await this.db
      .selectFrom('device_tokens')
      .select(['id', 'token'])
      .where('user_id', '=', userId)
      .execute();
    let sent = false;
    let problem: unknown;
    for (const device of devices) {
      try {
        const result = await this.push?.send(device.token, {
          title: TITLE,
          body: BODY,
        });
        if (result === 'sent') sent = true;
        if (result === 'token_invalid') {
          await this.db
            .deleteFrom('device_tokens')
            .where('id', '=', device.id)
            .where('user_id', '=', userId)
            .execute();
        }
      } catch (error) {
        problem = error;
      }
    }
    // One phone that got it is enough. Trying again would remind it twice.
    if (!sent && problem) throw problem;
    return sent;
  }

  private async setStatus(
    id: string,
    status: 'sent' | 'failed' | 'skipped',
    lastError: string | null = null,
  ): Promise<void> {
    await this.db
      .updateTable('reminders')
      .set({
        status,
        last_error: lastError,
        sent_at: status === 'sent' ? new Date() : null,
      })
      .where('id', '=', id)
      .execute();
  }
}
