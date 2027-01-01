import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { z } from 'zod';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { InsightsService } from './insights.service.js';
import { MotivationService } from './motivation.service.js';
import { ALL_TIME, PERIODS } from './period.js';

const periodSchema = z.object({
  period: z.enum(PERIODS).default('this_month'),
});
type PeriodQuery = z.infer<typeof periodSchema>;

const moodPeriodSchema = z.object({
  period: z.enum([...PERIODS, ALL_TIME]).default('this_month'),
});
type MoodPeriodQuery = z.infer<typeof moodPeriodSchema>;

@ApiTags('Insights')
@ApiBearerAuth()
@Controller()
export class InsightsController {
  constructor(
    private readonly service: InsightsService,
    private readonly motivations: MotivationService,
  ) {}

  @Get('insights')
  insights(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: periodSchema }) { period }: PeriodQuery,
  ) {
    return this.service.insights(userId, period);
  }

  /** What the character on the Home page says and does. */
  @Get('insights/motivation')
  motivation(@CurrentUser() { userId }: Identity) {
    return this.motivations.motivation(userId);
  }

  @Get('mood')
  mood(
    @CurrentUser() { userId }: Identity,
    @Query({ schema: moodPeriodSchema }) { period }: MoodPeriodQuery,
  ) {
    return this.service.mood(userId, period);
  }
}
