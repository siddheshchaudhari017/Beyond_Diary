import { Body, ConsoleLogger, Controller, Get, Post } from '@nestjs/common';
import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { z } from 'zod';
import { AppError } from '../src/common/app-error.js';
import { Public } from '../src/modules/auth/auth.guard.js';
import { createTestApp } from './support/test-app.js';

const SECRET = 'SECRET-diary-text';
const schema = z.strictObject({
  email: z.email(),
  tags: z.array(z.string().max(3)),
});

@Public()
@Controller('sample')
class SampleController {
  @Post()
  create(@Body({ schema }) body: z.infer<typeof schema>) {
    return body;
  }

  @Get('crash')
  crash() {
    throw new Error(`failed on ${SECRET}`);
  }

  @Get('conflict')
  conflict() {
    throw new AppError('CONFLICT', 'Already saved');
  }
}

describe('errors, limits and logs', () => {
  let app: INestApplication<App>;
  let output = '';

  beforeAll(async () => {
    for (const stream of [process.stdout, process.stderr]) {
      vi.spyOn(stream, 'write').mockImplementation((chunk) => {
        output += String(chunk);
        return true;
      });
    }
    app = await createTestApp({}, [SampleController]);
    app.useLogger(new ConsoleLogger({ colors: false }));
  });

  afterAll(async () => {
    await app.close();
    vi.restoreAllMocks();
  });

  const server = () => request(app.getHttpServer());

  it('lists each invalid field in the documented shape', async () => {
    const response = await server()
      .post('/v1/sample')
      .send({ email: SECRET, tags: ['ok', SECRET] })
      .expect(400);
    expect(response.body).toEqual({
      error: {
        code: 'VALIDATION_ERROR',
        message: expect.any(String),
        details: [
          { field: 'email', issue: expect.any(String) },
          { field: 'tags.1', issue: expect.any(String) },
        ],
        requestId: response.headers['x-request-id'],
      },
    });
    expect(response.text).not.toContain(SECRET);
  });

  it('passes valid input through', () =>
    server()
      .post('/v1/sample')
      .send({ email: 'a@example.com', tags: [] })
      .expect(201, { email: 'a@example.com', tags: [] }));

  it('hides the cause of an unexpected failure', async () => {
    const { body, text } = await server().get('/v1/sample/crash').expect(500);
    expect(body).toMatchObject({ error: { code: 'INTERNAL_ERROR' } });
    expect(text).not.toContain(SECRET);
  });

  it('uses the documented status for known errors', async () => {
    const { body } = await server().get('/v1/sample/conflict').expect(409);
    expect(body).toMatchObject({
      error: { code: 'CONFLICT', message: 'Already saved', details: [] },
    });
  });

  it.each([
    ['broken JSON', `{"text": ${SECRET}`, 400],
    ['an oversized body', JSON.stringify({ a: SECRET.repeat(20_000) }), 413],
  ])('answers %s without repeating it', async (_name, payload, status) => {
    const { body, text } = await server()
      .post('/v1/sample')
      .type('json')
      .send(payload)
      .expect(status);
    expect(body).toMatchObject({ error: { code: 'VALIDATION_ERROR' } });
    expect(text).not.toContain(SECRET);
  });

  it('answers an unknown address', async () => {
    const { body } = await server().get(`/v1/none?q=${SECRET}`).expect(404);
    expect(body).toMatchObject({ error: { code: 'NOT_FOUND' } });
  });

  it('logs every request, and never the private values', async () => {
    const { headers } = await server()
      .get(`/v1/sample/crash?q=${SECRET}`)
      .set('Authorization', `Bearer ${SECRET}`);
    await vi.waitFor(() => {
      const id = headers['x-request-id'];
      expect(output).toContain(`${id} GET /v1/sample/crash 500`);
      expect(output).toContain(`${id} Error`);
    });
    expect(output).not.toContain(SECRET);
  });
});

describe('rate limit', () => {
  it('refuses requests over the configured number', async () => {
    const app = await createTestApp({ RATE_LIMIT_PER_MINUTE: '2' }, [
      SampleController,
    ]);
    const get = () => request(app.getHttpServer()).get('/v1/sample/conflict');
    await get().expect(409);
    await get().expect(409);
    const { body, headers } = await get().expect(429);
    expect(body).toMatchObject({ error: { code: 'RATE_LIMITED' } });
    expect(Number(headers['retry-after'])).toBeGreaterThan(0);
    await app.close();
  });
});

describe('API reference', () => {
  it('describes endpoints and their input outside production', async () => {
    const app = await createTestApp({}, [SampleController]);
    const { body } = await request(app.getHttpServer())
      .get('/docs-json')
      .expect(200);
    expect(body.paths['/ready']).toBeDefined();
    expect(JSON.stringify(body.paths['/v1/sample'])).toContain('email');
    await app.close();
  });

  it('is absent in production', async () => {
    const app = await createTestApp({
      NODE_ENV: 'production',
      PUBLIC_API_BASE_URL: 'https://api.example.com',
      JWT_ACCESS_SECRET: 'x'.repeat(32),
      GROQ_API_KEY: 'x',
      COHERE_API_KEY: 'x',
      R2_ENDPOINT: 'https://r2.example.com',
      R2_ACCESS_KEY_ID: 'x',
      R2_SECRET_ACCESS_KEY: 'x',
      R2_BUCKET: 'x',
      JWT_ACCESS_TTL: '900',
      JWT_REFRESH_TTL: '86400',
      EMAIL_CODE_TTL: '600',
      SMTP_HOST: 'x',
      SMTP_PORT: '587',
      SMTP_USER: 'x',
      SMTP_PASS: 'x',
      SMTP_FROM: 'x@example.com',
      AUTH_RATE_LIMIT_PER_MINUTE: '10',
      RATE_LIMIT_PER_MINUTE: '60',
      JOB_MAX_ATTEMPTS: '3',
    });
    await request(app.getHttpServer()).get('/docs').expect(404);
    await request(app.getHttpServer()).get('/docs-json').expect(404);
    await app.close();
  });

  it('believes a forwarded address only from a trusted proxy', async () => {
    for (const [proxies, second] of [
      ['0', 429],
      ['1', 409],
    ] as const) {
      const app = await createTestApp(
        { RATE_LIMIT_PER_MINUTE: '1', TRUSTED_PROXIES: proxies },
        [SampleController],
      );
      const get = (address: string) =>
        request(app.getHttpServer())
          .get('/v1/sample/conflict')
          .set('X-Forwarded-For', address);
      await get('203.0.113.1').expect(409);
      await get('203.0.113.2').expect(second);
      // The visitor can write anything before the address the proxy adds.
      await get('198.51.100.9, 203.0.113.1').expect(429);
      await app.close();
    }
  });
});

it('answers are never kept in a cache', async () => {
  const app = await createTestApp({}, [SampleController]);
  const { headers } = await request(app.getHttpServer()).get(
    '/v1/sample/conflict',
  );
  expect(headers).toMatchObject({
    'cache-control': 'no-store',
    'x-content-type-options': 'nosniff',
  });
  await app.close();
});
