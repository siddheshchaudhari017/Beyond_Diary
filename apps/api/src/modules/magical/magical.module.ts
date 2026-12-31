import { Module } from '@nestjs/common';
import { MagicalController } from './magical.controller.js';
import { MagicalRepository } from './magical.repository.js';

@Module({
  controllers: [MagicalController],
  providers: [MagicalRepository],
})
export class MagicalModule {}
