import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { parseEnv } from '../src/config/env.js';
import { setupApp } from '../src/setup-app.js';

describe('health', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const env = parseEnv({
      NODE_ENV: 'test',
      PUBLIC_API_BASE_URL: 'http://localhost:3000',
      DATABASE_URL: 'postgres://unused:unused@localhost:1/unused',
    });
    const module = await Test.createTestingModule({
      imports: [AppModule.forRoot(env)],
    }).compile();
    app = module.createNestApplication();
    setupApp(app);
    await app.init();
  });

  afterAll(() => app.close());

  it('GET /health answers without sign-in', () =>
    request(app.getHttpServer()).get('/health').expect(200, { status: 'ok' }));

  it('is not duplicated under /v1', () =>
    request(app.getHttpServer()).get('/v1/health').expect(404));
});
