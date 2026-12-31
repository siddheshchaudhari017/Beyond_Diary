import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { CaptureService } from './capture.service.js';

const words = z.string().trim().max(10_000, 'Use at most 10,000 characters');
const answer = z.string().trim().max(2_000).optional();
const language = z
  .string()
  .regex(/^[a-z]{2,3}$/)
  .optional();

const previewSchema = z.discriminatedUnion('inputType', [
  z.object({
    inputType: z.literal('text'),
    text: words.default(''),
    language,
    prompts: z
      .object({ smile: answer, toughest: answer, learned: answer })
      .optional(),
  }),
  z.object({
    inputType: z.literal('voice'),
    audioObjectKey: z.string().max(300),
    language,
  }),
]);
export type PreviewRequest = z.infer<typeof previewSchema>;

@ApiTags('Entries')
@ApiBearerAuth()
@Controller('entries')
export class CaptureController {
  constructor(private readonly capture: CaptureService) {}

  @LimitTightly()
  @HttpCode(200)
  @Post('preview')
  preview(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: previewSchema }) body: PreviewRequest,
  ) {
    return this.capture.preview(userId, body);
  }
}
