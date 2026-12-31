import type { INestApplication } from '@nestjs/common';

/** Shared by the real server and the API tests, so both behave the same. */
export function setupApp(app: INestApplication): void {
  app.setGlobalPrefix('v1', { exclude: ['health', 'ready'] });
  app.enableShutdownHooks();
}
