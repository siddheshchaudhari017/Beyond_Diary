import { createHmac, timingSafeEqual } from 'node:crypto';
import { mkdir, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { dirname, join, resolve, sep } from 'node:path';
import type { Env } from '../../config/env.js';
import type { ObjectStoragePort } from '../ports.js';
import { steadyTime } from './steady-time.js';

/**
 * Files on this computer, for development and tests. Links are signed and
 * expire like the real ones. Deployed servers must use R2.
 */
export class LocalStorage implements ObjectStoragePort {
  private readonly root: string;

  constructor(private readonly env: Env) {
    this.root = resolve(env.STORAGE_DIR);
  }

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

  async stat(key: string) {
    try {
      const [{ size }, contentType] = await Promise.all([
        stat(this.path(key)),
        readFile(`${this.path(key)}.type`, 'utf8'),
      ]);
      return { byteSize: size, contentType };
    } catch (error) {
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') return null;
      throw error;
    }
  }

  async read(key: string) {
    return new Uint8Array(await readFile(this.path(key)));
  }

  async write(key: string, body: Uint8Array, contentType: string) {
    const path = this.path(key);
    await mkdir(dirname(path), { recursive: true });
    await writeFile(path, body);
    await writeFile(`${path}.type`, contentType);
  }

  async deletePrefix(prefix: string) {
    const path = this.path(prefix);
    await rm(path, { recursive: true, force: true });
    await rm(`${path}.type`, { force: true });
  }

  /** Refuses a key that would leave the storage folder. */
  path(key: string): string {
    const path = join(this.root, key);
    if (!path.startsWith(this.root + sep)) throw new Error('Bad object key');
    return path;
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
