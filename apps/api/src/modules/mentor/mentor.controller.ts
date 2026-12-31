import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { MentorService } from './mentor.service.js';

const messageSchema = z.object({
  message: z
    .string()
    .trim()
    .min(1, 'Write a question first')
    .max(1000, 'Use at most 1,000 characters'),
});

@ApiTags('Insights')
@ApiBearerAuth()
@Controller('mentor')
export class MentorController {
  constructor(private readonly mentor: MentorService) {}

  @LimitTightly()
  @HttpCode(200)
  @Post('messages')
  message(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: messageSchema }) { message }: z.infer<typeof messageSchema>,
  ) {
    return this.mentor.answer(userId, message);
  }
}
