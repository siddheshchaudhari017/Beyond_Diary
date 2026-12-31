import { Module } from '@nestjs/common';
import { PreferencesRepository } from './preferences.repository.js';
import { UsersController } from './users.controller.js';
import { UsersRepository } from './users.repository.js';

@Module({
  controllers: [UsersController],
  providers: [UsersRepository, PreferencesRepository],
})
export class UsersModule {}
