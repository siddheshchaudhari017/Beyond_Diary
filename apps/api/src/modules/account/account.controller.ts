import { Body, Controller, Delete, HttpCode, Inject } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';

const confirmSchema = z.object({
  confirm: z.literal(true, 'Confirm that the account should be deleted'),
});

@ApiTags('User')
@ApiBearerAuth()
@Controller('me')
export class AccountController {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  /**
   * Access ends at once. The worker then removes everything (document 20,
   * section 9). The lock waits for a job that is writing, and later jobs stop
   * because the account is not active.
   */
  @HttpCode(202)
  @Delete()
  async remove(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: confirmSchema }) _body: z.infer<typeof confirmSchema>,
  ) {
    await this.db.transaction().execute(async (trx) => {
      const now = new Date();
      await trx
        .updateTable('users')
        .set({ status: 'deleted', deleted_at: now, updated_at: now })
        .where('id', '=', userId)
        .execute();
      await trx
        .updateTable('sessions')
        .set({ revoked_at: now })
        .where('user_id', '=', userId)
        .where('revoked_at', 'is', null)
        .execute();
      // The same Google or Apple account can start a new diary right away.
      for (const table of [
        'identities',
        'device_tokens',
        'email_codes',
      ] as const) {
        await trx.deleteFrom(table).where('user_id', '=', userId).execute();
      }
    });
    return { status: 'deleting' };
  }
}
