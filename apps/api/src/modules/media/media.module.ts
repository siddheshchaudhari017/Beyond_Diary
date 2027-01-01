import { DynamicModule, Module } from '@nestjs/common';
import type { Env } from '../../config/env.js';
import { FilesController } from './files.controller.js';
import { MediaController } from './media.controller.js';
import { MediaService } from './media.service.js';

@Module({})
export class MediaModule {
  static forRoot(env: Env): DynamicModule {
    return {
      module: MediaModule,
      controllers:
        env.STORAGE === 'r2'
          ? [MediaController]
          : [MediaController, FilesController],
      providers: [MediaService],
    };
  }
}
