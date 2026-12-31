import {
  Body,
  Controller,
  Delete,
  HttpCode,
  Inject,
  Put,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';

const token = z.string().trim().min(10).max(4096);
const addSchema = z.object({ platform: z.enum(['android', 'ios']), token });
const removeSchema = z.object({ token });

@ApiTags('Devices')
@ApiBearerAuth()
@Controller('devices')
export class DevicesController {
  constructor(@Inject(DATABASE) private readonly db: Database) {}

  @HttpCode(204)
  @Put('push-token')
  async add(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: addSchema }) body: z.infer<typeof addSchema>,
  ): Promise<void> {
    await this.db.transaction().execute(async (trx) => {
      // A phone gets the reminders of whoever signed in last, and only those.
      await trx
        .deleteFrom('device_tokens')
        .where('token', '=', body.token)
        .where('user_id', '!=', userId)
        .execute();
      await trx
        .insertInto('device_tokens')
        .values({ user_id: userId, ...body })
        .onConflict((conflict) =>
          conflict
            .columns(['user_id', 'token'])
            .doUpdateSet({ platform: body.platform, updated_at: new Date() }),
        )
        .execute();
    });
  }

  /** The app calls this before it signs out. */
  @HttpCode(204)
  @Delete('push-token')
  async remove(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: removeSchema }) body: z.infer<typeof removeSchema>,
  ): Promise<void> {
    await this.db
      .deleteFrom('device_tokens')
      .where('user_id', '=', userId)
      .where('token', '=', body.token)
      .execute();
  }
}
