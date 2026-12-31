import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { createTestApp } from './support/test-app.js';

describe('health', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    app = await createTestApp({ RATE_LIMIT_PER_MINUTE: '1' });
  });

  afterAll(() => app.close());

  it('GET /health answers without sign-in or database, and is never limited', async () => {
    for (let i = 0; i < 3; i++) {
      await request(app.getHttpServer())
        .get('/health')
        .expect(200, { status: 'ok' });
    }
  });

  it('is not duplicated under /v1', () =>
    request(app.getHttpServer()).get('/v1/health').expect(404));

  it('GET /ready reports a database that is down', async () => {
    const { body } = await request(app.getHttpServer())
      .get('/ready')
      .expect(503);
    expect(body).toMatchObject({ error: { code: 'SERVICE_UNAVAILABLE' } });
    await request(app.getHttpServer()).get('/health/jobs').expect(503);
  });
});
