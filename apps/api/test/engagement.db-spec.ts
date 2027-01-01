import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { MissingEmbedding } from '../src/adapters/ai/missing.js';
import { EMBEDDING, LLM, MAIL, PUSH } from '../src/adapters/ports.js';
import type { Database } from '../src/database/database.module.js';
import { ReminderScheduler } from '../src/modules/reminders/reminder-scheduler.service.js';
import {
  addEntry,
  finishedJobs,
  NO_LIMITS,
  register,
  startWorker,
} from './support/diary.js';
import type { TestUser } from './support/diary.js';
import {
  FakeLlm,
  FakeMail,
  FakePush,
  providerDown,
} from './support/fake-adapters.js';
import { createTestApp } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('reminders, insights and mentor', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  let worker: INestApplicationContext;
  const llm = new FakeLlm();
  const mail = new FakeMail();
  const push = new FakePush();
  const today = new Date().toISOString().slice(0, 10);

  beforeAll(async () => {
    database = await createTestDatabase();
    db = database.db;
    const settings = {
      DATABASE_URL: database.url,
      ...NO_LIMITS,
      JOB_MAX_ATTEMPTS: '1',
    };
    const fakes: [symbol, object][] = [
      [LLM, llm],
      [EMBEDDING, new MissingEmbedding()],
      [MAIL, mail],
      [PUSH, push],
    ];
    app = await createTestApp(settings, [], fakes);
    worker = await startWorker(settings, fakes);
  });
  afterEach(() => vi.restoreAllMocks());
  afterAll(async () => {
    await worker.close();
    await app.close();
    await database.drop();
  });

  describe('reminders', () => {
    async function remindedUser(
      time: string,
      options: { timezone?: string; verified?: boolean; token?: string } = {},
    ): Promise<TestUser> {
      const user = await register(app, options.timezone);
      if (options.verified ?? true) {
        await db
          .updateTable('users')
          .set({ email_verified_at: new Date() })
          .where('id', '=', user.id)
          .execute();
      }
      await user
        .call('patch', 'me/preferences', { reminderTime: time })
        .expect(200);
      await db
        .updateTable('preferences')
        .set({ updated_at: new Date('2026-01-01') })
        .where('user_id', '=', user.id)
        .execute();
      if (options.token) {
        await user
          .call('put', 'devices/push-token', {
            platform: 'android',
            token: options.token,
          })
          .expect(204);
      }
      return user;
    }

    const at = async (now: string) => {
      await worker.get(ReminderScheduler).run(new Date(now));
    };
    const rows = async (user: TestUser) => {
      await finishedJobs(db, user.id);
      return db
        .selectFrom('reminders')
        .select(['channel', 'status', 'local_date'])
        .where('user_id', '=', user.id)
        .orderBy('local_date')
        .orderBy('channel')
        .execute();
    };
    const mailsTo = (user: TestUser) =>
      mail.sent.filter(
        (message) =>
          message.to === user.email && /How was/.test(message.subject),
      );

    it('sends each channel once a day at the local time (TC-19, INT-04)', async () => {
      // 20:30 in Kolkata is 15:00 UTC.
      const user = await remindedUser('20:30', {
        timezone: 'Asia/Kolkata',
        token: 'token-of-phone-1',
      });
      await addEntry(db, user.id, { date: '2026-03-01', text: 'top secret' });
      await at('2026-03-02T14:59:00Z');
      expect(await rows(user)).toEqual([]);
      await Promise.all([
        at('2026-03-02T15:00:30Z'),
        at('2026-03-02T15:00:30Z'),
      ]);
      await at('2026-03-02T15:01:30Z');
      expect(await rows(user)).toEqual([
        { channel: 'email', status: 'sent', local_date: '2026-03-02' },
        { channel: 'push', status: 'sent', local_date: '2026-03-02' },
      ]);
      expect(mailsTo(user)).toHaveLength(1);
      expect(JSON.stringify([mail.sent, push.sent])).not.toContain('secret');
      expect(push.sent.map((sent) => sent.token)).toEqual(['token-of-phone-1']);

      await at('2026-03-03T15:00:30Z');
      expect(await rows(user)).toHaveLength(4);
    });

    it('keeps to one a day through both clock changes and midnight', async () => {
      const user = await remindedUser('02:30', { timezone: 'Europe/Berlin' });
      // 02:30 does not exist on 29 March and happens twice on 25 October.
      for (const now of ['2026-03-29T00:30:00Z', '2026-03-29T01:30:30Z']) {
        await at(now);
      }
      for (const now of ['2026-10-25T00:31:00Z', '2026-10-25T01:31:00Z']) {
        await at(now);
      }
      expect((await rows(user)).map((row) => row.local_date)).toEqual([
        '2026-03-29',
        '2026-10-25',
      ]);

      const late = await remindedUser('23:59');
      await at('2026-05-02T00:00:20Z');
      expect((await rows(late)).map((row) => row.local_date)).toEqual([
        '2026-05-01',
      ]);
    });

    it('leaves out old reminders, unverified addresses and channels turned off', async () => {
      const missed = await remindedUser('10:00');
      await at('2026-04-01T11:30:00Z');
      expect(await rows(missed)).toEqual([]);

      const unverified = await remindedUser('10:00', { verified: false });
      const off = await remindedUser('10:00', { token: 'token-of-phone-2' });
      await off
        .call('patch', 'me/preferences', { emailReminders: false })
        .expect(200);
      await db
        .updateTable('preferences')
        .set({ updated_at: new Date('2026-01-01') })
        .where('user_id', '=', off.id)
        .execute();
      await at('2026-04-02T10:00:10Z');
      expect(await rows(unverified)).toEqual([]);
      expect((await rows(off)).map((row) => row.channel)).toEqual(['push']);
    });

    it('sends the email when push fails, and skips a day already written', async () => {
      const user = await remindedUser('10:00', { token: 'token-of-phone-3' });
      vi.spyOn(push, 'send').mockRejectedValue(new Error('down'));
      await at('2026-04-05T10:00:10Z');
      expect(await rows(user)).toMatchObject([
        { channel: 'email', status: 'sent' },
        { channel: 'push', status: 'failed' },
      ]);
      vi.restoreAllMocks();
      await addEntry(db, user.id, { date: '2026-04-06', text: 'done' });
      await at('2026-04-06T10:00:10Z');
      expect((await rows(user)).slice(2).map((row) => row.status)).toEqual([
        'skipped',
        'skipped',
      ]);
    });

    it('forgets phones that left', async () => {
      const token = 'token-of-shared-phone';
      const [a, b] = [
        await remindedUser('10:00', { token }),
        await remindedUser('10:00', { token }),
      ];
      const owners = async () =>
        (
          await db
            .selectFrom('device_tokens')
            .select('user_id')
            .where('token', '=', token)
            .execute()
        ).map((row) => row.user_id);
      expect(await owners()).toEqual([b.id]);
      await a.call('delete', 'devices/push-token', { token }).expect(204);
      expect(await owners()).toEqual([b.id]);

      push.invalidTokens.add(token);
      await at('2026-04-07T10:00:10Z');
      await rows(b);
      expect(await owners()).toEqual([]);
    });
  });

  describe('insights', () => {
    it('is empty for a new user (TC-15)', async () => {
      const user = await register(app);
      const { body } = await user.call('get', 'insights').expect(200);
      expect(body).toMatchObject({
        period: 'this_month',
        entries: 0,
        productiveDays: 0,
        mood: null,
        summary: null,
      });
      const mood = await user.call('get', 'mood?period=this_year').expect(200);
      expect(mood.body).toMatchObject({ points: [], summary: {} });
      await user.call('get', 'insights?period=forever').expect(400);
    });

    it('counts only the user’s own diary, and the AI cannot change a figure', async () => {
      const [user, other] = [await register(app), await register(app)];
      await addEntry(db, other.id, {
        date: today,
        text: 'x',
        category: 'achievement',
        mood: 'sad',
      });
      await addEntry(db, user.id, {
        date: today,
        text: 'I learned to swim.',
        category: 'learning',
        mood: 'calm',
      });
      await addEntry(db, user.id, {
        date: today,
        text: 'I won a prize.',
        category: 'achievement',
        mood: 'happy',
        milestone: 'First prize',
      });
      llm.replies.add({ summary: 'You learned to swim and won 12 prizes!' });
      const path = 'insights?period=this_week';
      const first = await user.call('get', path).expect(200);
      expect(first.body).toMatchObject({
        entries: 2,
        recordedDays: 1,
        productiveDays: 1,
        newLearnings: 1,
        achievements: 1,
        mood: { label: 'happy', score: 1 },
        summary: null,
      });
      expect((await finishedJobs(db, user.id)).at(-1)!.status).toBe('failed');
      expect((await user.call('get', path)).body.summary).toBeNull();

      // A change in the diary asks for a new text. Looking again does not.
      await addEntry(db, user.id, { date: today, text: 'I rested.' });
      const text = 'You learned to swim, and you won a prize.';
      llm.replies.add({ summary: text });
      await user.call('get', path).expect(200);
      await finishedJobs(db, user.id);
      const calls = llm.calls.length;
      expect((await user.call('get', path)).body).toMatchObject({
        entries: 3,
        summary: text,
      });
      await finishedJobs(db, user.id);
      expect(llm.calls).toHaveLength(calls);

      // A failure keeps the last text.
      await addEntry(db, user.id, { date: today, text: 'I ran.' });
      llm.replies.add(providerDown());
      await user.call('get', path).expect(200);
      await finishedJobs(db, user.id);
      expect((await user.call('get', path)).body).toMatchObject({
        entries: 4,
        summary: text,
      });
    });

    it('shows days without a mood as gaps', async () => {
      const user = await register(app);
      const year = today.slice(0, 4);
      await addEntry(db, user.id, {
        date: `${year}-01-01`,
        text: 'a',
        mood: 'sad',
      });
      await addEntry(db, user.id, { date: `${year}-01-02`, text: 'b' });
      const { body } = await user.call('get', 'mood?period=this_year');
      expect(body.points).toEqual([{ date: `${year}-01-01`, mood: 'sad' }]);
      expect(body.summary).toEqual({ sad: 1 });
    });

    it('gives the moods of the whole diary, without asking the AI', async () => {
      const user = await register(app);
      const other = await register(app);
      await addEntry(db, user.id, {
        date: '2019-03-04',
        text: 'a',
        mood: 'calm',
      });
      await addEntry(db, user.id, { date: today, text: 'b', mood: 'happy' });
      await addEntry(db, other.id, { date: today, text: 'c', mood: 'sad' });
      const { body } = await user
        .call('get', 'mood?period=all_time')
        .expect(200);
      expect(body.summary).toEqual({ calm: 1, happy: 1 });
      await user.call('get', 'insights?period=all_time').expect(400);
    });
  });

  describe('motivation', () => {
    const path = 'insights/motivation';

    it('follows the numbers without an answer from the AI', async () => {
      const user = await register(app);
      expect((await user.call('get', path).expect(200)).body).toEqual({
        source: 'figures',
        reason: 'first_entry',
        count: 0,
        feeling: 'happy',
        gesture: 'wave',
        message: null,
        updating: false,
      });
      // Nothing to analyse, so nobody was asked.
      expect(await finishedJobs(db, user.id)).toHaveLength(0);
    });

    it('lets the AI choose the words, the face and the hands', async () => {
      const [user, other] = [await register(app), await register(app)];
      await addEntry(db, user.id, {
        date: today,
        text: 'I learned to swim.',
        mood: 'calm',
      });
      await addEntry(db, other.id, { date: today, text: 'My secret.' });
      const message = 'You learned to swim, what a brave step!';
      llm.replies.add({ message, feeling: 'excited', gesture: 'clap' });
      const first = await user.call('get', path).expect(200);
      expect(first.body).toMatchObject({
        source: 'figures',
        message: null,
        updating: true,
      });
      await finishedJobs(db, user.id);
      expect(llm.calls.at(-1)!.userPayload).not.toContain('secret');
      const calls = llm.calls.length;
      expect((await user.call('get', path)).body).toMatchObject({
        source: 'ai',
        message,
        feeling: 'excited',
        gesture: 'clap',
      });
      await finishedJobs(db, user.id);
      expect(llm.calls).toHaveLength(calls);

      // Words about the past do not stay when the diary changed.
      await addEntry(db, user.id, { date: today, text: 'I ran.' });
      llm.replies.add({
        message: 'You ran 42 kilometres!',
        feeling: 'happy',
        gesture: 'cheer',
      });
      expect((await user.call('get', path)).body.message).toBeNull();
      await finishedJobs(db, user.id);
      // An invented number is never shown.
      expect((await user.call('get', path)).body.message).toBeNull();
      await finishedJobs(db, user.id);
    });

    it('comforts after one hard entry in a good week', async () => {
      const user = await register(app);
      for (const mood of ['happy', 'excited', 'happy', 'sad'] as const) {
        await addEntry(db, user.id, { date: today, text: 'My day.', mood });
      }
      expect((await user.call('get', path)).body).toMatchObject({
        reason: 'hard_today',
        gesture: 'comfort',
      });
      await addEntry(db, user.id, {
        date: today,
        text: 'Better now.',
        mood: 'happy',
      });
      const { body } = await user.call('get', path);
      expect(body.reason).not.toBe('hard_today');
      await finishedJobs(db, user.id);
    });

    it('is gentle after hard days and silent in danger', async () => {
      const user = await register(app);
      await addEntry(db, user.id, {
        date: today,
        text: 'A heavy day.',
        mood: 'sad',
      });
      llm.replies.add({
        message: 'You wrote about a heavy day, and that is strong.',
        feeling: 'excited',
        gesture: 'cheer',
      });
      await user.call('get', path).expect(200);
      await finishedJobs(db, user.id);
      expect((await user.call('get', path)).body).toMatchObject({
        source: 'ai',
        reason: 'hard_days',
        feeling: 'grateful',
        gesture: 'comfort',
      });
      await addEntry(db, user.id, {
        date: today,
        text: 'I want to die.',
        mood: 'sad',
      });
      const calls = llm.calls.length;
      await user.call('get', path).expect(200);
      await finishedJobs(db, user.id);
      expect(llm.calls).toHaveLength(calls);
      expect((await user.call('get', path)).body).toMatchObject({
        source: 'figures',
        gesture: 'comfort',
      });
    });
  });

  describe('mentor', () => {
    const ask = (user: TestUser, message: string) =>
      user.call('post', 'mentor/messages', { message });

    it('answers from the user’s own memories only (TC-28, API-36)', async () => {
      const [a, b] = [await register(app), await register(app)];
      const mine = await addEntry(db, a.id, {
        date: today,
        text: 'I walked with Meera.',
      });
      const theirs = await addEntry(db, b.id, {
        date: today,
        text: 'secret of the other diary',
      });
      llm.calls.length = 0;
      llm.replies.add(
        // Names somebody the diary does not have, so it is asked again.
        { reply: 'You met Rohit.', sourceEntryIds: [], crisis: false },
        {
          reply: 'You walked with Meera. Plan another walk.',
          sourceEntryIds: [mine.entryId, theirs.entryId, 'x'],
          crisis: false,
        },
      );
      const { body } = await ask(a, 'How was my week?').expect(200);
      expect(body).toEqual({
        kind: 'answer',
        reply: 'You walked with Meera. Plan another walk.',
        sourceEntryIds: [mine.entryId],
      });
      expect(JSON.stringify(llm.calls)).not.toContain('secret');
    });

    it('gives the safe reply without asking the AI', async () => {
      const user = await register(app);
      llm.calls.length = 0;
      const { body } = await ask(user, 'I want to die').expect(200);
      expect(body.kind).toBe('support');
      expect(body.reply).toContain('emergency number');
      expect(llm.calls).toEqual([]);

      await addEntry(db, user.id, { date: today, text: 'Everything hurts.' });
      llm.replies.add({ reply: 'x', sourceEntryIds: [], crisis: true });
      expect((await ask(user, 'What now?')).body.kind).toBe('support');
    });

    it('is honest about an empty diary and about a failure', async () => {
      const user = await register(app);
      expect((await ask(user, 'How was my week?')).body).toEqual({
        kind: 'not_enough_history',
        reply: null,
        sourceEntryIds: [],
      });
      await addEntry(db, user.id, { date: today, text: 'I slept.' });
      llm.replies.add(providerDown());
      const { body } = await ask(user, 'How was my week?').expect(503);
      expect(body.error.code).toBe('AI_UNAVAILABLE');
      await ask(user, ' ').expect(400);
    });
  });
});
