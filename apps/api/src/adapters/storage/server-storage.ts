import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Env } from '../../config/env.js';
import type { ObjectStoragePort } from '../ports.js';
import { steadyTime } from './steady-time.js';

/**
 * Files this server hands out itself, at /v1/files. The links are signed and
 * expire like those of R2.
 */
export abstract class ServerStorage implements ObjectStoragePort {
  constructor(private readonly env: Env) {}

  abstract stat(
    key: string,
  ): Promise<{ byteSize: number; contentType: string } | null>;
  abstract read(key: string): Promise<Uint8Array>;
  abstract write(
    key: string,
    body: Uint8Array,
    contentType: string,
  ): Promise<void>;
  abstract deletePrefix(prefix: string): Promise<void>;
  /** The file together with its type. */
  abstract open(
    key: string,
  ): Promise<{ body: Buffer; contentType: string } | null>;

  async signUpload(key: string, contentType: string, expiresIn: number) {
    return this.link('PUT', key, expiresIn, contentType);
  }

  async signDownload(key: string, expiresIn: number) {
    return this.link('GET', key, expiresIn, '');
  }

  /** True only for an unexpired link made by this server. */
  accepts(
    method: 'GET' | 'PUT',
    key: string,
    query: { expires?: string; signature?: string },
    contentType = '',
  ): boolean {
    const expected = this.signature(
      method,
      key,
      query.expires ?? '',
      contentType,
    );
    const given = Buffer.from(query.signature ?? '');
    return (
      Number(query.expires) * 1000 > Date.now() &&
      given.length === expected.length &&
      timingSafeEqual(given, Buffer.from(expected))
    );
  }

  private link(
    method: 'GET' | 'PUT',
    key: string,
    expiresIn: number,
    contentType: string,
  ): string {
    const from = method === 'GET' ? +steadyTime(expiresIn) : Date.now();
    const expires = String(Math.floor(from / 1000) + expiresIn);
    const signature = this.signature(method, key, expires, contentType);
    const url = new URL(`/v1/files/${key}`, this.env.PUBLIC_API_BASE_URL);
    url.search = new URLSearchParams({ expires, signature }).toString();
    return url.href;
  }

  private signature(...parts: string[]): string {
    return createHmac('sha256', `files:${this.env.JWT_ACCESS_SECRET}`)
      .update(parts.join('\n'))
      .digest('hex');
  }
}
