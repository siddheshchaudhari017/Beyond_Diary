import { randomUUID } from 'node:crypto';
import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { SignJWT } from 'jose';
import { sql } from 'kysely';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { MAIL } from '../src/adapters/ports.js';
import type { Database } from '../src/database/database.module.js';
import { WorkerModule } from '../src/worker.module.js';
import { FakeMail } from './support/fake-adapters.js';
import { createTestApp, testEnv } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

const PASSWORD = 'correct horse';

describe('accounts', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  let worker: INestApplicationContext;
  const mail = new FakeMail();

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
    const settings = {
      DATABASE_URL: database.url,
      SOCIAL_LOGIN: 'mock',
      AUTH_RATE_LIMIT_PER_MINUTE: '1000',
      RATE_LIMIT_PER_MINUTE: '1000',
    };
    app = await createTestApp(settings);
    const module = await Test.createTestingModule({
      imports: [WorkerModule.forRoot(testEnv(settings))],
    })
      .overrideProvider(MAIL)
      .useValue(mail)
      .compile();
    worker = await module.init();
  });

  afterAll(async () => {
    await app.close();
    await worker.close();
    await database.drop();
  });

  const post = (path: string, body: object = {}, token?: string) => {
    const call = request(app.getHttpServer()).post(`/v1/auth/${path}`);
    if (token) call.set('Authorization', `Bearer ${token}`);
    return call.send(body);
  };
  const me = (token: string) =>
    request(app.getHttpServer())
      .get('/v1/me')
      .set('Authorization', `Bearer ${token}`);

  async function register(email = `${randomUUID()}@example.com`) {
    const { body } = await post('register', {
      displayName: 'Aanya',
      email,
      password: PASSWORD,
      timezone: 'Asia/Kolkata',
    }).expect(201);
    return body as {
      user: { id: string; email: string };
      accessToken: string;
      refreshToken: string;
    };
  }

  /** The newest code sent to an address, once there are `count` emails. */
  const codeFor = (email: string, count = 1) =>
    vi.waitFor(
      () => {
        const sent = mail.sent.filter((item) => item.to === email);
        expect(sent).toHaveLength(count);
        return /^\d{6}$/m.exec(sent.at(-1)!.text)![0];
      },
      { timeout: 15_000, interval: 50 },
    );
  const otherThan = (code: string) => (code === '111111' ? '222222' : '111111');

  /** Makes the last request look old, as if the user had waited. */
  const wait = (userId: string, interval = '2 minutes') =>
    sql`UPDATE email_codes SET requested_at = requested_at - ${interval}::interval
        WHERE user_id = ${userId}`.execute(db);

  it('keeps every route private except the listed ones', async () => {
    const { body } = await request(app.getHttpServer()).get('/docs-json');
    const open: string[] = [];
    for (const [path, methods] of Object.entries(
      body.paths as Record<string, object>,
    )) {
      for (const method of Object.keys(methods)) {
        const { status } = await request(app.getHttpServer())[
          method as 'get' | 'post'
        ](path);
        if (status !== 401) open.push(`${method} ${path}`);
      }
    }
    expect(open.sort((a, b) => a.localeCompare(b))).toEqual([
      'get /health',
      'get /ready',
      'post /v1/auth/apple',
      'post /v1/auth/forgot-password',
      'post /v1/auth/google',
      'post /v1/auth/login',
      'post /v1/auth/refresh',
      'post /v1/auth/register',
      'post /v1/auth/reset-password',
    ]);
  });

  describe('register and log in', () => {
    it('creates a complete account and signs in (API-01)', async () => {
      const session = await register();
      expect(JSON.stringify(session)).not.toMatch(/password|correct horse/i);
      const { body } = await me(session.accessToken).expect(200);
      expect(body).toEqual({
        id: session.user.id,
        email: session.user.email,
        emailVerified: false,
        displayName: 'Aanya',
        timezone: 'Asia/Kolkata',
        photoUrl: null,
        accountType: 'free',
        stats: { entries: 0, streak: 0, milestones: 0 },
        gamification: { level: 1, xp: 0, xpToNext: null },
      });
      for (const table of ['preferences', 'biographies'] as const) {
        await expect(
          db
            .selectFrom(table)
            .select('user_id')
            .where('user_id', '=', session.user.id)
            .execute(),
        ).resolves.toHaveLength(1);
      }
    });

    it('allows one account per email, even at the same moment (API-02)', async () => {
      const email = `${randomUUID()}@example.com`;
      const results = await Promise.all(
        [email, email.toUpperCase()].map((address) =>
          post('register', {
            displayName: 'A',
            email: address,
            password: PASSWORD,
          }),
        ),
      );
      expect(results.map((r) => r.status).sort((a, b) => a - b)).toEqual([
        201, 409,
      ]);
    });

    it('names invalid fields', async () => {
      const { body } = await post('register', {
        displayName: ' ',
        email: 'nope',
        password: 'short',
        timezone: 'Mars/Base',
      }).expect(400);
      expect(
        body.error.details.map((item: { field: string }) => item.field),
      ).toEqual(['displayName', 'email', 'password', 'timezone']);
    });

    it('does not reveal whether an email exists (API-03, TC-02)', async () => {
      const { user } = await register();
      await post('login', {
        email: user.email.toUpperCase(),
        password: PASSWORD,
      }).expect(200);
      const wrong = await post('login', {
        email: user.email,
        password: 'wrong',
      }).expect(401);
      const unknown = await post('login', {
        email: 'nobody@example.com',
        password: 'wrong',
      }).expect(401);
      expect({ ...wrong.body.error, requestId: '' }).toEqual({
        ...unknown.body.error,
        requestId: '',
      });
    });
  });

  describe('sessions', () => {
    it('replaces the refresh token, and ends the sign-in on reuse (API-04, API-05, TC-33)', async () => {
      const first = await register();
      const { body: phone } = await post('login', {
        email: first.user.email,
        password: PASSWORD,
      });
      const { body: second } = await post('refresh', {
        refreshToken: first.refreshToken,
      }).expect(200);
      await me(second.accessToken).expect(200);

      await post('refresh', { refreshToken: first.refreshToken }).expect(401);
      await post('refresh', { refreshToken: second.refreshToken }).expect(401);
      await me(second.accessToken).expect(401);
      await me(phone.accessToken).expect(200);
    });

    it('accepts only one of two simultaneous refreshes', async () => {
      const { refreshToken } = await register();
      const results = await Promise.all([
        post('refresh', { refreshToken }),
        post('refresh', { refreshToken }),
      ]);
      expect(results.map((r) => r.status).sort((a, b) => a - b)).toEqual([
        200, 401,
      ]);
    });

    it('closes access at once after logout (API-06)', async () => {
      const session = await register();
      await post('logout', {}, session.accessToken).expect(204);
      await me(session.accessToken).expect(401);
      await post('refresh', { refreshToken: session.refreshToken }).expect(401);
    });

    it('refuses a deleted account everywhere (API-07)', async () => {
      const session = await register();
      await db
        .updateTable('users')
        .set({ status: 'deleted' })
        .where('id', '=', session.user.id)
        .execute();
      await me(session.accessToken).expect(401);
      await post('refresh', { refreshToken: session.refreshToken }).expect(401);
      await post('login', {
        email: session.user.email,
        password: PASSWORD,
      }).expect(401);
    });

    it('refuses expired sessions and forged or expired tokens', async () => {
      const session = await register();
      const { sid } = JSON.parse(
        Buffer.from(session.accessToken.split('.')[1]!, 'base64url').toString(),
      ) as { sid: string };
      const sign = (secret: string, expires: string) =>
        new SignJWT({ sid })
          .setProtectedHeader({ alg: 'HS256' })
          .setIssuer('beyond-diary')
          .setSubject(session.user.id)
          .setExpirationTime(expires)
          .sign(new TextEncoder().encode(secret));
      const secret = testEnv().JWT_ACCESS_SECRET;
      const none = `${Buffer.from('{"alg":"none"}').toString('base64url')}.${session.accessToken.split('.')[1]}.`;

      await me(await sign(secret, '1m')).expect(200);
      for (const token of [
        await sign('another-secret-of-sufficient-length', '1m'),
        await sign(secret, '-1m'),
        none,
        session.refreshToken,
      ]) {
        await me(token).expect(401);
      }

      await db
        .updateTable('sessions')
        .set({ expires_at: new Date(0) })
        .where('user_id', '=', session.user.id)
        .execute();
      await me(session.accessToken).expect(401);
      await post('refresh', { refreshToken: session.refreshToken }).expect(401);
    });
  });

  describe('email codes', () => {
    it('verifies the email once, and stores no readable code', async () => {
      const { user, accessToken } = await register();
      const code = await codeFor(user.email);
      const stored = await sql<{ text: string }>`
        SELECT (SELECT string_agg(j::text, '') FROM jobs j)
            || (SELECT string_agg(b::text, '') FROM pgboss.job b)
            || (SELECT string_agg(c::text, '') FROM email_codes c
                WHERE user_id = ${user.id}) AS text
      `.execute(db);
      expect(stored.rows[0]!.text).toContain(user.id);
      expect(stored.rows[0]!.text).not.toContain(`"${code}"`);
      expect(stored.rows[0]!.text).not.toContain(`,${code},`);

      await post('verify-email', { code: otherThan(code) }, accessToken).expect(
        400,
      );
      await post('verify-email', { code }, accessToken).expect(204);
      expect((await me(accessToken)).body.emailVerified).toBe(true);
      await post('verify-email', { code }, accessToken).expect(400);
    });

    it("refuses another user's code", async () => {
      const owner = await register();
      const stranger = await register();
      const code = await codeFor(owner.user.email);
      await codeFor(stranger.user.email);
      await post('verify-email', { code }, stranger.accessToken).expect(400);
      await post('verify-email', { code }, owner.accessToken).expect(204);
    });

    it('stops accepting a code after five wrong tries, or when it expires', async () => {
      const { user, accessToken } = await register();
      const code = await codeFor(user.email);
      for (let i = 0; i < 5; i++) {
        await post(
          'verify-email',
          { code: otherThan(code) },
          accessToken,
        ).expect(400);
      }
      await post('verify-email', { code }, accessToken).expect(400);

      await wait(user.id);
      await post('verify-email/resend', {}, accessToken).expect(202);
      const second = await codeFor(user.email, 2);
      await db
        .updateTable('email_codes')
        .set({ expires_at: new Date(0) })
        .where('user_id', '=', user.id)
        .execute();
      await post('verify-email', { code: second }, accessToken).expect(400);
    });

    it('limits how often codes are sent', async () => {
      const { user, accessToken } = await register();
      const resend = () => post('verify-email/resend', {}, accessToken);
      await resend().expect(429);
      for (let i = 0; i < 4; i++) {
        await wait(user.id);
        await resend().expect(202);
      }
      await wait(user.id);
      await resend().expect(429);
      await sql`UPDATE email_codes SET hour_started_at = now() - interval '2 hours'
                WHERE user_id = ${user.id}`.execute(db);
      await resend().expect(202);
    });

    it('resets the password and signs out every device', async () => {
      const { user, accessToken, refreshToken } = await register();
      await codeFor(user.email);
      await post('forgot-password', { email: user.email }).expect(202);
      const code = await codeFor(user.email, 2);
      const reset = (value: string, email = user.email) =>
        post('reset-password', {
          email,
          code: value,
          newPassword: 'a new password',
        });
      // A reset code is not a verification code.
      await post('verify-email', { code }, accessToken).expect(400);
      await reset(otherThan(code)).expect(400);
      await reset(code, 'nobody@example.com').expect(400);
      await me(accessToken).expect(200);

      await reset(code).expect(204);
      await me(accessToken).expect(401);
      await post('refresh', { refreshToken }).expect(401);
      await post('login', { email: user.email, password: PASSWORD }).expect(
        401,
      );
      const { body } = await post('login', {
        email: user.email,
        password: 'a new password',
      }).expect(200);
      expect(body.user.emailVerified).toBe(true);
      await reset(code).expect(400);
    });

    it('answers the same for an unknown email, and sends nothing', async () => {
      const before = await db.selectFrom('jobs').select('id').execute();
      const { text } = await post('forgot-password', {
        email: 'nobody@example.com',
      }).expect(202);
      expect(text).toBe('');
      const after = await db.selectFrom('jobs').select('id').execute();
      expect(after).toHaveLength(before.length);
    });
  });

  describe('Google and Apple (mock)', () => {
    it('creates one account and returns to it', async () => {
      const google = () => post('google', { idToken: 'mock-google' });
      const { body: first } = await google().expect(200);
      const { body: second } = await google().expect(200);
      expect(second.user).toEqual(first.user);
      expect(first.user.emailVerified).toBe(true);
      await me(second.accessToken).expect(200);
      await post('google', { idToken: 'mock-apple' }).expect(401);

      // There is no password to reset.
      await post('forgot-password', { email: first.user.email }).expect(202);
      await post('login', {
        email: first.user.email,
        password: PASSWORD,
      }).expect(401);
      await expect(
        db
          .selectFrom('email_codes')
          .select('user_id')
          .where('user_id', '=', first.user.id)
          .execute(),
      ).resolves.toEqual([]);
    });

    it('never joins an existing account by email', async () => {
      await register('apple.test@example.com');
      const { body } = await post('apple', { idToken: 'mock-apple' }).expect(
        409,
      );
      expect(body.error.code).toBe('CONFLICT');
    });

    it('is closed when not configured', async () => {
      const closed = await createTestApp({ DATABASE_URL: database.url });
      await request(closed.getHttpServer())
        .post('/v1/auth/google')
        .send({ idToken: 'mock-google' })
        .expect(503);
      await closed.close();
    });
  });

  describe('profile', () => {
    it('changes only the signed-in user, and only allowed fields (API-08)', async () => {
      const owner = await register();
      const stranger = await register();
      const { body } = await request(app.getHttpServer())
        .patch('/v1/me')
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({
          displayName: 'Aanya S',
          id: stranger.user.id,
          userId: stranger.user.id,
          email: 'taken@example.com',
        })
        .expect(200);
      expect(body).toMatchObject({
        id: owner.user.id,
        displayName: 'Aanya S',
        email: owner.user.email,
        timezone: 'Asia/Kolkata',
      });
      expect((await me(stranger.accessToken)).body.displayName).toBe('Aanya');
      await request(app.getHttpServer())
        .patch('/v1/me')
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({})
        .expect(400);
    });
  });

  it('limits password attempts more tightly than other requests', async () => {
    const limited = await createTestApp({
      DATABASE_URL: database.url,
      AUTH_RATE_LIMIT_PER_MINUTE: '2',
    });
    const login = () =>
      request(limited.getHttpServer())
        .post('/v1/auth/login')
        .send({ email: 'nobody@example.com', password: 'x' });
    await login().expect(401);
    await login().expect(401);
    await login().expect(429);
    for (let i = 0; i < 4; i++) {
      await request(limited.getHttpServer()).get('/v1/me').expect(401);
    }
    await limited.close();
  });
});
