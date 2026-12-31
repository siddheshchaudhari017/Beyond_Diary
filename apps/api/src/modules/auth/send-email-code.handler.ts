import { Inject, Injectable } from '@nestjs/common';
import { z } from 'zod';
import { MAIL } from '../../adapters/ports.js';
import type { MailPort } from '../../adapters/ports.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { writeForActiveUser } from '../jobs/job-handler.js';
import type { JobContext, JobHandler } from '../jobs/job-handler.js';
import { EmailCodesService } from './email-codes.service.js';
import type { CodePurpose } from './email-codes.service.js';

export const SEND_EMAIL_CODE = 'send_email_code';

const payloadSchema = z.object({
  purpose: z.enum(['verify_email', 'reset_password']),
});

const REASON: Record<CodePurpose, string> = {
  verify_email: 'Use this code to confirm your email address:',
  reset_password: 'Use this code to choose a new password:',
};

/** The code is created here, so no readable copy waits in the job queue. */
@Injectable()
export class SendEmailCodeHandler implements JobHandler {
  readonly type = SEND_EMAIL_CODE;

  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(MAIL) private readonly mail: MailPort,
    @Inject(ENV) private readonly env: Env,
    private readonly codes: EmailCodesService,
  ) {}

  async run({ userId, payload }: JobContext): Promise<void> {
    const { purpose } = payloadSchema.parse(payload);
    const message = await writeForActiveUser(this.db, userId, async (trx) => {
      const user = await trx
        .selectFrom('users')
        .select(['email', 'display_name'])
        .where('id', '=', userId)
        .executeTakeFirstOrThrow();
      return { user, code: await this.codes.issue(trx, userId, purpose) };
    });

    await this.mail.send({
      to: message.user.email,
      subject: 'Your Beyond Diary code',
      text: [
        `Hello ${message.user.display_name},`,
        `${REASON[purpose]}\n\n${message.code}`,
        `It works once, for ${Math.round(this.env.EMAIL_CODE_TTL / 60)} minutes. Never share it with anyone.`,
        'If you did not ask for this, you can ignore this email.',
      ].join('\n\n'),
    });
  }
}
