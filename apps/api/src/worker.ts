import { NestFactory } from '@nestjs/core';
import { loadEnv } from './config/env.js';
import { run } from './run.js';
import { WorkerModule } from './worker.module.js';

await run(async () => {
  const worker = await NestFactory.createApplicationContext(
    WorkerModule.forRoot(loadEnv()),
    { abortOnError: false },
  );
  worker.enableShutdownHooks();
});
