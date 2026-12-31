import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { JobsModule } from '../jobs/jobs.module.js';
import { JobsController } from '../jobs/jobs.controller.js';
import { AuthController } from './auth.controller.js';
import { AuthGuard } from './auth.guard.js';
import { AuthService } from './auth.service.js';
import { EmailCodesService } from './email-codes.service.js';
import { SessionsService } from './sessions.service.js';

@Module({
  imports: [JobsModule.forApi()],
  controllers: [AuthController, JobsController],
  providers: [
    AuthService,
    EmailCodesService,
    SessionsService,
    { provide: APP_GUARD, useClass: AuthGuard },
  ],
})
export class AuthModule {}
