import { randomBytes } from 'node:crypto';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module.js';
import { ConfigError, loadEnv } from '../config/env.js';
import { DATABASE } from '../database/database.module.js';
import type { Database } from '../database/database.module.js';
import { AuthService } from '../modules/auth/auth.service.js';
import { hashPassword } from '../modules/auth/password.js';
import { GamificationService } from '../modules/gamification/gamification.service.js';
import { MemoryJobs } from '../modules/memories/memory-jobs.js';
import { run } from '../run.js';
import { DEMO_DIARY } from './demo-diary.js';
import { fillDiary } from './fill-diary.js';

const EMAIL = 'demo.diary@example.com';

/**
 * `npm run seed`: a test account with half a year of invented entries, for
 * trying the app. Only this one account is ever touched.
 */
await run(async () => {
  const env = loadEnv();
  if (env.NODE_ENV !== 'development') {
    throw new ConfigError(['Demo data is for development only']);
  }
  const app = await NestFactory.createApplicationContext(
    AppModule.forRoot(env),
    { abortOnError: false, logger: ['error', 'warn'] },
  );
  try {
    const db = app.get<Database>(DATABASE);
    const password = `demo-${randomBytes(6).toString('hex')}`;
    const existing = await db
      .selectFrom('users')
      .select('id')
      .where('email', '=', EMAIL)
      .where('status', '=', 'active')
      .executeTakeFirst();
    if (existing) {
      await db
        .updateTable('users')
        .set({ password_hash: await hashPassword(password) })
        .where('id', '=', existing.id)
        .execute();
      console.log('The demo account is already there. It has a new password.');
    } else {
      await app.get(AuthService, { strict: false }).register({
        displayName: 'Demo Diary',
        email: EMAIL,
        password,
        timezone: Intl.DateTimeFormat().resolvedOptions().timeZone,
      });
      const { id } = await db
        .updateTable('users')
        .set({
          email_verified_at: new Date(),
          setup_completed_at: new Date(),
        })
        .where('email', '=', EMAIL)
        .where('status', '=', 'active')
        .returning('id')
        .executeTakeFirstOrThrow();
      await fillDiary(
        {
          db,
          gamification: app.get(GamificationService, { strict: false }),
          jobs: app.get(MemoryJobs, { strict: false }),
        },
        id,
        DEMO_DIARY,
      );
      console.log(
        `Added ${DEMO_DIARY.length} entries. The worker now writes the book.`,
      );
    }
    console.log(`Log in with\n  ${EMAIL}\n  ${password}`);
  } finally {
    await app.close();
  }
});
