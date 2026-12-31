import { DynamicModule, Module } from '@nestjs/common';
import { ConfigModule } from './config/config.module.js';
import type { Env } from './config/env.js';
import { DatabaseModule } from './database/database.module.js';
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
        JobsModule.forWorker([]),
      ],
      providers: [HeartbeatService],
    };
  }
}
