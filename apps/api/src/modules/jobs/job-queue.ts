import {
  BeforeApplicationShutdown,
  Inject,
  Injectable,
  Logger,
} from '@nestjs/common';
import type { Transaction } from 'kysely';
import { fromKysely, PgBoss } from 'pg-boss';
import { describeError } from '../../common/describe-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import type { DB, JsonObject } from '../../database/schema.generated.js';

/** Receives jobs that used up every attempt, including crashed ones. */
export const FAILED_QUEUE = 'failed_jobs';

export const QUEUE_OPTIONS = Symbol('QUEUE_OPTIONS');
export type QueueSettings = {
  /** True in the worker, which retries, expires and cleans up jobs. */
  supervise: boolean;
  /** A running job silent for longer is taken over by another worker. */
  heartbeatSeconds: number;
  retryDelaySeconds: number;
};
export const DEFAULT_QUEUE_SETTINGS: QueueSettings = {
  supervise: false,
  heartbeatSeconds: 60,
  retryDelaySeconds: 5,
};

export type NewJob = {
  type: string;
  userId: string;
  /** IDs and options only. Never diary text. */
  payload: JsonObject;
  /** A second job with the same key is not created. */
  idempotencyKey?: string;
};

@Injectable()
export class JobQueue implements BeforeApplicationShutdown {
  private readonly logger = new Logger('JobQueue');
  private readonly queues = new Map<string, Promise<void>>();
  private started?: Promise<PgBoss>;

  constructor(
    @Inject(ENV) private readonly env: Env,
    @Inject(QUEUE_OPTIONS) private readonly settings: QueueSettings,
  ) {}

  /**
   * Adds a job inside the caller's transaction, so the job exists only if the
   * change that needs it was saved. Returns the job's ID.
   */
  async enqueue(trx: Transaction<DB>, job: NewJob): Promise<string> {
    await this.ensureQueue(job.type);
    const created = await trx
      .insertInto('jobs')
      .values({
        user_id: job.userId,
        job_type: job.type,
        payload: job.payload,
        idempotency_key: job.idempotencyKey ?? null,
      })
      .onConflict((conflict) =>
        conflict
          .column('idempotency_key')
          .where('idempotency_key', 'is not', null)
          .doNothing(),
      )
      .returning('id')
      .executeTakeFirst();

    if (!created) {
      const existing = await trx
        .selectFrom('jobs')
        .select('id')
        .where('idempotency_key', '=', job.idempotencyKey ?? null)
        .where('user_id', '=', job.userId)
        .executeTakeFirstOrThrow();
      return existing.id;
    }

    const boss = await this.boss();
    await boss.send(
      job.type,
      { jobId: created.id },
      { id: created.id, db: fromKysely(trx) },
    );
    return created.id;
  }

  /** Connects on first use, so the API can start while the database is down. */
  boss(): Promise<PgBoss> {
    this.started ??= this.start().catch((error: unknown) => {
      this.started = undefined;
      throw error;
    });
    return this.started;
  }

  ensureQueue(name: string): Promise<void> {
    let ready = this.queues.get(name);
    if (!ready) {
      ready = this.createQueue(name).catch((error: unknown) => {
        this.queues.delete(name);
        throw error;
      });
      this.queues.set(name, ready);
    }
    return ready;
  }

  async beforeApplicationShutdown(): Promise<void> {
    // Waits for running jobs. Unfinished ones are retried by another worker.
    await (await this.started)?.stop();
  }

  private async start(): Promise<PgBoss> {
    const boss = new PgBoss({
      connectionString: this.env.DATABASE_URL,
      connectionTimeoutMillis: 3000,
      supervise: this.settings.supervise,
      schedule: this.settings.supervise,
      // Workers wake as soon as a job is added, instead of at the next check.
      useListenNotify: this.settings.supervise,
    });
    boss.on('error', (error) => this.logger.error(describeError(error)));
    return boss.start();
  }

  private async createQueue(name: string): Promise<void> {
    const boss = await this.boss();
    await boss.createQueue(FAILED_QUEUE);
    if (name === FAILED_QUEUE) return;

    const options = {
      retryLimit: this.env.JOB_MAX_ATTEMPTS - 1,
      retryDelay: this.settings.retryDelaySeconds,
      retryBackoff: true,
      notify: true,
      heartbeatSeconds: this.settings.heartbeatSeconds,
      deadLetter: FAILED_QUEUE,
    };
    await boss.createQueue(name, options);
    // Applies changed settings to a queue that already existed.
    await boss.updateQueue(name, options);
  }
}
