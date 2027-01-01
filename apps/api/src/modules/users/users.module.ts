import { Module } from '@nestjs/common';
import { BillingModule } from '../billing/billing.module.js';
import { GamificationModule } from '../gamification/gamification.module.js';
import { PreferencesRepository } from './preferences.repository.js';
import { UsersController } from './users.controller.js';
import { UsersRepository } from './users.repository.js';

@Module({
  imports: [BillingModule, GamificationModule],
  controllers: [UsersController],
  providers: [UsersRepository, PreferencesRepository],
})
export class UsersModule {}
