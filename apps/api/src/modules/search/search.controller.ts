import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { SearchService } from './search.service.js';

const searchSchema = z.object({
  query: z
    .string()
    .trim()
    .min(1, 'Write what you are looking for')
    .max(500, 'Use at most 500 characters'),
  limit: z.number().int().min(1).max(50).default(10),
  from: z.iso.date().nullish(),
  to: z.iso.date().nullish(),
});

@ApiTags('Search')
@ApiBearerAuth()
@Controller('search')
export class SearchController {
  constructor(private readonly searching: SearchService) {}

  @HttpCode(200)
  @Post()
  search(
    @CurrentUser() { userId }: Identity,
    @Body({ schema: searchSchema }) body: z.infer<typeof searchSchema>,
  ) {
    return this.searching.search(userId, body);
  }
}
