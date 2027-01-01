import { sql } from 'kysely';
import type { Env } from '../../config/env.js';
import type { Database } from '../../database/database.module.js';
import { ServerStorage } from './server-storage.js';

/** Files inside PostgreSQL, so a small server needs no other service (D-58). */
export class DatabaseStorage extends ServerStorage {
  constructor(
    env: Env,
    private readonly db: Database,
  ) {
    super(env);
  }

  async stat(key: string) {
    const file = await this.db
      .selectFrom('stored_files')
      .select(['content_type', sql<number>`octet_length(body)`.as('size')])
      .where('object_key', '=', key)
      .executeTakeFirst();
    return file
      ? { byteSize: file.size, contentType: file.content_type }
      : null;
  }

  async open(key: string) {
    const file = await this.db
      .selectFrom('stored_files')
      .select(['content_type', 'body'])
      .where('object_key', '=', key)
      .executeTakeFirst();
    return file ? { body: file.body, contentType: file.content_type } : null;
  }

  async read(key: string) {
    const file = await this.open(key);
    if (!file) throw new Error('The file does not exist');
    return new Uint8Array(file.body);
  }

  async write(key: string, body: Uint8Array, contentType: string) {
    const file = { content_type: contentType, body: Buffer.from(body) };
    await this.db
      .insertInto('stored_files')
      .values({ object_key: key, ...file })
      .onConflict((oc) => oc.column('object_key').doUpdateSet(file))
      .execute();
  }

  async deletePrefix(prefix: string) {
    await this.db
      .deleteFrom('stored_files')
      .where(sql<boolean>`starts_with(object_key, ${prefix})`)
      .execute();
  }
}
