import { ConsoleLogger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { loadEnv } from './config/env.js';
import { run } from './run.js';
import { WorkerModule } from './worker.module.js';

await run(async () => {
  const env = loadEnv();
  const worker = await NestFactory.createApplicationContext(
    WorkerModule.forRoot(env),
    {
      abortOnError: false,
      logger: new ConsoleLogger({ json: env.NODE_ENV !== 'development' }),
    },
  );
  worker.enableShutdownHooks();
});
