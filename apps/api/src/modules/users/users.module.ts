import { Module } from '@nestjs/common';
import { GamificationModule } from '../gamification/gamification.module.js';
import { PreferencesRepository } from './preferences.repository.js';
import { UsersController } from './users.controller.js';
import { UsersRepository } from './users.repository.js';

@Module({
  imports: [GamificationModule],
  controllers: [UsersController],
  providers: [UsersRepository, PreferencesRepository],
})
export class UsersModule {}
