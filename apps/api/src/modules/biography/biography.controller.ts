import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { LimitTightly } from '../../common/limits.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { BiographyRepository } from './biography.repository.js';

const editSchema = z
  .object({
    title: z.string().trim().min(1, 'Write a title').max(120),
    content: z.string().trim().min(1, 'Write something first').max(100_000),
  })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Nothing to change');

/** With the words, the app can count the pages that it will show. */
const chaptersSchema = z.object({ content: z.stringbool().default(false) });

const regenerateSchema = z.object({
  chapterId: z.uuid().nullable().default(null),
  includeEdited: z.boolean().default(false),
});

/** Reading is free for everyone. */
@ApiTags('Biography')
@ApiBearerAuth()
@Controller('biography')
export class BiographyController {
  constructor(private readonly biography: BiographyRepository) {}

  @Get()
  overview(@CurrentUser() { userId }: Identity) {
    return this.biography.overview(userId);
  }

  @Get('chapters')
  chapters(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: chaptersSchema })
    { content }: z.infer<typeof chaptersSchema>,
  ) {
    return this.biography.chapters(userId, content);
  }

  @Get('chapters/:id')
  chapter(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    return this.biography.chapter(userId, id);
  }

  @Patch('chapters/:id')
  async edit(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
    @Body({ schema: editSchema }) body: z.infer<typeof editSchema>,
  ) {
    await this.biography.edit(userId, id, body);
    return this.biography.chapter(userId, id);
  }

  @LimitTightly()
  @HttpCode(202)
  @Post('regenerate')
  regenerate(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: regenerateSchema }) body: z.infer<typeof regenerateSchema>,
  ) {
    return this.biography.regenerate(userId, body);
  }
}
