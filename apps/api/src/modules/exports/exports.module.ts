import { Module } from '@nestjs/common';
import { BillingModule } from '../billing/billing.module.js';
import { JobsModule } from '../jobs/jobs.module.js';
import { ExportsController } from './exports.controller.js';
import { ExportsRepository } from './exports.repository.js';

@Module({
  imports: [BillingModule, JobsModule.forApi()],
  controllers: [ExportsController],
  providers: [ExportsRepository],
})
export class ExportsModule {}
