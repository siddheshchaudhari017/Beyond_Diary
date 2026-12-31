import { DynamicModule, Module } from '@nestjs/common';
import { JOB_HANDLERS } from './job-handler.js';
import type { JobHandler } from './job-handler.js';
import {
  DEFAULT_QUEUE_SETTINGS,
  JobQueue,
  QUEUE_OPTIONS,
} from './job-queue.js';
import type { QueueSettings } from './job-queue.js';
import { JobRunner } from './job-runner.js';
import { JobsRepository } from './jobs.repository.js';

@Module({})
export class JobsModule {
  /** Runs jobs. Later sprints add their handlers in the worker module. */
  static forWorker(
    handlers: JobHandler[],
    settings: Partial<QueueSettings> = {},
  ): DynamicModule {
    return {
      module: JobsModule,
      providers: [
        JobQueue,
        JobRunner,
        JobsRepository,
        { provide: JOB_HANDLERS, useValue: handlers },
        {
          provide: QUEUE_OPTIONS,
          useValue: { ...DEFAULT_QUEUE_SETTINGS, supervise: true, ...settings },
        },
      ],
      exports: [JobQueue, JobsRepository],
    };
  }
}
