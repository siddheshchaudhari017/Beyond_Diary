import { randomBytes, randomUUID } from 'node:crypto';
import { Client } from 'pg';
import { createDatabase } from '../../src/database/database.module.js';
import type { Database } from '../../src/database/database.module.js';
import { migrate } from '../../src/database/migrate.js';

export type TestDatabase = {
  url: string;
  db: Database;
  drop(): Promise<void>;
};

async function asAdmin(sql: string): Promise<void> {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) throw new Error('Set DATABASE_URL');
  const client = new Client({ connectionString });
  await client.connect();
  try {
    await client.query(sql);
  } finally {
    await client.end();
  }
}

/** A new database for one test file, so files can run at the same time. */
export async function createTestDatabase(
  options: { migrated: boolean } = { migrated: true },
): Promise<TestDatabase> {
  const name = `test_${randomBytes(6).toString('hex')}`;
  await asAdmin(`CREATE DATABASE ${name}`);
  const url = new URL(process.env.DATABASE_URL!);
  url.pathname = name;
  if (options.migrated) await migrate(url.href);
  const db = createDatabase(url.href);
  return {
    url: url.href,
    db,
    async drop() {
      await db.destroy();
      await asAdmin(`DROP DATABASE ${name} WITH (FORCE)`);
    },
  };
}

export async function createUser(db: Database): Promise<string> {
  const { id } = await db
    .insertInto('users')
    .values({ email: `${randomUUID()}@example.com`, display_name: 'Test' })
    .returning('id')
    .executeTakeFirstOrThrow();
  return id;
}

export async function createEntry(
  db: Database,
  userId: string,
  rawText = 'today i walked',
): Promise<string> {
  const { id } = await db
    .insertInto('entries')
    .values({
      user_id: userId,
      entry_date: '2026-05-25',
      input_type: 'text',
      raw_text: rawText,
      refined_text: 'Today I walked.',
    })
    .returning('id')
    .executeTakeFirstOrThrow();
  return id;
}
