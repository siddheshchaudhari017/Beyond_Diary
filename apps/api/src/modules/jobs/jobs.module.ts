import { DynamicModule, Module, Provider, Type } from '@nestjs/common';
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

const shared = (settings: QueueSettings): Provider[] => [
  JobQueue,
  JobsRepository,
  { provide: QUEUE_OPTIONS, useValue: settings },
];

@Module({})
export class JobsModule {
  /** Adds jobs, but does not run them. */
  static forApi(): DynamicModule {
    return {
      module: JobsModule,
      providers: shared(DEFAULT_QUEUE_SETTINGS),
      exports: [JobQueue, JobsRepository],
    };
  }

  /** Runs jobs. `providers` holds what the handlers depend on. */
  static forWorker(
    handlers: Type<JobHandler>[],
    providers: Provider[] = [],
    settings: Partial<QueueSettings> = {},
  ): DynamicModule {
    return {
      module: JobsModule,
      providers: [
        ...shared({ ...DEFAULT_QUEUE_SETTINGS, supervise: true, ...settings }),
        JobRunner,
        ...handlers,
        ...providers,
        {
          provide: JOB_HANDLERS,
          useFactory: (...instances: JobHandler[]) => instances,
          inject: handlers,
        },
      ],
      exports: [JobQueue, JobsRepository],
    };
  }
}
