import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseStorage } from '../src/adapters/storage/database-storage.js';
import { LocalStorage } from '../src/adapters/storage/local-storage.js';
import { testEnv } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('file storage', () => {
  let database: TestDatabase;
  let folder: string;

  beforeAll(async () => {
    folder = await mkdtemp(join(tmpdir(), 'media-'));
    database = await createTestDatabase();
  });
  afterAll(async () => {
    await database.drop();
    await rm(folder, { recursive: true, force: true });
  });

  // Every byte value, so nothing is changed on the way.
  const bytes = Buffer.from(Array.from({ length: 256 }, (_, i) => i));
  const plain = (body?: Uint8Array) => body && Buffer.from(body);

  it.each(['database', 'local'] as const)(
    'keeps, replaces and removes files (%s)',
    async (kind) => {
      const env = testEnv({ STORAGE_DIR: folder });
      const storage =
        kind === 'database'
          ? new DatabaseStorage(env, database.db)
          : new LocalStorage(env);
      const [mine, same, other] = [
        'users/a_1/photos/1.jpg',
        'users/a_1/audio/2.m4a',
        'users/ab1/photos/3.jpg',
      ];
      expect(await storage.stat(mine)).toBeNull();
      expect(await storage.open(mine)).toBeNull();
      await expect(storage.read(mine)).rejects.toThrow();

      await storage.write(mine, Buffer.from('first'), 'image/png');
      await storage.write(mine, bytes, 'image/jpeg');
      await storage.write(same, bytes, 'audio/mp4');
      await storage.write(other, bytes, 'image/jpeg');
      expect(await storage.stat(mine)).toEqual({
        byteSize: 256,
        contentType: 'image/jpeg',
      });
      expect(plain(await storage.read(mine))).toEqual(bytes);
      expect(plain((await storage.open(mine))?.body)).toEqual(bytes);

      // The underscore is a letter here, not "any character".
      await storage.deletePrefix('users/a_1/');
      expect(await storage.stat(mine)).toBeNull();
      expect(await storage.stat(same)).toBeNull();
      expect(await storage.stat(other)).not.toBeNull();
    },
  );
});
