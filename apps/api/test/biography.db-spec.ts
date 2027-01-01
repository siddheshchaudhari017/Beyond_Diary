import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { MissingEmbedding, MissingLlm } from '../src/adapters/ai/missing.js';
import { EMBEDDING, LLM } from '../src/adapters/ports.js';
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
import { FakeLlm, providerDown } from './support/fake-adapters.js';
import { createTestApp } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('biography', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  let ai: INestApplicationContext;
  let plain: INestApplicationContext | undefined;
  let settings: Record<string, string>;
  let llm: FakeLlm;

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
    settings = {
      DATABASE_URL: database.url,
      ...NO_LIMITS,
      JOB_MAX_ATTEMPTS: '1',
      BOOK_WORDS_PER_PAGE: '10',
      BIOGRAPHY_COMPLETE_DAYS: '10',
    };
    app = await createTestApp(settings);
  });
  beforeEach(() => {
    llm = new FakeLlm();
  });
  afterEach(async () => {
    await Promise.all([ai?.close(), plain?.close()]);
    plain = undefined;
  });
  afterAll(async () => {
    await app.close();
    await database.drop();
  });

  const startAi = async () =>
    (ai = await startWorker(settings, [
      [LLM, llm],
      [EMBEDDING, new MissingEmbedding()],
    ]));
  const startPlain = async () =>
    (plain = await startWorker(settings, [
      [LLM, new MissingLlm()],
      [EMBEDDING, new MissingEmbedding()],
    ]));

  const list = async (user: TestUser) =>
    (await user.call('get', 'biography/chapters').expect(200)).body.items;
  const read = async (user: TestUser, id: string) =>
    (await user.call('get', `biography/chapters/${id}`).expect(200)).body;
  const update = async (worker: INestApplicationContext, user: TestUser) => {
    await worker.get(CatchUpService).run();
    return finishedJobs(db, user.id);
  };
  const chapterOf = (memories: string) => ({
    title: 'My month',
    content: memories,
  });

  it('writes a chapter from the month’s memories only (INT-03, TC-17)', async () => {
    const user = await register(app);
    const other = await register(app);
    const first = await addEntry(db, user.id, {
      date: '2026-05-03',
      text: 'I passed the placement interview.',
      milestone: 'Placement interview',
    });
    const second = await addEntry(db, user.id, {
      date: '2026-05-20',
      text: 'I bought my first bicycle.',
    });
    await addEntry(db, user.id, { date: '2026-07-01', text: 'I moved house.' });
    llm.replies.add(
      chapterOf('I passed the placement interview. I bought a bicycle.'),
      chapterOf('I moved house.'),
      chapterOf('I moved house.'),
    );
    await startAi();
    const jobs = await update(ai, user);
    expect(jobs.map((job) => job.status)).toEqual(['succeeded', 'succeeded']);

    const chapters = await list(user);
    expect(chapters).toMatchObject([
      { number: 1, period: '2026-05', userEdited: false },
      { number: 2, period: '2026-07' },
    ]);
    const chapter = await read(user, chapters[0].id);
    expect(chapter.content).toContain('placement interview');
    expect(chapter.sourceMemoryIds).toEqual([first.memoryId, second.memoryId]);
    for (const { promptVersion, userPayload } of llm.calls) {
      expect(promptVersion).toBe('chapter_v1');
      expect(userPayload).not.toContain(user.email);
    }
    expect(await list(other)).toEqual([]);

    // The words come only when they are asked for, and only the own ones.
    expect(chapters[0]).not.toHaveProperty('content');
    const withWords = async (reader: TestUser) =>
      (await reader.call('get', 'biography/chapters?content=true').expect(200))
        .body.items;
    expect((await withWords(user))[0].content).toBe(chapter.content);
    expect(await withWords(other)).toEqual([]);
    await user.call('get', 'biography/chapters?content=maybe').expect(400);

    // Three days of ten, 10 words a page.
    const { body } = await user.call('get', 'biography').expect(200);
    expect(body).toEqual({
      chapters: 2,
      pages: 2,
      completionPct: 30,
      updating: false,
    });
  });

  it('returns not found for another user’s chapter (TC-42, API-26)', async () => {
    const [a, b] = await Promise.all([register(app), register(app)]);
    await addEntry(db, a.id, { date: '2026-05-03', text: 'I sang.' });
    await startPlain();
    await update(plain!, a);
    const [{ id }] = await list(a);
    await b.call('get', `biography/chapters/${id}`).expect(404);
    await b
      .call('patch', `biography/chapters/${id}`, { title: 'Mine' })
      .expect(404);
    await b.call('post', 'biography/regenerate', { chapterId: id }).expect(404);
    expect((await read(a, id)).userEdited).toBe(false);
  });

  it('uses the user’s own words without an AI key', async () => {
    const user = await register(app);
    await addEntry(db, user.id, {
      date: '2026-05-03',
      text: 'I sang on stage.',
      milestone: 'First concert',
    });
    await addEntry(db, user.id, { date: '2026-05-04', text: 'I rested.' });
    await startPlain();
    await update(plain!, user);
    const [{ id, title }] = await list(user);
    expect(title).toBe('First concert');
    expect((await read(user, id)).content).toBe(
      'Sunday, May 3, 2026\n\nI sang on stage.\n\nMonday, May 4, 2026\n\nI rested.',
    );
  });

  it('rejects an invented chapter and keeps the previous one', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-03', text: 'I sang a song.' });
    llm.replies.add(chapterOf('I sang a song.'));
    await startAi();
    await update(ai, user);
    const [{ id }] = await list(user);

    await addEntry(db, user.id, { date: '2026-05-04', text: 'I slept well.' });
    llm.replies.add(
      chapterOf('I sang a song with Priya. I slept well.'),
      chapterOf('I won 500 rupees at a lottery and became a pilot.'),
    );
    const jobs = await update(ai, user);
    expect(jobs.at(-1)!.status).toBe('failed');
    expect((await read(user, id)).content).toBe('I sang a song.');
  });

  it('does not lose the month when the provider is down', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-03', text: 'I sang a song.' });
    llm.replies.add(providerDown());
    await startAi();
    const jobs = await update(ai, user);
    expect(jobs.at(-1)!.status).toBe('failed');
    const [{ id }] = await list(user);
    expect((await read(user, id)).content).toContain('I sang a song.');
  });

  it('never changes an edited chapter, and tells later days in a new one (TC-38, INT-09, API-25)', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-03', text: 'I sang.' });
    await startPlain();
    await update(plain!, user);
    const [{ id }] = await list(user);
    const { body } = await user
      .call('patch', `biography/chapters/${id}`, { content: 'My own version.' })
      .expect(200);
    expect(body).toMatchObject({ userEdited: true });
    const edited = await read(user, id);

    await addEntry(db, user.id, { date: '2026-05-09', text: 'I danced.' });
    await update(plain!, user);
    expect(await read(user, id)).toEqual(edited);
    const chapters = await list(user);
    expect(chapters).toHaveLength(2);
    const later = await read(user, chapters[1].id);
    expect(later.content).toContain('I danced.');
    expect(later.content).not.toContain('I sang.');

    // The whole book again still leaves the edited chapter alone.
    await user.call('post', 'biography/regenerate', {}).expect(202, {
      queued: 1,
    });
    await finishedJobs(db, user.id);
    expect(await read(user, id)).toEqual(edited);

    // Asked for by name, it is written again, as one chapter for the month.
    await user
      .call('post', 'biography/regenerate', { chapterId: id })
      .expect(202);
    await finishedJobs(db, user.id);
    const [only, ...none] = await list(user);
    expect(none).toEqual([]);
    expect(only).toMatchObject({ id, userEdited: false });
    const whole = (await read(user, id)).content;
    expect(whole).toContain('I sang.');
    expect(whole).toContain('I danced.');
  });

  it('keeps an edit made while the chapter is being written', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-03', text: 'I sang a song.' });
    llm.replies.add(chapterOf('I sang a song.'));
    await startAi();
    await update(ai, user);
    const [{ id }] = await list(user);

    const answer = llm.completeJson.bind(llm);
    const spy = vi
      .spyOn(llm, 'completeJson')
      .mockImplementationOnce(async (...args) => {
        await user
          .call('patch', `biography/chapters/${id}`, { content: 'Mine.' })
          .expect(200);
        return answer(...args);
      });
    llm.replies.add(
      chapterOf('I sang a song. I slept.'),
      chapterOf('I slept.'),
    );
    await addEntry(db, user.id, { date: '2026-05-04', text: 'I slept.' });
    await update(ai, user);
    expect(spy).toHaveBeenCalledTimes(2);
    expect(await read(user, id)).toMatchObject({
      content: 'Mine.',
      userEdited: true,
    });
    const chapters = await list(user);
    expect((await read(user, chapters[1].id)).content).toBe('I slept.');
  });

  it('follows edited and deleted entries', async () => {
    const user = await register(app);
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-03',
      text: 'I sang.',
    });
    await startPlain();
    await update(plain!, user);
    await user
      .call('patch', `entries/${entryId}`, { refinedText: 'I whistled.' })
      .expect(200);
    await finishedJobs(db, user.id);
    const [{ id }] = await list(user);
    expect((await read(user, id)).content).toContain('I whistled.');
    await user.call('delete', `entries/${entryId}`).expect(204);
    await finishedJobs(db, user.id);
    expect(await list(user)).toEqual([]);
    expect((await user.call('get', 'biography')).body.completionPct).toBe(0);
  });

  it('writes nothing for a deleted account', async () => {
    const user = await register(app);
    await addEntry(db, user.id, { date: '2026-05-03', text: 'I sang a song.' });
    await startAi();
    const answer = llm.completeJson.bind(llm);
    vi.spyOn(llm, 'completeJson').mockImplementationOnce(async (...args) => {
      await db
        .updateTable('users')
        .set({ status: 'deleted' })
        .where('id', '=', user.id)
        .execute();
      return answer(...args);
    });
    llm.replies.add(chapterOf('I sang a song.'));
    await update(ai, user);
    const rows = await db
      .selectFrom('chapters')
      .select('id')
      .where('user_id', '=', user.id)
      .execute();
    expect(rows).toEqual([]);
  });
});
