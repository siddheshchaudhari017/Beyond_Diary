import { randomUUID } from 'node:crypto';
import type { INestApplication } from '@nestjs/common';
import { sql } from 'kysely';
import sharp from 'sharp';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { LLM, OBJECT_STORAGE, SPEECH_TO_TEXT } from '../src/adapters/ports.js';
import type { ObjectStoragePort } from '../src/adapters/ports.js';
import type { Database } from '../src/database/database.module.js';
import { CleanupService } from '../src/modules/media/cleanup.service.js';
import {
  FakeLlm,
  FakeSpeechToText,
  providerDown,
} from './support/fake-adapters.js';
import { createTestApp } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

const RAW = 'completed my placement interview today, then tea with rohan';
const GOOD = {
  refinedText:
    'I completed my placement interview today, then had tea with Rohan.',
  mood: 'happy',
  category: 'achievement',
  isMilestone: true,
  milestoneTitle: 'Placement interview',
  events: ['placement interview'],
  people: ['Rohan'],
  emotions: ['proud'],
  learnings: [],
  challenges: [],
};

describe('diary', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  const llm = new FakeLlm();
  const speech = new FakeSpeechToText();

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
    app = await createTestApp(
      {
        DATABASE_URL: database.url,
        STORAGE: 'database',
        AUTH_RATE_LIMIT_PER_MINUTE: '1000',
        RATE_LIMIT_PER_MINUTE: '5000',
        AUDIO_MAX_BYTES: '1000',
        PHOTO_MAX_BYTES: '100000',
        PHOTOS_PER_ENTRY: '2',
      },
      [],
      [
        [LLM, llm],
        [SPEECH_TO_TEXT, speech],
      ],
    );
  });

  afterAll(async () => {
    await app.close();
    await database.drop();
  });

  type Method = 'get' | 'post' | 'patch' | 'delete';
  type User = {
    id: string;
    call: (m: Method, p: string, b?: object) => request.Test;
  };

  async function newUser(timezone = 'UTC'): Promise<User> {
    const { body } = await request(app.getHttpServer())
      .post('/v1/auth/register')
      .send({
        displayName: 'Aanya',
        email: `${randomUUID()}@example.com`,
        password: 'correct horse',
        timezone,
      })
      .expect(201);
    return {
      id: body.user.id,
      call: (method, path, data) => {
        const call = request(app.getHttpServer())
          [method](`/v1/${path}`)
          .set('Authorization', `Bearer ${body.accessToken}`);
        return data ? call.send(data) : call;
      },
    };
  }

  const count = async (
    table: 'entries' | 'memories' | 'preview_sessions',
    user: User,
  ) =>
    Number(
      (
        await db
          .selectFrom(table)
          .select(sql<number>`count(*)::int`.as('n'))
          .where('user_id', '=', user.id)
          .executeTakeFirstOrThrow()
      ).n,
    );

  async function preview(user: User, text = RAW, reply: object = GOOD) {
    llm.replies.add(reply);
    const { body } = await user
      .call('post', 'entries/preview', { inputType: 'text', text })
      .expect(200);
    return body;
  }

  async function write(user: User, text = RAW, changes: object = {}) {
    const { previewId } = await preview(user, text, {
      ...GOOD,
      refinedText: text,
      isMilestone: false,
      milestoneTitle: null,
    });
    const { body } = await user
      .call('post', 'entries', { previewId, ...changes })
      .expect(201);
    return body;
  }

  async function upload(
    user: User,
    purpose: string,
    contentType: string,
    data: Buffer,
  ) {
    const { body } = await user
      .call('post', 'media/sign-upload', {
        purpose,
        contentType,
        byteSize: data.length,
      })
      .expect(200);
    const { pathname, search } = new URL(body.uploadUrl);
    await request(app.getHttpServer())
      .put(pathname + search)
      .set('Content-Type', contentType)
      .send(data)
      .expect(200);
    return body as { mediaId: string; objectKey: string };
  }

  async function audio(user: User) {
    const file = await upload(
      user,
      'entry_audio',
      'audio/mp4',
      Buffer.from('sound'),
    );
    await user
      .call('post', 'media/confirm', { mediaId: file.mediaId })
      .expect(200);
    return file;
  }

  const open = (url: string) => {
    const { pathname, search } = new URL(url);
    return request(app.getHttpServer()).get(pathname + search);
  };

  describe('files', () => {
    it('keeps them private and under the owner (API-22, API-23)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const { mediaId, objectKey } = await audio(owner);
      expect(objectKey).toContain(owner.id);

      const { body } = await owner
        .call('get', `media/${mediaId}/sign-download`)
        .expect(200);
      const file = await open(body.downloadUrl).expect(200);
      expect(file.body.toString()).toBe('sound');
      await stranger.call('get', `media/${mediaId}/sign-download`).expect(404);
      await stranger.call('post', 'media/confirm', { mediaId }).expect(404);

      const url = new URL(body.downloadUrl);
      await request(app.getHttpServer()).get(url.pathname).expect(401);
      const other = await audio(stranger);
      url.pathname = `/v1/files/${other.objectKey}`;
      await open(url.href).expect(401);
      url.searchParams.set('expires', '9999999999');
      await open(url.href).expect(401);
    });

    it('sends a recording in parts, as players ask for it', async () => {
      const user = await newUser();
      const { mediaId } = await audio(user);
      const { body } = await user
        .call('get', `media/${mediaId}/sign-download`)
        .expect(200);
      const part = await open(body.downloadUrl)
        .set('Range', 'bytes=1-3')
        .expect(206)
        .expect('Content-Range', 'bytes 1-3/5')
        .expect('Content-Type', 'audio/mp4');
      expect(part.body.toString()).toBe('oun');
      const end = await open(body.downloadUrl)
        .set('Range', 'bytes=3-')
        .expect(206);
      expect(end.body.toString()).toBe('nd');
      await open(body.downloadUrl).set('Range', 'bytes=9-').expect(416);
      await open(body.downloadUrl)
        .expect(200)
        .expect('Content-Length', '5')
        .expect('Cache-Control', 'private, max-age=600');
    });

    it('refuses wrong types, large files and files that never came', async () => {
      const user = await newUser();
      const sign = (contentType: string, byteSize: number) =>
        user.call('post', 'media/sign-upload', {
          purpose: 'entry_audio',
          contentType,
          byteSize,
        });
      await sign('text/html', 10).expect(400);
      await sign('audio/mp4', 1001).expect(400);
      const { body } = await sign('audio/mp4', 10).expect(200);
      await user
        .call('post', 'media/confirm', { mediaId: body.mediaId })
        .expect(400);
      // Says 10 bytes, sends more than the limit.
      const { pathname, search } = new URL(body.uploadUrl);
      await request(app.getHttpServer())
        .put(pathname + search)
        .set('Content-Type', 'audio/mp4')
        .send(Buffer.alloc(1500))
        .expect(200);
      await user
        .call('post', 'media/confirm', { mediaId: body.mediaId })
        .expect(400);
    });

    it('removes the place from photos and refuses fake ones (INT-13)', async () => {
      const user = await newUser();
      const original = await sharp({
        create: { width: 40, height: 20, channels: 3, background: 'red' },
      })
        .withExif({ IFD0: { Copyright: 'SECRET-PLACE' } })
        .withMetadata({ orientation: 6 })
        .jpeg()
        .toBuffer();
      const { mediaId, objectKey } = await upload(
        user,
        'profile_photo',
        'image/jpeg',
        original,
      );
      await user.call('patch', 'me', { photoMediaId: mediaId }).expect(404);
      await user.call('post', 'media/confirm', { mediaId }).expect(200);
      const stored = Buffer.from(
        await app.get<ObjectStoragePort>(OBJECT_STORAGE).read(objectKey),
      );
      const metadata = await sharp(stored).metadata();
      expect(metadata.exif).toBeUndefined();
      // Turned upright before the orientation mark was removed.
      expect([metadata.width, metadata.height]).toEqual([20, 40]);

      const { body } = await user
        .call('patch', 'me', { photoMediaId: mediaId })
        .expect(200);
      await open(body.photoUrl).expect(200).expect('Content-Type', /jpeg/);
      const stranger = await newUser();
      await stranger.call('patch', 'me', { photoMediaId: mediaId }).expect(404);
      const removed = await user.call('patch', 'me', { photoMediaId: null });
      expect(removed.body.photoUrl).toBeNull();

      const fake = await upload(
        user,
        'entry_photo',
        'image/png',
        Buffer.from('<script>'),
      );
      await user
        .call('post', 'media/confirm', { mediaId: fake.mediaId })
        .expect(400);
    });

    it('cleans up unused files and previews, nothing else', async () => {
      const user = await newUser();
      const unused = await audio(user);
      const kept = await audio(user);
      speech.replies.add({ text: RAW, language: 'en' });
      llm.replies.add(GOOD);
      const { body } = await user
        .call('post', 'entries/preview', {
          inputType: 'voice',
          audioObjectKey: kept.objectKey,
        })
        .expect(200);
      await user
        .call('post', 'entries', { previewId: body.previewId })
        .expect(201);
      const storage = app.get<ObjectStoragePort>(OBJECT_STORAGE);
      const cleanup = new CleanupService(db, storage);
      await cleanup.run();
      expect(await storage.stat(unused.objectKey)).not.toBeNull();
      await cleanup.run(new Date(Date.now() + 3 * 86_400_000));
      expect(await storage.stat(unused.objectKey)).toBeNull();
      expect(await storage.stat(kept.objectKey)).not.toBeNull();
      expect(await count('preview_sessions', user)).toBe(0);
      // Still recognised as saved after its preview was removed.
      await user
        .call('post', 'entries', { previewId: body.previewId })
        .expect(409);
    });
  });

  describe('preview', () => {
    it('shows AI help without saving anything (API-09)', async () => {
      const user = await newUser();
      const body = await preview(user);
      expect(body).toMatchObject({ ...GOOD, rawText: RAW, fallback: false });
      expect(await count('entries', user)).toBe(0);
      expect(await count('memories', user)).toBe(0);
      expect(llm.calls.at(-1)!.userPayload).toContain(`<<<\n${RAW}\n>>>`);
    });

    it('refuses blank text (API-10, TC-06)', async () => {
      const user = await newUser();
      for (const body of [
        { inputType: 'text', text: '  \n ' },
        { inputType: 'text', prompts: { smile: ' ' } },
        {},
      ]) {
        await user.call('post', 'entries/preview', body).expect(400);
      }
      expect(await count('preview_sessions', user)).toBe(0);
    });

    it('keeps answers to the guided questions as the user’s words', async () => {
      const user = await newUser();
      llm.replies.add(providerDown());
      const { body } = await user
        .call('post', 'entries/preview', {
          inputType: 'text',
          text: 'Long day.',
          prompts: { smile: 'my dog', learned: 'patience' },
        })
        .expect(200);
      expect(body.rawText).toBe(
        'Long day.\nWhat made you smile today? my dog\n' +
          'Did you learn something new? patience',
      );
    });

    it('turns speech into text, for the owner’s recording only (API-11)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const { objectKey } = await audio(owner);
      const say = (user: User) =>
        user.call('post', 'entries/preview', {
          inputType: 'voice',
          audioObjectKey: objectKey,
        });
      await say(stranger).expect(404);
      speech.replies.add({ text: `  ${RAW} `, language: 'en' });
      llm.replies.add(GOOD);
      expect((await say(owner).expect(200)).body.rawText).toBe(RAW);

      speech.replies.add({ text: '  ', language: 'en' });
      const silent = await say(owner).expect(503);
      expect(silent.body.error.details[0].field).toBe('audio');
      speech.replies.add(providerDown());
      const down = await say(owner).expect(503);
      expect(down.body.error.details).toEqual([]);
    });

    it.each([
      ['the service is down', [providerDown()]],
      ['both replies are broken', [{ mood: 'x' }, { refinedText: ' ' }]],
    ])(
      'offers the words as written when %s (TC-10, INT-07)',
      async (_, replies) => {
        const user = await newUser();
        llm.replies.add(...replies);
        const { body } = await user
          .call('post', 'entries/preview', { inputType: 'text', text: RAW })
          .expect(200);
        expect(body).toMatchObject({
          fallback: true,
          rawText: RAW,
          refinedText: RAW,
          mood: null,
          events: [],
        });
        expect(await count('entries', user)).toBe(0);
        await user
          .call('post', 'entries', { previewId: body.previewId })
          .expect(201);
      },
    );

    it('accepts a repaired reply', async () => {
      const user = await newUser();
      llm.replies.add({ nonsense: true });
      const body = await preview(user);
      expect(body.fallback).toBe(false);
    });

    it('never shows invented facts', async () => {
      const user = await newUser();
      const body = await preview(user, RAW, {
        ...GOOD,
        refinedText: 'I completed my interview at Google with Rohan and Priya.',
        milestoneTitle: 'Wedding in Goa',
        events: ['placement interview', 'trip to Paris'],
        people: ['Rohan', 'Priya'],
        learnings: ['quantum physics'],
      });
      expect(body).toMatchObject({
        refinedText: RAW,
        isMilestone: false,
        milestoneTitle: null,
        events: ['placement interview'],
        people: ['Rohan'],
        learnings: [],
        mood: 'happy',
      });
    });
  });

  describe('save', () => {
    it('stores the user’s version and the untouched original (API-12, API-14)', async () => {
      const user = await newUser();
      const { previewId } = await preview(user);
      const { body } = await user
        .call('post', 'entries', {
          previewId,
          rawText: 'something else',
          refinedText: 'Tea with Rohan after a long day.',
          mood: 'calm',
          category: 'friends',
          isBookmarked: true,
          isMilestone: true,
        })
        .expect(201);
      expect(body).toMatchObject({
        rawText: RAW,
        refinedText: 'Tea with Rohan after a long day.',
        mood: 'calm',
        category: 'friends',
        isBookmarked: true,
        rewards: { xp: 20, streak: 1, streakGrew: true, levelUp: false },
      });
      const memory = await db
        .selectFrom('memories')
        .selectAll()
        .where('entry_id', '=', body.id)
        .executeTakeFirstOrThrow();
      // The interview was removed from the text, so it is forgotten too.
      expect(memory.events).toEqual([]);
      expect(memory.people).toEqual(['Rohan']);
      const milestones = await user.call('get', 'milestones').expect(200);
      expect(milestones.body.items).toMatchObject([
        { title: 'Placement interview', entryId: body.id },
      ]);
      const list = await user.call('get', 'entries').expect(200);
      expect(list.body.items[0].id).toBe(body.id);
    });

    it('saves a preview once, even twice at the same moment (API-13, TC-35)', async () => {
      const user = await newUser();
      const { previewId } = await preview(user);
      // Hold the preview until every save has arrived, so they really compete.
      const results = await db.transaction().execute(async (trx) => {
        await sql`SELECT 1 FROM preview_sessions WHERE id = ${previewId} FOR UPDATE`.execute(
          trx,
        );
        const saves = [1, 2, 3].map(() =>
          user.call('post', 'entries', { previewId }).then((reply) => reply),
        );
        await new Promise((resolve) => setTimeout(resolve, 300));
        return { saves };
      });
      const replies = await Promise.all(results.saves);
      expect(replies.map((r) => r.status).sort((a, b) => a - b)).toEqual([
        201, 409, 409,
      ]);
      expect(await count('entries', user)).toBe(1);
      const { body } = await user.call('get', 'gamification').expect(200);
      expect(body.xp).toBe(20);
    });

    it('refuses other people’s, old and unknown previews (API-16)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const { previewId } = await preview(owner);
      await stranger.call('post', 'entries', { previewId }).expect(404);
      await sql`UPDATE preview_sessions SET expires_at = now() - interval '1 second' WHERE id = ${previewId}`.execute(
        db,
      );
      await owner.call('post', 'entries', { previewId }).expect(404);
      await owner
        .call('post', 'entries', { previewId: randomUUID() })
        .expect(404);
      expect(await count('entries', owner)).toBe(0);
    });

    it('attaches the owner’s photos and recording (TC-26)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const picture = await sharp({
        create: { width: 8, height: 8, channels: 3, background: 'blue' },
      })
        .png()
        .toBuffer();
      const photo = async (user: User) => {
        const { mediaId } = await upload(
          user,
          'entry_photo',
          'image/png',
          picture,
        );
        await user.call('post', 'media/confirm', { mediaId }).expect(200);
        return mediaId;
      };
      const [mine, second, third, theirs] = [
        await photo(owner),
        await photo(owner),
        await photo(owner),
        await photo(stranger),
      ];
      const { previewId } = await preview(owner);
      const save = (photoIds: string[]) =>
        owner.call('post', 'entries', { previewId, photoIds });
      await save([mine, theirs]).expect(404);
      await save([mine, second, third]).expect(400);
      const { mediaId: unchecked } = await upload(
        owner,
        'entry_photo',
        'image/png',
        picture,
      );
      await save([unchecked]).expect(404);
      await save([(await audio(owner)).mediaId]).expect(404);
      expect(await count('entries', owner)).toBe(0);
      const { body } = await save([mine, second]).expect(201);
      expect(body.photos).toHaveLength(2);
      await open(body.photos[0].url).expect(200);
    });

    it('counts the streak by the user’s own days (TC-18)', async () => {
      const user = await newUser('Pacific/Kiritimati');
      await write(user);
      await write(user);
      const read = async () =>
        (await user.call('get', 'gamification').expect(200)).body;
      expect(await read()).toMatchObject({
        streak: 1,
        xp: 40,
        level: 1,
        xpToNext: 100,
      });
      const local = await sql<{ today: string }>`
        SELECT (now() AT TIME ZONE 'Pacific/Kiritimati')::date AS today`.execute(
        db,
      );
      const stored = await db
        .selectFrom('entries')
        .select('entry_date')
        .where('user_id', '=', user.id)
        .executeTakeFirstOrThrow();
      expect(stored.entry_date).toBe(local.rows[0]!.today);

      const move = (days: number) =>
        sql`UPDATE gamification SET last_entry_date = last_entry_date - ${days}::int WHERE user_id = ${user.id}`.execute(
          db,
        );
      await move(1);
      expect((await write(user)).rewards.streak).toBe(2);
      await move(2);
      expect((await read()).streak).toBe(0);
      const profile = await user.call('get', 'me').expect(200);
      expect(profile.body.stats.streak).toBe(0);
      expect((await write(user)).rewards).toMatchObject({
        streak: 1,
        streakGrew: true,
      });
      // 5 entries of 20 XP reach level 2.
      const last = await write(user);
      expect(last.rewards).toMatchObject({ level: 2, levelUp: true });
      expect((await read()).bestStreak).toBe(2);
      const week = (await read()).week as boolean[];
      expect(week.filter(Boolean)).toHaveLength(1);
      expect(week[(await read()).today]).toBe(true);
    });

    it('unlocks a badge once and shows progress (TC-39)', async () => {
      const user = await newUser();
      await sql`UPDATE gamification SET streak = 13, best_streak = 13,
        last_entry_date = (now() AT TIME ZONE 'UTC')::date - 1 WHERE user_id = ${user.id}`.execute(
        db,
      );
      const codes = (entry: { rewards: { badges: { code: string }[] } }) =>
        entry.rewards.badges
          .map((badge) => badge.code)
          .filter((c) => c !== 'early_bird');
      expect(codes(await write(user, RAW, { category: 'work' }))).toEqual([
        'streak_champion',
      ]);
      expect(codes(await write(user, RAW, { category: 'health' }))).toEqual([]);
      const { body } = await user.call('get', 'achievements').expect(200);
      const badge = (code: string) =>
        body.items.find((item: { code: string }) => item.code === code);
      expect(badge('streak_champion')).toMatchObject({
        unlocked: true,
        progress: 14,
        goal: 14,
      });
      expect(badge('explorer')).toMatchObject({
        unlocked: false,
        progress: 2,
        goal: 10,
      });
      expect(badge('legend')).toMatchObject({
        unlocked: false,
        progress: 14,
        goal: 100,
      });
    });
  });

  describe('journal', () => {
    it('pages through everything once, newest first (API-17)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const written: string[] = [];
      for (let i = 0; i < 7; i++) written.push((await write(owner)).id);
      await write(stranger);
      // The same moment for several entries must not lose any.
      await sql`UPDATE entries SET created_at = '2026-05-25T10:00:00.123456Z' WHERE user_id = ${owner.id}`.execute(
        db,
      );
      const seen: string[] = [];
      let cursor: string | null = '';
      do {
        const {
          body,
        }: { body: { items: { id: string }[]; nextCursor: string | null } } =
          await owner
            .call('get', `entries?limit=3${cursor ? `&cursor=${cursor}` : ''}`)
            .expect(200);
        seen.push(...body.items.map((item) => item.id));
        cursor = body.nextCursor;
      } while (cursor);
      expect(seen).toHaveLength(7);
      expect(new Set(seen)).toEqual(new Set(written));
      await owner.call('get', 'entries?cursor=broken').expect(400);
      await owner.call('get', 'entries?limit=51').expect(400);
    });

    it('edits everything but the original (API-15, API-18, TC-36)', async () => {
      const [owner, stranger] = [await newUser(), await newUser()];
      const { id } = await write(owner);
      for (const method of ['get', 'patch', 'delete'] as const) {
        await stranger
          .call(
            method,
            `entries/${id}`,
            method === 'patch' ? { isBookmarked: true } : undefined,
          )
          .expect(404);
      }
      const { body } = await owner
        .call('patch', `entries/${id}`, {
          refinedText: 'Only tea today.',
          rawText: 'changed',
          mood: null,
          isBookmarked: true,
        })
        .expect(200);
      expect(body).toMatchObject({
        rawText: RAW,
        refinedText: 'Only tea today.',
        title: 'Only tea today.',
        mood: null,
        isBookmarked: true,
      });
      const memory = await db
        .selectFrom('memories')
        .select(['summary', 'people'])
        .where('entry_id', '=', id)
        .executeTakeFirstOrThrow();
      expect(memory).toEqual({ summary: 'Only tea today.', people: [] });
      const saved = await owner
        .call('get', 'entries?bookmarked=true')
        .expect(200);
      expect(saved.body.items).toHaveLength(1);
      await owner.call('patch', `entries/${id}`, {}).expect(400);
      await owner
        .call('patch', `entries/${id}`, { refinedText: ' ' })
        .expect(400);
    });

    it('fills the calendar, including month ends (TC-11)', async () => {
      const user = await newUser();
      const days = [
        '2028-01-31',
        '2028-02-01',
        '2028-02-29',
        '2028-02-29',
        '2028-03-01',
      ];
      const moods = ['sad', 'happy', 'happy', 'tired', 'sad'];
      for (const [i, day] of days.entries()) {
        const { id } = await write(user, RAW, { mood: moods[i] });
        await sql`UPDATE entries SET entry_date = ${day}::date WHERE id = ${id}`.execute(
          db,
        );
      }
      const { body } = await user
        .call('get', 'entries/calendar?month=2028-02')
        .expect(200);
      expect(body.days).toEqual([
        { date: '2028-02-01', mood: 'happy', entryCount: 1 },
        { date: '2028-02-29', mood: 'tired', entryCount: 2 },
      ]);
      await user.call('get', 'entries/calendar?month=2028-13').expect(400);
      const day = await user.call('get', 'entries?date=2028-02-29').expect(200);
      expect(day.body.items).toHaveLength(2);
    });

    it('deletes an entry with everything that belongs to it', async () => {
      const user = await newUser();
      const { objectKey } = await audio(user);
      speech.replies.add({ text: RAW, language: 'en' });
      llm.replies.add(GOOD);
      const { body } = await user.call('post', 'entries/preview', {
        inputType: 'voice',
        audioObjectKey: objectKey,
      });
      const saved = await user
        .call('post', 'entries', {
          previewId: body.previewId,
          isMilestone: true,
        })
        .expect(201);
      expect(saved.body.audioUrl).toContain(objectKey);
      await user.call('delete', `entries/${saved.body.id}`).expect(204);
      await user.call('get', `entries/${saved.body.id}`).expect(404);
      expect((await user.call('get', 'milestones')).body.items).toEqual([]);
      expect(await count('memories', user)).toBe(0);
      expect(await count('preview_sessions', user)).toBe(0);
      const storage = app.get<ObjectStoragePort>(OBJECT_STORAGE);
      expect(await storage.stat(objectKey)).toBeNull();
      await user.call('delete', `entries/${saved.body.id}`).expect(404);
    });
  });
});
