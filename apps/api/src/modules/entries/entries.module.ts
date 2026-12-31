import { Module } from '@nestjs/common';
import { GamificationModule } from '../gamification/gamification.module.js';
import { MemoriesModule } from '../memories/memories.module.js';
import { EntriesController } from './entries.controller.js';
import { EntriesRepository } from './entries.repository.js';
import { SaveEntryService } from './save-entry.service.js';

@Module({
  imports: [GamificationModule, MemoriesModule],
  controllers: [EntriesController],
  providers: [EntriesRepository, SaveEntryService],
})
export class EntriesModule {}
