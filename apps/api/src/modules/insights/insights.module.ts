import { Module } from '@nestjs/common';
import { JobsModule } from '../jobs/jobs.module.js';
import { InsightsController } from './insights.controller.js';
import { InsightsService } from './insights.service.js';
import { MotivationService } from './motivation.service.js';

@Module({
  imports: [JobsModule.forApi()],
  controllers: [InsightsController],
  providers: [InsightsService, MotivationService],
})
export class InsightsModule {}
