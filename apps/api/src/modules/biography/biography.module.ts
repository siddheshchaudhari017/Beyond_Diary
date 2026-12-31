import { Module } from '@nestjs/common';
import { MemoriesModule } from '../memories/memories.module.js';
import { BiographyController } from './biography.controller.js';
import { BiographyRepository } from './biography.repository.js';

@Module({
  imports: [MemoriesModule],
  controllers: [BiographyController],
  providers: [BiographyRepository],
  exports: [BiographyRepository],
})
export class BiographyModule {}
