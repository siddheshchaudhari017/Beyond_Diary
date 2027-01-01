import { DynamicModule, Module } from '@nestjs/common';
import { AdaptersModule } from './adapters/adapters.module.js';
import { ConfigModule } from './config/config.module.js';
import type { Env } from './config/env.js';
import { DatabaseModule } from './database/database.module.js';
import { PurgeService } from './modules/account/purge.service.js';
import { EmailCodesService } from './modules/auth/email-codes.service.js';
import { SendEmailCodeHandler } from './modules/auth/send-email-code.handler.js';
import { BillingService } from './modules/billing/billing.service.js';
import { UpdateBiographyHandler } from './modules/biography/update-biography.handler.js';
import { ExportBookHandler } from './modules/exports/export-book.handler.js';
import { ExportDataHandler } from './modules/exports/export-data.handler.js';
import { FinishExport } from './modules/exports/finish-export.js';
import { HeartbeatService } from './modules/heartbeat/heartbeat.service.js';
import { InsightsService } from './modules/insights/insights.service.js';
import { MotivationService } from './modules/insights/motivation.service.js';
import { RefreshMotivationHandler } from './modules/insights/refresh-motivation.handler.js';
import { RefreshInsightHandler } from './modules/insights/refresh-insight.handler.js';
import { JobsModule } from './modules/jobs/jobs.module.js';
import { CleanupService } from './modules/media/cleanup.service.js';
import { CatchUpService } from './modules/memories/catch-up.service.js';
import { EmbedMemoryHandler } from './modules/memories/embed-memory.handler.js';
import { MemoryJobs } from './modules/memories/memory-jobs.js';
import { ReminderScheduler } from './modules/reminders/reminder-scheduler.service.js';
import { SendReminderHandler } from './modules/reminders/send-reminder.handler.js';

@Module({})
export class WorkerModule {
  static forRoot(env: Env): DynamicModule {
    return {
      module: WorkerModule,
      imports: [
        ConfigModule.forRoot(env),
        DatabaseModule,
        AdaptersModule,
        JobsModule.forWorker(
          [
            SendEmailCodeHandler,
            EmbedMemoryHandler,
            UpdateBiographyHandler,
            RefreshInsightHandler,
            RefreshMotivationHandler,
            SendReminderHandler,
            ExportBookHandler,
            ExportDataHandler,
          ],
          [
            EmailCodesService,
            InsightsService,
            MotivationService,
            BillingService,
            FinishExport,
          ],
        ),
      ],
      providers: [
        HeartbeatService,
        MemoryJobs,
        // Work that repeats
        CatchUpService,
        ReminderScheduler,
        CleanupService,
        PurgeService,
      ],
    };
  }
}
