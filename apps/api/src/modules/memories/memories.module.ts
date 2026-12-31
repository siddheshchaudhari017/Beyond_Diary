import { Module } from '@nestjs/common';
import { JobsModule } from '../jobs/jobs.module.js';
import { MemoryJobs } from './memory-jobs.js';

@Module({
  imports: [JobsModule.forApi()],
  providers: [MemoryJobs],
  exports: [MemoryJobs],
})
export class MemoriesModule {}
