import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { InsightsService } from './insights.service.js';
import { PERIODS } from './period.js';

const periodSchema = z.object({
  period: z.enum(PERIODS).default('this_month'),
});
type PeriodQuery = z.infer<typeof periodSchema>;

@ApiTags('Insights')
@ApiBearerAuth()
@Controller()
export class InsightsController {
  constructor(private readonly service: InsightsService) {}

  @Get('insights')
  insights(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: periodSchema }) { period }: PeriodQuery,
  ) {
    return this.service.insights(userId, period);
  }

  @Get('mood')
  mood(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: periodSchema }) { period }: PeriodQuery,
  ) {
    return this.service.mood(userId, period);
  }
}
