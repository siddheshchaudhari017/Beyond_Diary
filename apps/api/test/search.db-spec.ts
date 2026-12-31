import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import { sql } from 'kysely';
import type { App } from 'supertest/types.js';
import { MissingEmbedding } from '../src/adapters/ai/missing.js';
import { EMBEDDING, LLM } from '../src/adapters/ports.js';
import { MissingLlm } from '../src/adapters/ai/missing.js';
import type { Database } from '../src/database/database.module.js';
import { CatchUpService } from '../src/modules/memories/catch-up.service.js';
import {
  addEntry,
  finishedJobs,
  NO_LIMITS,
  register,
  startWorker,
} from './support/diary.js';
import type { TestUser } from './support/diary.js';
import { FakeEmbedding, providerDown } from './support/fake-adapters.js';
import { createTestApp } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('search', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  let worker: INestApplicationContext;
  const embedding = new FakeEmbedding();
  const fakes: [symbol, object][] = [
    [EMBEDDING, embedding],
    [LLM, new MissingLlm()],
  ];

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
    const settings = { DATABASE_URL: database.url, ...NO_LIMITS };
    app = await createTestApp(settings, [], fakes);
    worker = await startWorker(settings, fakes);
  });
  afterEach(() => vi.restoreAllMocks());
  afterAll(async () => {
    await worker.close();
    await app.close();
    await database.drop();
  });

  async function save(user: TestUser, text: string): Promise<string> {
    const preview = await user
      .call('post', 'entries/preview', { inputType: 'text', text })
      .expect(200);
    const { body } = await user
      .call('post', 'entries', { previewId: preview.body.previewId })
      .expect(201);
    return body.id;
  }

  const embed = async (user: TestUser) => {
    await worker.get(CatchUpService).run();
    await finishedJobs(db, user.id);
  };

  const search = async (user: TestUser, body: object) =>
    (await user.call('post', 'search', body).expect(200)).body;
  const ids = (body: { results: { entryId: string }[] }) =>
    body.results.map((result) => result.entryId);

  it('embeds a saved entry, then finds it by meaning (INT-02, TC-13)', async () => {
    const user = await register(app);
    const interview = await save(user, 'I cracked the interview at the bank.');
    await save(user, 'Cooked pasta for dinner.');
    const jobs = await finishedJobs(db, user.id);
    expect(jobs.filter((job) => job.job_type === 'embed_memory')).toHaveLength(
      2,
    );

    const found = await search(user, { query: 'the bank interview I cracked' });
    expect(found.mode).toBe('semantic');
    expect(found.results[0]).toMatchObject({
      entryId: interview,
      title: 'I cracked the interview at the bank.',
    });
    expect(found.results[0].score).toBeGreaterThan(0.5);
  });

  it('never returns another user’s entries (TC-14, API-20)', async () => {
    const [a, b] = await Promise.all([register(app), register(app)]);
    const mine = await addEntry(db, a.id, {
      date: '2026-05-01',
      text: 'secret garden walk',
    });
    await addEntry(db, b.id, { date: '2026-05-01', text: 'my tax papers' });
    // Before and after embedding, so both kinds of search are covered.
    expect(ids(await search(b, { query: 'secret garden walk' }))).toEqual([]);
    await embed(a);
    await embed(b);
    const theirs = await search(b, { query: 'secret garden walk' });
    expect(theirs.mode).toBe('semantic');
    expect(ids(theirs)).not.toContain(mine.entryId);
    expect(ids(await search(a, { query: 'secret garden walk' }))).toEqual([
      mine.entryId,
    ]);
  });

  it('finds everything in a small diary beside a large one', async () => {
    const [small, large] = await Promise.all([register(app), register(app)]);
    const { entryId } = await addEntry(db, small.id, {
      date: '2026-05-01',
      text: 'mountain sunrise',
    });
    await embed(small);
    // The other diary has a thousand better matches.
    await sql`
      WITH e AS (
        INSERT INTO entries (user_id, entry_date, input_type, raw_text, refined_text)
        SELECT ${large.id}::uuid, '2026-05-01', 'text', 'x', 'x'
        FROM generate_series(1, 1000) RETURNING id, user_id
      ), m AS (
        INSERT INTO memories (user_id, entry_id, summary)
        SELECT user_id, id, 'x' FROM e RETURNING id, user_id
      )
      SELECT 1`.execute(db);
    const { vector, model } = await embedding.embedQuery('mountain');
    await sql`
      INSERT INTO memory_embeddings (memory_id, user_id, embedding, embedding_model, source_text_hash)
      SELECT id, user_id, ${JSON.stringify(vector)}::vector, ${model}, 'x'
      FROM memories WHERE user_id = ${large.id}`.execute(db);
    expect(ids(await search(small, { query: 'mountain' }))).toEqual([entryId]);
  });

  it('falls back to words when the provider fails', async () => {
    const user = await register(app);
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-01',
      text: 'I passed the driving test.',
    });
    await embed(user);
    vi.spyOn(embedding, 'embedQuery').mockRejectedValue(providerDown());
    const found = await search(user, {
      query: 'When did I pass the driving test?',
    });
    expect(found).toMatchObject({
      mode: 'keyword_fallback',
      results: [{ entryId, score: null }],
    });
  });

  it('finds an entry by its words before it is embedded (TC-37)', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-01', text: 'old cinema' });
    await embed(user);
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-02',
      text: 'bought a violin',
      raw: 'bougt a violin from amar',
    });
    const found = await search(user, { query: 'violin' });
    expect(found.mode).toBe('semantic');
    expect(ids(found)).toEqual([entryId]);
    // The original words count too.
    expect(ids(await search(user, { query: 'amar' }))).toEqual([entryId]);
  });

  it('treats % and _ as text, and refuses a blank query (API-21)', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-01', text: 'quiet day' });
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-02',
      text: 'scored 95% in maths',
    });
    expect(ids(await search(user, { query: '%' }))).toEqual([entryId]);
    expect(ids(await search(user, { query: '_' }))).toEqual([]);
    for (const query of ['', '   ']) {
      const { body } = await user.call('post', 'search', { query }).expect(400);
      expect(body.error.code).toBe('VALIDATION_ERROR');
    }
    await user.call('post', 'search', { query: 'a', limit: 51 }).expect(400);
  });

  it('keeps to the chosen dates', async () => {
    const user = await register(app);
    for (const date of ['2026-04-30', '2026-05-01', '2026-06-01']) {
      await addEntry(db, user.id, { date, text: `tennis ${date}` });
    }
    const dates = async () =>
      (
        await search(user, {
          query: 'tennis',
          from: '2026-05-01',
          to: '2026-05-31',
        })
      ).results.map((result: { entryDate: string }) => result.entryDate);
    expect(await dates()).toEqual(['2026-05-01']);
    await embed(user);
    expect(await dates()).toEqual(['2026-05-01']);
  });

  it('sends changed text again, and unchanged text never', async () => {
    const user = await register(app);
    const send = vi.spyOn(embedding, 'embedDocuments');
    const id = await save(user, 'Went to the zoo.');
    await finishedJobs(db, user.id);
    expect(send).toHaveBeenCalledTimes(1);

    await user.call('patch', `entries/${id}`, { mood: 'happy' }).expect(200);
    await finishedJobs(db, user.id);
    await worker.get(CatchUpService).run();
    await finishedJobs(db, user.id);
    expect(send).toHaveBeenCalledTimes(1);

    for (const refinedText of ['Went to the museum.', 'Went to the zoo.']) {
      await user.call('patch', `entries/${id}`, { refinedText }).expect(200);
      await finishedJobs(db, user.id);
      expect(send).toHaveBeenLastCalledWith([refinedText]);
      const [best] = (await search(user, { query: refinedText })).results;
      expect(best.score).toBeGreaterThan(0.99);
    }
    expect(send).toHaveBeenCalledTimes(3);
  });

  it('saves without a worker and catches up later (INT-08)', async () => {
    const user = await register(app);
    await worker.close();
    const id = await save(user, 'Painted the balcony.');
    const settings = { DATABASE_URL: database.url, ...NO_LIMITS };

    // Without a key the job ends quietly and the memory waits.
    worker = await startWorker(settings, [
      [EMBEDDING, new MissingEmbedding()],
      [LLM, new MissingLlm()],
    ]);
    const jobs = await finishedJobs(db, user.id);
    expect(jobs.every((job) => job.status === 'succeeded')).toBe(true);
    expect((await search(user, { query: 'balcony' })).mode).toBe(
      'keyword_fallback',
    );
    await worker.close();

    worker = await startWorker(settings, fakes);
    await vi.waitFor(
      async () =>
        expect(await search(user, { query: 'balcony' })).toMatchObject({
          mode: 'semantic',
          results: [{ entryId: id }],
        }),
      { timeout: 20_000, interval: 100 },
    );
  });
});
