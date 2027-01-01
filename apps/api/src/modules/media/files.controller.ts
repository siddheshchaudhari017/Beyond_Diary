import { Controller, Get, Inject, Put, Query, Req, Res } from '@nestjs/common';
import { ApiExcludeController } from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { OBJECT_STORAGE } from '../../adapters/ports.js';
import type { ServerStorage } from '../../adapters/storage/server-storage.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { Public } from '../auth/auth.guard.js';

type Signed = { expires?: string; signature?: string };

/** Plays the part of R2 when there is none. The signed link is the key. */
@ApiExcludeController()
@Public()
@Controller('files')
export class FilesController {
  constructor(
    @Inject(OBJECT_STORAGE) private readonly storage: ServerStorage,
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
    const file = await this.storage.open(key);
    if (!file) throw new AppError('NOT_FOUND', 'Not found');
    const size = file.body.length;
    response.set({
      'Content-Type': file.contentType,
      'X-Content-Type-Options': 'nosniff',
      'Cache-Control': 'private, max-age=600',
      'Accept-Ranges': 'bytes',
    });

    // Players ask for a recording in parts, to jump to a moment in it.
    const ranges = request.range(size);
    if (ranges === -1) {
      response.status(416).set('Content-Range', `bytes */${size}`).end();
      return;
    }
    const part = Array.isArray(ranges) && ranges.length === 1 && ranges[0];
    if (!part || ranges.type !== 'bytes') {
      response.send(file.body);
      return;
    }
    response
      .status(206)
      .set({
        'Content-Range': `bytes ${part.start}-${part.end}/${size}`,
        'Content-Length': String(part.end - part.start + 1),
      })
      .end(file.body.subarray(part.start, part.end + 1));
  }

  private key(request: Request): string {
    return decodeURIComponent(request.path.replace(/^\/v1\/files\//, ''));
  }

  private refuse(): never {
    throw new AppError('UNAUTHENTICATED', 'This link is not valid any more');
  }
}
