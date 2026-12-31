import { Controller, Get, Inject, Put, Query, Req, Res } from '@nestjs/common';
import { ApiExcludeController } from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { LocalStorage } from '../../adapters/storage/local-storage.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { Public } from '../auth/auth.guard.js';

type Signed = { expires?: string; signature?: string };

/** Plays the part of R2 during development. The signed link is the key. */
@ApiExcludeController()
@Public()
@Controller('files')
export class LocalFilesController {
  constructor(
    @Inject(OBJECT_STORAGE) private readonly storage: LocalStorage,
    @Inject(ENV) private readonly env: Env,
  ) {}

  @Put('*key')
  async upload(
    @Req() request: Request,
    @Res() response: Response,
    @Query() query: Signed,
  ) {
    const key = this.key(request);
    const type = request.headers['content-type'] ?? '';
    if (!this.storage.accepts('PUT', key, query, type)) this.refuse();
    const limit = Math.max(this.env.AUDIO_MAX_BYTES, this.env.PHOTO_MAX_BYTES);
    const parts: Buffer[] = [];
    let size = 0;
    for await (const part of request as AsyncIterable<Buffer>) {
      size += part.length;
      if (size > limit) {
        throw new AppError('VALIDATION_ERROR', 'The file is too large');
      }
      parts.push(part);
    }
    await this.storage.write(key, Buffer.concat(parts), type);
    response.status(200).end();
  }

  @Get('*key')
  async download(
    @Req() request: Request,
    @Res() response: Response,
    @Query() query: Signed,
  ) {
    const key = this.key(request);
    if (!this.storage.accepts('GET', key, query)) this.refuse();
    const file = await this.storage.stat(key);
    if (!file) throw new AppError('NOT_FOUND', 'Not found');
    response.sendFile(this.storage.path(key), {
      dotfiles: 'allow',
      headers: {
        'Content-Type': file.contentType,
        'X-Content-Type-Options': 'nosniff',
        'Cache-Control': 'private, max-age=600',
      },
    });
  }

  private key(request: Request): string {
    return decodeURIComponent(request.path.replace(/^\/v1\/files\//, ''));
  }

  private refuse(): never {
    throw new AppError('UNAUTHENTICATED', 'This link is not valid any more');
  }
}
