import { randomUUID } from 'node:crypto';
import { cp, mkdtemp, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { sql } from 'kysely';
import request from 'supertest';
import type { Database } from '../src/database/database.module.js';
import { migrate } from '../src/database/migrate.js';
import { createTestApp } from './support/test-app.js';
import {
  createEntry,
  createTestDatabase,
  createUser,
} from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('migrations', () => {
  let database: TestDatabase;
  let directory: string;

  beforeEach(async () => {
    database = await createTestDatabase({ migrated: false });
    directory = await mkdtemp(join(tmpdir(), 'migrations-'));
    await cp('migrations', directory, { recursive: true });
  });

  afterEach(async () => {
    await database.drop();
    await rm(directory, { recursive: true });
  });

  it('build an empty database once, even when started twice together', async () => {
    const all = await readdir(directory);
    const runs = await Promise.all([
      migrate(database.url, directory),
      migrate(database.url, directory),
    ]);
    expect(new Set(runs.map((names) => names.length))).toEqual(
      new Set([0, all.length]),
    );
  });

  it('refuse an edited file', async () => {
    await migrate(database.url, directory);
    await writeFile(join(directory, '0002_protect_raw_text.sql'), 'SELECT 1');
    await expect(migrate(database.url, directory)).rejects.toThrow(
      /0002_protect_raw_text.sql was edited/,
    );
  });

  it('leave nothing behind when a file fails', async () => {
    const bad = join(directory, '9999_bad.sql');
    await writeFile(bad, 'CREATE TABLE half (id int); SELECT no_such_thing;');
    await expect(migrate(database.url, directory)).rejects.toThrow(/9999_bad/);
    const { rows } = await sql<{ found: string | null }>`
      SELECT to_regclass('half')::text AS found
    `.execute(database.db);
    expect(rows).toEqual([{ found: null }]);

    await writeFile(bad, 'CREATE TABLE whole (id int);');
    await expect(migrate(database.url, directory)).resolves.toEqual([
      '9999_bad.sql',
    ]);
  });
});

describe('schema rules', () => {
  let database: TestDatabase;
  let db: Database;
  let owner: string;
  let stranger: string;

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
  });
  beforeEach(async () => {
    owner = await createUser(db);
    stranger = await createUser(db);
  });
  afterAll(() => database.drop());

  const memory = (userId: string, entryId: string) =>
    db
      .insertInto('memories')
      .values({ user_id: userId, entry_id: entryId, summary: 'Walk' })
      .returning('id')
      .executeTakeFirstOrThrow();
  const vector = (index: number) =>
    JSON.stringify(Array.from({ length: 1536 }, (_, i) => +(i === index)));

  it('refuses to change raw_text, also through plain SQL', async () => {
    const entryId = await createEntry(db, owner);
    const { id: previewId } = await db
      .insertInto('preview_sessions')
      .values({
        user_id: owner,
        input_type: 'text',
        raw_text: 'original',
        refined_text: 'Original.',
        extraction: {},
        expires_at: new Date(Date.now() + 1000),
      })
      .returning('id')
      .executeTakeFirstOrThrow();

    for (const [table, id] of [
      ['entries', entryId],
      ['preview_sessions', previewId],
    ] as const) {
      await expect(
        sql`UPDATE ${sql.table(table)} SET raw_text = 'x' WHERE id = ${id}`.execute(
          db,
        ),
      ).rejects.toThrow('raw_text cannot be changed');
      await db
        .updateTable(table)
        .set({ refined_text: 'Edited.' })
        .where('id', '=', id)
        .execute();
    }
  });

  it('refuses links between two users', async () => {
    const entryId = await createEntry(db, owner);
    await expect(memory(stranger, entryId)).rejects.toMatchObject({
      code: '23503',
    });
    await expect(
      db
        .insertInto('milestones')
        .values({
          user_id: stranger,
          entry_id: entryId,
          title: 'x',
          occurred_on: '2026-05-25',
        })
        .execute(),
    ).rejects.toMatchObject({ code: '23503' });

    const { id: memoryId } = await memory(owner, entryId);
    await expect(
      db
        .insertInto('memory_embeddings')
        .values({
          user_id: stranger,
          memory_id: memoryId,
          embedding: vector(0),
          embedding_model: 'fake',
          source_text_hash: 'x',
        })
        .execute(),
    ).rejects.toMatchObject({ code: '23503' });
  });

  it('allows one entry per preview', async () => {
    const entry = {
      user_id: owner,
      preview_id: randomUUID(),
      entry_date: '2026-05-25',
      input_type: 'text',
      raw_text: 'a',
      refined_text: 'A',
    };
    await db.insertInto('entries').values(entry).execute();
    await expect(
      db.insertInto('entries').values(entry).execute(),
    ).rejects.toMatchObject({ code: '23505' });
  });

  it('keeps an email unique, ignoring case, among active accounts only', async () => {
    const add = (email: string) =>
      db
        .insertInto('users')
        .values({ email, display_name: 'A' })
        .returning('id')
        .executeTakeFirstOrThrow();
    const { id } = await add('aanya@example.com');
    await expect(add('Aanya@Example.com')).rejects.toMatchObject({
      code: '23505',
    });
    await db
      .updateTable('users')
      .set({ status: 'deleted' })
      .where('id', '=', id)
      .execute();
    await expect(add('Aanya@Example.com')).resolves.toBeDefined();
  });

  it('allows one reminder per user, day and channel', async () => {
    const add = (channel: string) =>
      db
        .insertInto('reminders')
        .values({
          user_id: owner,
          channel,
          local_date: '2026-05-25',
          scheduled_for: new Date(),
        })
        .execute();
    await add('push');
    await add('email');
    await expect(add('push')).rejects.toMatchObject({ code: '23505' });
  });

  it('keeps milestones when their entry goes, and removes all with the user', async () => {
    const entryId = await createEntry(db, owner);
    await memory(owner, entryId);
    await db
      .insertInto('milestones')
      .values({
        user_id: owner,
        entry_id: entryId,
        title: 'First job',
        occurred_on: '2026-05-25',
      })
      .execute();
    await db.deleteFrom('entries').where('id', '=', entryId).execute();
    await expect(
      db
        .selectFrom('milestones')
        .select(['entry_id', 'user_id'])
        .where('user_id', '=', owner)
        .execute(),
    ).resolves.toEqual([{ entry_id: null, user_id: owner }]);

    await createEntry(db, owner);
    await createEntry(db, stranger);
    await db.deleteFrom('users').where('id', '=', owner).execute();
    const left = await db.selectFrom('entries').select('user_id').execute();
    expect(left.map((row) => row.user_id)).toContain(stranger);
    expect(left.map((row) => row.user_id)).not.toContain(owner);
  });

  it('returns calendar dates unchanged', async () => {
    const id = await createEntry(db, owner);
    await expect(
      db
        .selectFrom('entries')
        .select('entry_date')
        .where('id', '=', id)
        .executeTakeFirst(),
    ).resolves.toEqual({ entry_date: '2026-05-25' });
  });

  it('orders 1536-dimension vectors by cosine distance', async () => {
    const add = async (index: number) => {
      const { id } = await memory(owner, await createEntry(db, owner));
      await db
        .insertInto('memory_embeddings')
        .values({
          user_id: owner,
          memory_id: id,
          embedding: vector(index),
          embedding_model: 'fake',
          source_text_hash: 'x',
        })
        .execute();
      return id;
    };
    const far = await add(1);
    const near = await add(0);
    const rows = await db
      .selectFrom('memory_embeddings')
      .select('memory_id')
      .where('user_id', '=', owner)
      .orderBy(sql`embedding <=> ${vector(0)}::vector`)
      .execute();
    expect(rows.map((row) => row.memory_id)).toEqual([near, far]);
  });

  it('GET /ready succeeds when the database is up (API-37)', async () => {
    const app = await createTestApp({ DATABASE_URL: database.url });
    await request(app.getHttpServer())
      .get('/ready')
      .expect(200, { status: 'ready' });
    await app.close();
  });
});
