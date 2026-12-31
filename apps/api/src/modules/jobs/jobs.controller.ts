import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { AppError } from '../../common/app-error.js';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { JobsRepository } from './jobs.repository.js';

@ApiTags('Jobs')
@ApiBearerAuth()
@Controller('jobs')
export class JobsController {
  constructor(private readonly jobs: JobsRepository) {}

  @Get(':id')
  async find(
    @CurrentUser() { userId }: Identity,
    @Param('id', ParseUUIDPipe) id: string,
  ) {
    const job = await this.jobs.find(userId, id);
    if (!job) throw new AppError('NOT_FOUND', 'Not found');
    return {
      id: job.id,
      type: job.job_type,
      status: job.status,
      error: job.last_error,
    };
  }
}
