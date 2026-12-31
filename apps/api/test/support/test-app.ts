import type { INestApplication, Type } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import type { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { parseEnv } from '../../src/config/env.js';
import { setupApp } from '../../src/setup-app.js';

/** An address where nothing listens. */
export const NO_DATABASE = 'postgres://unused:unused@127.0.0.1:1/unused';

export const testEnv = (settings: Record<string, string> = {}) =>
  parseEnv({
    NODE_ENV: 'test',
    PUBLIC_API_BASE_URL: 'http://localhost:3000',
    DATABASE_URL: NO_DATABASE,
    ...settings,
  });

/** The real application, optionally with extra test-only controllers. */
export async function createTestApp(
  settings: Record<string, string> = {},
  controllers: Type[] = [],
): Promise<INestApplication<App>> {
  const module = await Test.createTestingModule({
    imports: [AppModule.forRoot(testEnv(settings))],
    controllers,
  }).compile();
  const app = module.createNestApplication<INestApplication<App>>();
  setupApp(app);
  await app.init();
  return app;
}
