import { Controller, Get, Inject, Logger } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import { sql } from 'kysely';
import { AppError } from '../../common/app-error.js';
import { describeError } from '../../common/describe-error.js';
import { DATABASE } from '../../database/database.module.js';
import { Public } from '../auth/auth.guard.js';
import type { Database } from '../../database/database.module.js';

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
}
