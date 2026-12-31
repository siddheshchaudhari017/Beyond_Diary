import { createHmac, hkdfSync, randomInt, timingSafeEqual } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import type { Transaction } from 'kysely';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import type { DB } from '../../database/schema.generated.js';

export type CodePurpose = 'verify_email' | 'reset_password';

const MAX_ATTEMPTS = 5;
const WAIT_SECONDS = 60;
/** With five attempts per code, this limits how fast codes can be guessed. */
const MAX_PER_HOUR = 5;

@Injectable()
export class EmailCodesService {
  private readonly key: Buffer;

  constructor(@Inject(ENV) private readonly env: Env) {
    // Six digits are easy to guess from a plain hash, so hashes need a key.
    this.key = Buffer.from(
      hkdfSync('sha256', env.JWT_ACCESS_SECRET, '', 'email-codes', 32),
    );
  }

  /** Records a request. False when the user must wait before asking again. */
  async request(
    trx: Transaction<DB>,
    userId: string,
    purpose: CodePurpose,
  ): Promise<boolean> {
    const newHour = sql<boolean>`email_codes.hour_started_at < now() - interval '1 hour'`;
    const row = await trx
      .insertInto('email_codes')
      .values({ user_id: userId, purpose })
      .onConflict((conflict) =>
        conflict
          .columns(['user_id', 'purpose'])
          .doUpdateSet({
            requested_at: sql`now()`,
            hour_started_at: sql`CASE WHEN ${newHour} THEN now() ELSE email_codes.hour_started_at END`,
            requests_this_hour: sql`CASE WHEN ${newHour} THEN 1 ELSE email_codes.requests_this_hour + 1 END`,
          })
          .where(
            sql<boolean>`email_codes.requested_at < now() - make_interval(secs => ${WAIT_SECONDS})
              AND (${newHour} OR email_codes.requests_this_hour < ${MAX_PER_HOUR})`,
          ),
      )
      .returning('user_id')
      .executeTakeFirst();
    return row !== undefined;
  }

  /** Creates the code to send. Any earlier code stops working. */
  async issue(
    trx: Transaction<DB>,
    userId: string,
    purpose: CodePurpose,
  ): Promise<string> {
    const code = String(randomInt(1_000_000)).padStart(6, '0');
    await trx
      .updateTable('email_codes')
      .set({
        code_hash: this.hash(userId, purpose, code),
        expires_at: new Date(Date.now() + this.env.EMAIL_CODE_TTL * 1000),
        attempts: 0,
      })
      .where('user_id', '=', userId)
      .where('purpose', '=', purpose)
      .executeTakeFirstOrThrow();
    return code;
  }

  /**
   * Uses up a code. False when it is wrong, old, used or tried too often. The
   * caller must commit even then, so that the failed attempt is counted.
   */
  async consume(
    trx: Transaction<DB>,
    userId: string,
    purpose: CodePurpose,
    code: string,
  ): Promise<boolean> {
    const row = await trx
      .updateTable('email_codes')
      .set((eb) => ({ attempts: eb('attempts', '+', 1) }))
      .where('user_id', '=', userId)
      .where('purpose', '=', purpose)
      .where('code_hash', 'is not', null)
      .where('expires_at', '>', new Date())
      .where('attempts', '<', MAX_ATTEMPTS)
      .returning('code_hash')
      .executeTakeFirst();
    const matches =
      row?.code_hash != null &&
      timingSafeEqual(
        Buffer.from(row.code_hash),
        Buffer.from(this.hash(userId, purpose, code)),
      );
    if (!matches) return false;

    await trx
      .updateTable('email_codes')
      .set({ code_hash: null })
      .where('user_id', '=', userId)
      .where('purpose', '=', purpose)
      .execute();
    return true;
  }

  private hash(userId: string, purpose: CodePurpose, code: string): string {
    return createHmac('sha256', this.key)
      .update(`${userId}:${purpose}:${code}`)
      .digest('hex');
  }
}
