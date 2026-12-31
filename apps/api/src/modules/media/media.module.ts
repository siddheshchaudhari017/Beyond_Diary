import { DynamicModule, Module } from '@nestjs/common';
import type { Env } from '../../config/env.js';
import { LocalFilesController } from './local-files.controller.js';
import { MediaController } from './media.controller.js';
import { MediaService } from './media.service.js';

@Module({})
export class MediaModule {
  static forRoot(env: Env): DynamicModule {
    return {
      module: MediaModule,
      controllers: env.R2_ENDPOINT
        ? [MediaController]
        : [MediaController, LocalFilesController],
      providers: [MediaService],
    };
  }
}
