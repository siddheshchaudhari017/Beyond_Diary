import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { loadEnv } from './config/env.js';
import { run } from './run.js';
import { setupApp } from './setup-app.js';

await run(async () => {
  const env = loadEnv();
  const app = await NestFactory.create(AppModule.forRoot(env), {
    abortOnError: false,
  });
  setupApp(app);
  await app.listen(env.PORT);
});
