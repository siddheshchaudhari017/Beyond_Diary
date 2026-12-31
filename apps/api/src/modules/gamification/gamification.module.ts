import { Controller, Get, Module } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../auth/auth.guard.js';
import type { Identity } from '../auth/sessions.service.js';
import { GamificationService } from './gamification.service.js';

@ApiTags('Gamification')
@ApiBearerAuth()
@Controller()
export class GamificationController {
  constructor(private readonly gamification: GamificationService) {}

  @Get('gamification')
  overview(@CurrentUser() { userId }: Identity) {
    return this.gamification.overview(userId);
  }

  @Get('achievements')
  achievements(@CurrentUser() { userId }: Identity) {
    return this.gamification.achievements(userId);
  }
}

@Module({
  controllers: [GamificationController],
  providers: [GamificationService],
  exports: [GamificationService],
})
export class GamificationModule {}
