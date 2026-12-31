import { Controller, Get, Inject, Logger } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import { sql } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { describeError } from '../../common/describe-error.js';
import { DATABASE } from '../../database/database.module.js';
import { Public } from '../auth/auth.guard.js';
import type { Database } from '../../database/database.module.js';

const LATE_MINUTES = 10;

@ApiTags('Health')
@Public()
@SkipThrottle({ default: true })
@Controller()
export class HealthController {
  private readonly logger = new Logger('Health');

  constructor(@Inject(DATABASE) private readonly db: Database) {}

  /** Reports only that the process is up. */
  @Get('health')
  check(): { status: 'ok' } {
    return { status: 'ok' };
  }

  /** Reports whether the server can do useful work. */
  @Get('ready')
  async ready(): Promise<{ status: 'ready' }> {
    try {
      await sql`SELECT 1`.execute(this.db);
    } catch (error) {
      this.logger.warn(`database unreachable: ${describeError(error)}`);
      throw new AppError('SERVICE_UNAVAILABLE', 'The service is not ready');
    }
    return { status: 'ready' };
  }

  /**
   * For monitoring: whether the worker keeps up. It is separate from `/ready`
   * because the API can serve people while the worker is down.
   */
  @Get('health/jobs')
  async jobs(): Promise<{ status: 'ok' }> {
    let late: boolean;
    try {
      const { rows } = await sql<{ late: boolean }>`SELECT EXISTS (
          SELECT 1 FROM jobs WHERE status = 'queued'
            AND run_after < now() - make_interval(mins => ${LATE_MINUTES})
        ) AS late`.execute(this.db);
      late = rows[0]!.late;
    } catch (error) {
      this.logger.warn(`jobs unknown: ${describeError(error)}`);
      late = true;
    }
    if (late) {
      throw new AppError('SERVICE_UNAVAILABLE', 'Jobs are waiting too long');
    }
    return { status: 'ok' };
  }
}
