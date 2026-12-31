import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { MagicalRepository } from './magical.repository.js';

const daySchema = z.object({
  monthDay: z
    .string()
    .regex(/^\d{2}-\d{2}$/)
    // 2000 was a leap year, so 02-29 is a real day.
    .refine((day) => z.iso.date().safeParse(`2000-${day}`).success, 'Use MM-DD')
    .optional(),
});
const letterSchema = z.object({
  body: z.string().trim().min(1, 'Write your letter first').max(10_000),
  deliverOn: z.iso.date().nullable().default(null),
});
const highlightsSchema = z.object({
  entryIds: z.array(z.uuid()).min(1, 'Choose at least one').max(10),
});

@ApiTags('Magical features')
@ApiBearerAuth()
@Controller()
export class MagicalController {
  constructor(private readonly magical: MagicalRepository) {}

  @Get('magical/time-machine')
  timeMachine(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: daySchema }) { monthDay }: z.infer<typeof daySchema>,
  ) {
    return this.magical.timeMachine(userId, monthDay);
  }

  @Get('magical/recap')
  recap(@CurrentUser() { userId }: Identity) {
    return this.magical.recap(userId);
  }

  @Post('future-letters')
  write(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: letterSchema }) body: z.infer<typeof letterSchema>,
  ) {
    return this.magical.writeLetter(userId, body);
  }

  @Get('future-letters')
  letters(@CurrentUser() { userId }: Identity) {
    return this.magical.letters(userId);
  }

  @Get('future-letters/:id')
  letter(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.magical.letter(userId, id);
  }

  @HttpCode(204)
  @Delete('future-letters/:id')
  removeLetter(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.magical.removeLetter(userId, id);
  }

  @HttpCode(200)
  @Post('share/highlights')
  highlights(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: highlightsSchema }) body: z.infer<typeof highlightsSchema>,
  ) {
    return this.magical.highlights(userId, body.entryIds);
  }
}
