import { DynamicModule, Module } from '@nestjs/common';
import { AdaptersModule } from './adapters/adapters.module.js';
import { ConfigModule } from './config/config.module.js';
import type { Env } from './config/env.js';
import { DatabaseModule } from './database/database.module.js';
import { EmailCodesService } from './modules/auth/email-codes.service.js';
import { SendEmailCodeHandler } from './modules/auth/send-email-code.handler.js';
import { CleanupService } from './modules/media/cleanup.service.js';
import { UpdateBiographyHandler } from './modules/biography/update-biography.handler.js';
import { CatchUpService } from './modules/memories/catch-up.service.js';
import { EmbedMemoryHandler } from './modules/memories/embed-memory.handler.js';
import { MemoryJobs } from './modules/memories/memory-jobs.js';
import { HeartbeatService } from './modules/heartbeat/heartbeat.service.js';
import { JobsModule } from './modules/jobs/jobs.module.js';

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
          [SendEmailCodeHandler, EmbedMemoryHandler, UpdateBiographyHandler],
          [EmailCodesService],
        ),
      ],
      providers: [HeartbeatService, CleanupService, MemoryJobs, CatchUpService],
    };
  }
}
