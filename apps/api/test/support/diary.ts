import { randomUUID } from 'node:crypto';
import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import type { Database } from '../../src/database/database.module.js';
import { WorkerModule } from '../../src/worker.module.js';
import { testEnv } from './test-app.js';

type Method = 'get' | 'post' | 'patch' | 'put' | 'delete';
export type TestUser = {
  id: string;
  email: string;
  call: (method: Method, path: string, body?: object) => request.Test;
};

/** Settings that keep the request limits out of the way. */
export const NO_LIMITS = {
  AUTH_RATE_LIMIT_PER_MINUTE: '1000',
  RATE_LIMIT_PER_MINUTE: '5000',
};

export async function register(
  app: INestApplication<App>,
  timezone = 'UTC',
): Promise<TestUser> {
  const email = `${randomUUID()}@example.com`;
  const { body } = await request(app.getHttpServer())
    .post('/v1/auth/register')
    .send({
      displayName: 'Aanya',
      email,
      password: 'correct horse',
      timezone,
    })
    .expect(201);
  return {
    id: body.user.id,
    email,
    call: (method, path, data) => {
      const call = request(app.getHttpServer())
        [method](`/v1/${path}`)
        .set('Authorization', `Bearer ${body.accessToken}`);
      return data ? call.send(data) : call;
    },
  };
}

/** Adds an entry for any day, as the app would have saved it on that day. */
export async function addEntry(
  db: Database,
  userId: string,
  entry: {
    date: string;
    text: string;
    raw?: string;
    mood?: string;
    category?: string;
    milestone?: string;
    learnings?: string[];
  },
): Promise<{ entryId: string; memoryId: string }> {
  const { id: entryId } = await db
    .insertInto('entries')
    .values({
      user_id: userId,
      entry_date: entry.date,
      input_type: 'text',
      raw_text: entry.raw ?? entry.text,
      refined_text: entry.text,
      mood: entry.mood ?? null,
      category: entry.category ?? null,
      is_milestone: Boolean(entry.milestone),
    })
    .returning('id')
    .executeTakeFirstOrThrow();
  const { id: memoryId } = await db
    .insertInto('memories')
    .values({
      user_id: userId,
      entry_id: entryId,
      summary: entry.text,
      learnings: JSON.stringify(entry.learnings ?? []),
    })
    .returning('id')
    .executeTakeFirstOrThrow();
  if (entry.milestone) {
    await db
      .insertInto('milestones')
      .values({
        user_id: userId,
        entry_id: entryId,
        title: entry.milestone,
        occurred_on: entry.date,
      })
      .execute();
  }
  return { entryId, memoryId };
}

/** The real worker, with outside services replaced by fakes. */
export async function startWorker(
  settings: Record<string, string>,
  fakes: [token: symbol, fake: object][] = [],
): Promise<INestApplicationContext> {
  const builder = Test.createTestingModule({
    imports: [WorkerModule.forRoot(testEnv(settings))],
  });
  for (const [token, fake] of fakes) {
    builder.overrideProvider(token).useValue(fake);
  }
  const worker = await builder.compile();
  await worker.init();
  return worker;
}

/** Waits until the user's diary jobs ended. Returns how they ended. */
export function finishedJobs(db: Database, userId: string) {
  return vi.waitFor(
    async () => {
      const jobs = await db
        .selectFrom('jobs')
        .select(['job_type', 'status', 'attempts'])
        .where('user_id', '=', userId)
        .where('job_type', '!=', 'send_email_code')
        .orderBy('created_at')
        .execute();
      expect(jobs.filter((job) => /queued|running/.test(job.status))).toEqual(
        [],
      );
      return jobs;
    },
    { timeout: 20_000, interval: 50 },
  );
}
