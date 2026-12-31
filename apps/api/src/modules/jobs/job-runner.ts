import {
  Inject,
  Injectable,
  Logger,
  OnApplicationBootstrap,
} from '@nestjs/common';
import { describeError } from '../../common/describe-error.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import {
  InactiveUserError,
  JOB_HANDLERS,
  writeForActiveUser,
} from './job-handler.js';
import type { JobHandler } from './job-handler.js';
import { FAILED_QUEUE, JobQueue } from './job-queue.js';

type Message = { jobId: string };

/** Takes the next job at once while more are waiting. */
const WORK = { burstWhenBatchFull: true };

/** Runs jobs in the worker and keeps the user-visible `jobs` row up to date. */
@Injectable()
export class JobRunner implements OnApplicationBootstrap {
  private readonly logger = new Logger('Jobs');

  constructor(
    private readonly queue: JobQueue,
    @Inject(DATABASE) private readonly db: Database,
    @Inject(JOB_HANDLERS) private readonly handlers: JobHandler[],
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    await this.queue.ensureQueue(FAILED_QUEUE);
    const boss = await this.queue.boss();
    await boss.work<Message>(FAILED_QUEUE, async ([message]) => {
      if (message) await this.markFailed(message.data.jobId);
    });
    for (const handler of this.handlers) {
      await this.queue.ensureQueue(handler.type);
      await boss.work<Message>(handler.type, WORK, async ([message]) => {
        if (message) await this.run(handler, message.data.jobId);
      });
    }
  }

  async run(handler: JobHandler, jobId: string): Promise<void> {
    // A job that finished just before a crash is delivered again. Skip it.
    const job = await this.db
      .updateTable('jobs')
      .set((eb) => ({
        status: 'running',
        attempts: eb('attempts', '+', 1),
        updated_at: new Date(),
      }))
      .where('id', '=', jobId)
      .where('status', 'in', ['queued', 'running'])
      .returning(['user_id', 'payload', 'attempts'])
      .executeTakeFirst();
    if (!job) return;

    const label = `${handler.type} ${jobId} attempt ${job.attempts}`;
    try {
      const userId = job.user_id;
      if (!userId) throw new InactiveUserError();
      await writeForActiveUser(this.db, userId, () => Promise.resolve());
      await handler.run({ jobId, userId, payload: job.payload });
      await this.setStatus(jobId, 'succeeded', null);
      this.logger.log(`${label} succeeded`);
    } catch (error) {
      if (error instanceof InactiveUserError) {
        await this.setStatus(jobId, 'failed', 'USER_INACTIVE');
        this.logger.log(`${label} skipped: account not active`);
        return;
      }
      this.logger.error(`${label} failed: ${describeError(error)}`);
      await this.setStatus(jobId, 'queued', 'JOB_ERROR');
      // The queue stores what is thrown, so the original must not reach it.
      throw new Error('JOB_ERROR');
    }
  }

  private async markFailed(jobId: string): Promise<void> {
    await this.db
      .updateTable('jobs')
      .set((eb) => ({
        status: 'failed',
        // Empty when the worker crashed instead of reporting an error.
        last_error: eb.fn.coalesce('last_error', eb.val('WORKER_LOST')),
        updated_at: new Date(),
      }))
      .where('id', '=', jobId)
      .where('status', 'in', ['queued', 'running'])
      .execute();
    this.logger.error(`${jobId} failed after its last attempt`);
  }

  private async setStatus(
    jobId: string,
    status: 'queued' | 'succeeded' | 'failed',
    lastError: string | null,
  ): Promise<void> {
    await this.db
      .updateTable('jobs')
      .set({ status, last_error: lastError, updated_at: new Date() })
      .where('id', '=', jobId)
      .execute();
  }
}
