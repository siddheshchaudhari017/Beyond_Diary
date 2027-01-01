import { ConsoleLogger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { Env } from './config/env.js';
import { WorkerModule } from './worker.module.js';

/** Runs background jobs: in a process of its own, or beside a small API. */
export async function startWorker(env: Env): Promise<void> {
  const worker = await NestFactory.createApplicationContext(
    WorkerModule.forRoot(env),
    {
      abortOnError: false,
      logger: new ConsoleLogger({ json: env.NODE_ENV !== 'development' }),
    },
  );
  worker.enableShutdownHooks();
}
