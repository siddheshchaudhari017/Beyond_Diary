import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { BillingService } from '../billing/billing.service.js';
import { cleanCharacter } from './character.js';
import { ExportsRepository } from './exports.repository.js';

const formatSchema = z.object({
  format: z.literal('pdf').default('pdf'),
  /** The user's character for the cover, as a PNG drawn by the app. */
  character: z.base64().max(450_000).optional(),
});

@ApiTags('Exports')
@ApiBearerAuth()
@Controller()
export class ExportsController {
  constructor(
    private readonly exports: ExportsRepository,
    private readonly billing: BillingService,
  ) {}

  @LimitTightly()
  @HttpCode(202)
  @Post('biography/export')
  async book(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: formatSchema }) body: z.infer<typeof formatSchema>,
  ) {
    await this.billing.requirePremium(userId);
    const character = body.character
      ? await cleanCharacter(Buffer.from(body.character, 'base64'))
      : null;
    return this.exports.requestBook(userId, character);
  }

  @Get('biography/exports/:id')
  async bookStatus(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    const status = await this.exports.status(userId, 'biography_exports', id);
    await this.billing.requirePremium(userId);
    return status;
  }

  /** Free for everyone. */
  @LimitTightly()
  @HttpCode(202)
  @Post('me/export-data')
  data(@CurrentUser() { userId }: Identity) {
    return this.exports.requestData(userId);
  }

  @Get('me/export-data/:id')
  dataStatus(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.exports.status(userId, 'data_export_requests', id);
  }
}
