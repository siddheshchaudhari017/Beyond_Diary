import { mkdir, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { dirname, join, resolve, sep } from 'node:path';
import type { Env } from '../../config/env.js';
import { ServerStorage } from './server-storage.js';

/** Files in a folder on this computer, for development and tests. */
export class LocalStorage extends ServerStorage {
  private readonly root: string;

  constructor(env: Env) {
    super(env);
    this.root = resolve(env.STORAGE_DIR);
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

  async open(key: string) {
    const file = await this.stat(key);
    if (!file) return null;
    return {
      body: await readFile(this.path(key)),
      contentType: file.contentType,
    };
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
  private path(key: string): string {
    const path = join(this.root, key);
    if (!path.startsWith(this.root + sep)) throw new Error('Bad object key');
    return path;
  }
}
