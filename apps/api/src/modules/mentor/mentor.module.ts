import { Module } from '@nestjs/common';
import { SearchModule } from '../search/search.module.js';
import { MentorController } from './mentor.controller.js';
import { MentorService } from './mentor.service.js';

@Module({
  imports: [SearchModule],
  controllers: [MentorController],
  providers: [MentorService],
})
export class MentorModule {}
