import { Logger } from '@nestjs/common';
import type { INestApplicationContext, Type } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { sql } from 'kysely';
import request from 'supertest';
import { ConfigModule } from '../src/config/config.module.js';
import { DatabaseModule } from '../src/database/database.module.js';
import type { Database } from '../src/database/database.module.js';
import { writeForActiveUser } from '../src/modules/jobs/job-handler.js';
import type {
  JobContext,
  JobHandler,
} from '../src/modules/jobs/job-handler.js';
import { JobQueue } from '../src/modules/jobs/job-queue.js';
import type { NewJob } from '../src/modules/jobs/job-queue.js';
import { JobRunner } from '../src/modules/jobs/job-runner.js';
import { JobsModule } from '../src/modules/jobs/jobs.module.js';
import { JobsRepository } from '../src/modules/jobs/jobs.repository.js';
import { expectOwnerOnly } from './support/ownership.js';
import { createTestApp, testEnv } from './support/test-app.js';
import { createTestDatabase, createUser } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

const SECRET = 'SECRET-diary-text';

describe('jobs', () => {
  let database: TestDatabase;
  let db: Database;
  let userId: string;
  const workers: INestApplicationContext[] = [];
  const logs: string[] = [];

  beforeAll(async () => {
    for (const level of ['log', 'warn', 'error'] as const) {
      vi.spyOn(Logger.prototype, level).mockImplementation((message) => {
        logs.push(String(message));
      });
    }
    database = await createTestDatabase();
    db = database.db;
  });
  beforeEach(async () => {
    userId = await createUser(db);
  });
  afterEach(async () => {
    await Promise.all(workers.splice(0).map((worker) => worker.close()));
  });
  afterAll(async () => {
    await database.drop();
    vi.restoreAllMocks();
  });

  async function startWorker(...handlers: JobHandler[]) {
    const env = testEnv({ DATABASE_URL: database.url, JOB_MAX_ATTEMPTS: '2' });
    const worker = await NestFactory.createApplicationContext(
      {
        module: class TestWorker {},
        imports: [
          ConfigModule.forRoot(env),
          DatabaseModule,
          JobsModule.forWorker(
            handlers.map(
              (instance) =>
                class {
                  constructor() {
                    return instance;
                  }
                } as Type<JobHandler>,
            ),
            [],
            { retryDelaySeconds: 0 },
          ),
        ],
      },
      { logger: false, abortOnError: false },
    );
    workers.push(worker);
    return worker;
  }

  const handler = (
    type: string,
    run: (job: JobContext) => Promise<void> = async () => {},
  ) => ({ type, run: vi.fn(run) });

  const enqueue = (worker: INestApplicationContext, job: Partial<NewJob>) =>
    db
      .transaction()
      .execute((trx) =>
        worker
          .get(JobQueue)
          .enqueue(trx, { type: 'x', userId, payload: {}, ...job }),
      );

  const row = (id: string) =>
    db
      .selectFrom('jobs')
      .select(['status', 'attempts', 'last_error'])
      .where('id', '=', id)
      .executeTakeFirstOrThrow();

  const expectRow = (id: string, expected: object) =>
    vi.waitFor(async () => expect(await row(id)).toMatchObject(expected), {
      timeout: 15_000,
      interval: 100,
    });

  it('runs a job once and records success', async () => {
    const job = handler('ok');
    const worker = await startWorker(job);
    const id = await enqueue(worker, { type: 'ok', payload: { memoryId: 1 } });
    await expectRow(id, { status: 'succeeded', attempts: 1, last_error: null });
    expect(job.run).toHaveBeenCalledExactlyOnceWith({
      jobId: id,
      userId,
      payload: { memoryId: 1 },
    });
  });

  it('retries, then reports failure without storing or logging the message', async () => {
    let calls = 0;
    const flaky = handler('flaky', async () => {
      if (++calls === 1) throw new Error(SECRET);
    });
    const broken = handler('broken', async () => {
      throw new Error(SECRET);
    });
    const worker = await startWorker(flaky, broken);
    const [recovers, fails] = await Promise.all([
      enqueue(worker, { type: 'flaky' }),
      enqueue(worker, { type: 'broken' }),
    ]);
    await expectRow(recovers, { status: 'succeeded', attempts: 2 });
    await expectRow(fails, {
      status: 'failed',
      attempts: 2,
      last_error: 'JOB_ERROR',
    });

    const boss = await worker.get(JobQueue).boss();
    const stored = await boss.getJobById('broken', fails);
    expect(JSON.stringify(stored)).not.toContain(SECRET);
    expect(logs.join('\n')).toContain(`broken ${fails} attempt 1 failed`);
    expect(logs.join('\n')).not.toContain(SECRET);
  });

  it('starts quickly and works through a backlog without pauses', async () => {
    const worker = await startWorker(handler('many'));
    const started = performance.now();
    const ids = await Promise.all(
      Array.from({ length: 25 }, () => enqueue(worker, { type: 'many' })),
    );
    await Promise.all(ids.map((id) => expectRow(id, { status: 'succeeded' })));
    expect(performance.now() - started).toBeLessThan(10_000);
  });

  it('creates one job for one key, even when requested together', async () => {
    const job = handler('once');
    const worker = await startWorker(job);
    const ids = await Promise.all(
      [1, 2, 3].map(() =>
        enqueue(worker, { type: 'once', idempotencyKey: `once:${userId}` }),
      ),
    );
    expect(new Set(ids).size).toBe(1);
    await expectRow(ids[0]!, { status: 'succeeded', attempts: 1 });
    expect(job.run).toHaveBeenCalledTimes(1);
  });

  it('adds no job when the surrounding change is undone', async () => {
    const worker = await startWorker(handler('undone'));
    await expect(
      db.transaction().execute(async (trx) => {
        await worker
          .get(JobQueue)
          .enqueue(trx, { type: 'undone', userId, payload: {} });
        throw new Error('undo');
      }),
    ).rejects.toThrow('undo');
    const boss = await worker.get(JobQueue).boss();
    await expect(boss.findJobs('undone')).resolves.toEqual([]);
    await expect(
      db.selectFrom('jobs').where('user_id', '=', userId).selectAll().execute(),
    ).resolves.toEqual([]);
  });

  it('finishes a job left behind by a crashed worker', async () => {
    const job = handler('crash');
    const starter = await startWorker(); // knows the queue, does not run it
    const id = await enqueue(starter, { type: 'crash' });

    // Take the job as a worker would, then never answer.
    const boss = await starter.get(JobQueue).boss();
    await expect(boss.fetch('crash')).resolves.toHaveLength(1);
    await db
      .updateTable('jobs')
      .set({ status: 'running', attempts: 1 })
      .where('id', '=', id)
      .execute();
    await sql`
      UPDATE pgboss.job SET heartbeat_on = now() - interval '1 hour'
      WHERE name = 'crash'
    `.execute(db);
    await boss.supervise('crash');

    await startWorker(job);
    await expectRow(id, { status: 'succeeded', attempts: 2 });
    expect(job.run).toHaveBeenCalledTimes(1);
  });

  it('does not repeat a finished job that is delivered again', async () => {
    const job = handler('again');
    const worker = await startWorker(job);
    const id = await enqueue(worker, { type: 'again' });
    await expectRow(id, { status: 'succeeded' });
    await worker.get(JobRunner).run(job, id);
    expect(job.run).toHaveBeenCalledTimes(1);
  });

  it('skips jobs of a deleted account and refuses its late writes', async () => {
    const job = handler('deleted');
    const worker = await startWorker(job);
    await db
      .updateTable('users')
      .set({ status: 'deleted' })
      .where('id', '=', userId)
      .execute();
    const id = await enqueue(worker, { type: 'deleted' });
    await expectRow(id, { status: 'failed', last_error: 'USER_INACTIVE' });
    expect(job.run).not.toHaveBeenCalled();

    const write = vi.fn(async () => {});
    await expect(writeForActiveUser(db, userId, write)).rejects.toThrow();
    expect(write).not.toHaveBeenCalled();
  });

  it('tells monitoring when jobs wait too long', async () => {
    await db.deleteFrom('jobs').execute();
    const app = await createTestApp({ DATABASE_URL: database.url });
    try {
      const check = () => request(app.getHttpServer()).get('/health/jobs');
      const waiting = (minutes: number) =>
        db
          .insertInto('jobs')
          .values({
            user_id: userId,
            job_type: 'monitored',
            status: 'queued',
            run_after: new Date(Date.now() - minutes * 60_000),
          })
          .execute();
      await waiting(5);
      await waiting(-60);
      await check().expect(200, { status: 'ok' });
      await waiting(15);
      const { text } = await check().expect(503);
      expect(text).not.toContain(userId);
    } finally {
      await app.close();
      await db.deleteFrom('jobs').execute();
    }
  });

  describe('ownership kit', () => {
    it('passes the real query and catches one without an owner filter', async () => {
      const worker = await startWorker();
      const id = await enqueue(worker, { type: 'owned' });
      const users = { owner: userId, stranger: await createUser(db) };
      const jobs = worker.get(JobsRepository);

      await expectOwnerOnly(users, (user) => jobs.find(user, id));
      await expect(
        expectOwnerOnly(users, () =>
          db
            .selectFrom('jobs')
            .select('id')
            .where('id', '=', id)
            .executeTakeFirst(),
        ),
      ).rejects.toThrow(/stranger/);
      await expect(
        expectOwnerOnly(users, async () => undefined),
      ).rejects.toThrow(/owner could not/);
    });
  });
});
