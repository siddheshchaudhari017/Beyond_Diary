import { existsSync } from 'node:fs';
import { mkdtemp, readdir, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import type { INestApplication, INestApplicationContext } from '@nestjs/common';
import { strFromU8, unzipSync } from 'fflate';
import sharp from 'sharp';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { MissingEmbedding, MissingLlm } from '../src/adapters/ai/missing.js';
import { EMBEDDING, LLM } from '../src/adapters/ports.js';
import type { Database } from '../src/database/database.module.js';
import { PurgeService } from '../src/modules/account/purge.service.js';
import { characterKey } from '../src/modules/exports/character.js';
import { CatchUpService } from '../src/modules/memories/catch-up.service.js';
import {
  addEntry,
  finishedJobs,
  NO_LIMITS,
  register,
  startWorker,
} from './support/diary.js';
import type { TestUser } from './support/diary.js';
import { createTestApp, testEnv } from './support/test-app.js';
import { BillingService } from '../src/modules/billing/billing.service.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

const NOWHERE = '00000000-0000-4000-8000-000000000000';

describe('premium, exports, deletion and memory features', () => {
  let database: TestDatabase;
  let db: Database;
  let app: INestApplication<App>;
  let worker: INestApplicationContext;
  let folder: string;

  beforeAll(async () => {
    folder = await mkdtemp(join(tmpdir(), 'media-'));
    database = await createTestDatabase();
    db = database.db;
    const settings = {
      DATABASE_URL: database.url,
      STORAGE_DIR: folder,
      BILLING: 'mock',
      ...NO_LIMITS,
    };
    const fakes: [symbol, object][] = [
      [LLM, new MissingLlm()],
      [EMBEDDING, new MissingEmbedding()],
    ];
    app = await createTestApp(settings, [], fakes);
    worker = await startWorker(settings, fakes);
  });
  afterAll(async () => {
    await worker.close();
    await app.close();
    await database.drop();
    await rm(folder, { recursive: true, force: true });
  });

  const upload = async (user: TestUser, body: Buffer) => {
    const signed = await user
      .call('post', 'media/sign-upload', {
        contentType: 'image/jpeg',
        byteSize: body.length,
        purpose: 'entry_photo',
      })
      .expect(200);
    const url = new URL(signed.body.uploadUrl);
    await request(app.getHttpServer())
      .put(url.pathname + url.search)
      .set('Content-Type', 'image/jpeg')
      .send(body)
      .expect(200);
    return signed.body as { mediaId: string; objectKey: string };
  };

  const buy = (user: TestUser, receipt: string) =>
    user.call('post', 'billing/verify', {
      store: 'google',
      productId: 'premium_export',
      receipt,
    });
  const download = async (url: string): Promise<Uint8Array> => {
    const { pathname, search } = new URL(url);
    const { body } = await request(app.getHttpServer())
      .get(pathname + search)
      .buffer(true)
      .parse((response, done) => {
        const parts: Buffer[] = [];
        response.on('data', (part: Buffer) => parts.push(part));
        response.on('end', () => done(null, Buffer.concat(parts)));
      })
      .expect(200);
    return new Uint8Array(body);
  };

  it('gives Premium only for a purchase the store knows (API-32, TC-40)', async () => {
    const [a, b] = [await register(app), await register(app)];
    expect((await a.call('get', 'billing/entitlement')).body).toMatchObject({
      premium: false,
      expiresAt: null,
    });
    await buy(a, 'forged').expect(400);
    await a
      .call('post', 'billing/verify', {
        store: 'google',
        productId: 'something_cheaper',
        receipt: 'mock-1',
      })
      .expect(400);
    expect((await a.call('get', 'billing/entitlement')).body.premium).toBe(
      false,
    );
    // Buying and restoring are the same request.
    for (let i = 0; i < 2; i++) {
      expect((await buy(a, 'mock-1').expect(200)).body.premium).toBe(true);
    }
    // The same purchase does not work for a second account.
    await buy(b, 'mock-1').expect(409);
    expect((await b.call('get', 'billing/entitlement')).body.premium).toBe(
      false,
    );
    for (const change of [
      { expires_at: new Date(Date.now() - 1000) },
      { expires_at: null, status: 'revoked' },
    ]) {
      await db
        .updateTable('subscriptions')
        .set(change)
        .where('user_id', '=', a.id)
        .execute();
      expect((await a.call('get', 'billing/entitlement')).body.premium).toBe(
        false,
      );
    }
  });

  it('gives everyone Premium only while the trial setting is on (D-60)', async () => {
    const user = await register(app);
    const billing = (settings: Record<string, string>) =>
      new BillingService(db, null, testEnv(settings));
    await expect(billing({}).requirePremium(user.id)).rejects.toThrow();
    await billing({ FREE_PREMIUM: 'on' }).requirePremium(user.id);
  });

  it('exports the book for Premium only (TC-20, TC-21, API-27, API-28)', async () => {
    const [user, other] = [await register(app), await register(app)];
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-01',
      text: 'I sang 🎉.',
    });
    const picture = await sharp({
      create: { width: 60, height: 40, channels: 3, background: 'blue' },
    })
      .jpeg()
      .toBuffer();
    const attach = async (owner: TestUser) => {
      const { mediaId, objectKey } = await upload(owner, picture);
      await owner.call('post', 'media/confirm', { mediaId }).expect(200);
      await db
        .updateTable('media_objects')
        .set({ entry_id: entryId })
        .where('id', '=', mediaId)
        .execute();
      return objectKey;
    };
    await attach(user);
    // A file that got lost leaves a gap, not a failed book.
    await rm(join(folder, await attach(user)));
    await worker.get(CatchUpService).run();
    await finishedJobs(db, user.id);
    const refused = await user
      .call('post', 'biography/export', { format: 'pdf' })
      .expect(403);
    expect(refused.body.error.code).toBe('PREMIUM_REQUIRED');

    await buy(user, `mock-${user.id}`).expect(200);
    await user
      .call('post', 'biography/export', {
        character: picture.toString('base64'),
      })
      .expect(400);
    const character = await sharp(picture).ensureAlpha(0.5).png().toBuffer();
    const { body } = await user
      .call('post', 'biography/export', {
        format: 'pdf',
        character: character.toString('base64'),
      })
      .expect(202);
    await finishedJobs(db, user.id);
    const path = `biography/exports/${body.exportId}`;
    const ready = await user.call('get', path).expect(200);
    expect(ready.body.status).toBe('ready');
    const file = await download(ready.body.downloadUrl);
    expect(Buffer.from(file.slice(0, 5)).toString()).toBe('%PDF-');
    // Two covers, the one photo that is still there, and the character with
    // the mask of its background.
    const pictures = Buffer.from(file).toString('latin1');
    expect(pictures.match(/\/Subtype \/Image/g)).toHaveLength(5);
    // The drawing was only needed for the book.
    expect(existsSync(join(folder, characterKey(user.id)))).toBe(false);
    const job = await user.call('get', `jobs/${body.jobId}`).expect(200);
    expect(job.body).toMatchObject({
      type: 'export_biography_pdf',
      status: 'succeeded',
    });

    await other.call('get', path).expect(404);
    await other.call('get', `jobs/${body.jobId}`).expect(404);
    await db
      .updateTable('subscriptions')
      .set({ status: 'expired' })
      .where('user_id', '=', user.id)
      .execute();
    await user.call('get', path).expect(403);
  });

  it('exports all of the user’s data for free (TC-22, API-29, INT-10)', async () => {
    const [user, other] = [await register(app), await register(app)];
    const { entryId } = await addEntry(db, user.id, {
      date: '2026-05-01',
      text: 'I sang.',
      raw: 'i sangg',
    });
    await addEntry(db, other.id, { date: '2026-05-01', text: 'not yours' });
    await user.call('post', 'future-letters', { body: 'Dear me' }).expect(201);
    await upload(user, Buffer.from('photo'));
    await db
      .updateTable('media_objects')
      .set({ status: 'ready', byte_size: 5, entry_id: entryId })
      .where('user_id', '=', user.id)
      .execute();

    const { body } = await user.call('post', 'me/export-data').expect(202);
    await finishedJobs(db, user.id);
    const path = `me/export-data/${body.exportId}`;
    await other.call('get', path).expect(404);
    const ready = await user.call('get', path).expect(200);
    const files = unzipSync(await download(ready.body.downloadUrl));
    const data = JSON.parse(strFromU8(files['data.json']!));
    expect(data.entries).toMatchObject([
      { raw_text: 'i sangg', refined_text: 'I sang.' },
    ]);
    expect(data.future_letters).toMatchObject([{ body: 'Dear me' }]);
    expect(data.account.email).toBe(user.email);
    expect(strFromU8(files['diary.txt']!)).toContain('I sang.');
    const photo = Object.keys(files).find((name) => name.startsWith('media/'));
    expect(strFromU8(files[photo!]!)).toBe('photo');
    const everything = strFromU8(files['data.json']!);
    expect(everything).not.toMatch(/password_hash|refresh_token|not yours/);

    // A new export replaces the file of the earlier one.
    const again = await user.call('post', 'me/export-data').expect(202);
    expect(again.body.exportId).not.toBe(body.exportId);
    await finishedJobs(db, user.id);
    expect((await user.call('get', path)).body).toMatchObject({
      status: 'replaced',
      downloadUrl: null,
    });
    expect(await readdir(join(folder, 'users', user.id, 'exports'))).toEqual([
      `${again.body.exportId}.zip`,
      `${again.body.exportId}.zip.type`,
    ]);
  });

  it('deletes the account and everything in it (TC-23, API-30, API-31, INT-06)', async () => {
    const [user, other] = [await register(app), await register(app)];
    await addEntry(db, user.id, { date: '2026-05-01', text: 'I sang.' });
    await addEntry(db, other.id, { date: '2026-05-01', text: 'still here' });
    const exported = await user.call('post', 'me/export-data').expect(202);
    await finishedJobs(db, user.id);
    const { body: file } = await user.call(
      'get',
      `me/export-data/${exported.body.exportId}`,
    );

    await user.call('delete', 'me').expect(400);
    await user.call('delete', 'me', { confirm: false }).expect(400);
    await user.call('get', 'me').expect(200);
    await user.call('delete', 'me', { confirm: true }).expect(202);
    await user.call('get', 'me').expect(401);
    const login = { email: user.email, password: 'correct horse' };
    await request(app.getHttpServer())
      .post('/v1/auth/login')
      .send(login)
      .expect(401);

    const purge = worker.get(PurgeService);
    // Links handed out earlier still work for a few minutes, so files wait.
    await purge.run();
    expect(await readdir(join(folder, 'users'))).toContain(user.id);
    await purge.run(new Date(Date.now() + 60 * 60 * 1000));
    expect(await readdir(join(folder, 'users'))).not.toContain(user.id);
    const url = new URL(file.downloadUrl);
    await request(app.getHttpServer())
      .get(url.pathname + url.search)
      .expect(404);
    for (const table of ['entries', 'memories', 'sessions'] as const) {
      const rows = await db
        .selectFrom(table)
        .select('id')
        .where('user_id', '=', user.id)
        .execute();
      expect(rows).toEqual([]);
    }
    expect((await other.call('get', 'entries')).body.items).toHaveLength(1);
    // The address is free again.
    await request(app.getHttpServer())
      .post('/v1/auth/register')
      .send({ ...login, displayName: 'New', timezone: 'UTC' })
      .expect(201);
  });

  it('opens this day in earlier years (TC-27, API-34)', async () => {
    const [user, other] = [await register(app), await register(app)];
    const year = new Date().getUTCFullYear();
    await addEntry(db, user.id, { date: `${year - 1}-05-25`, text: 'one' });
    await addEntry(db, user.id, { date: `${year - 3}-05-25`, text: 'three' });
    await addEntry(db, user.id, { date: `${year - 1}-05-26`, text: 'other' });
    await addEntry(db, user.id, { date: `${year}-05-25`, text: 'this year' });
    await addEntry(db, other.id, { date: `${year - 1}-05-25`, text: 'hidden' });
    await addEntry(db, user.id, { date: '2024-02-29', text: 'leap day' });
    const texts = async (day: string) =>
      (
        await user
          .call('get', `magical/time-machine?monthDay=${day}`)
          .expect(200)
      ).body.items.map((item: { snippet: string }) => item.snippet);
    expect(await texts('05-25')).toEqual(['one', 'three']);
    expect(await texts('02-29')).toEqual(['leap day']);
    const leap = new Date(Date.UTC(year, 1, 29)).getUTCMonth() === 1;
    expect(await texts('02-28')).toEqual(leap ? [] : ['leap day']);
    await user.call('get', 'magical/time-machine?monthDay=02-30').expect(400);
    await user.call('get', 'magical/time-machine').expect(200);
  });

  it('keeps letters to the future private (TC-41, API-35)', async () => {
    const [user, other] = [await register(app), await register(app)];
    const { body } = await user
      .call('post', 'future-letters', {
        body: 'Dear me',
        deliverOn: '2099-01-01',
      })
      .expect(201);
    expect(body).toMatchObject({ body: 'Dear me', ready: false });
    const { items } = (await user.call('get', 'future-letters')).body;
    expect(items).toHaveLength(1);
    expect(items[0]).not.toHaveProperty('body');
    await other.call('get', `future-letters/${body.id}`).expect(404);
    await other.call('delete', `future-letters/${body.id}`).expect(404);
    expect((await other.call('get', 'future-letters')).body.items).toEqual([]);
    await user
      .call('post', 'future-letters', { body: 'x', deliverOn: '2020-01-01' })
      .expect(400);
    await user.call('delete', `future-letters/${body.id}`).expect(204);
    await user.call('get', `future-letters/${body.id}`).expect(404);
  });

  it('shares and retells only the user’s own moments', async () => {
    const [user, other] = [await register(app), await register(app)];
    const mine = await addEntry(db, user.id, {
      date: '2026-05-01',
      text: 'I sang. Nobody else should read this part.',
      milestone: 'First concert',
    });
    await addEntry(db, user.id, { date: '2026-04-01', text: 'I rested.' });
    const theirs = await addEntry(db, other.id, {
      date: '2026-05-01',
      text: 'hidden',
    });
    const share = (entryIds: string[]) =>
      user.call('post', 'share/highlights', { entryIds });
    expect((await share([mine.entryId]).expect(200)).body.items).toEqual([
      { entryId: mine.entryId, entryDate: '2026-05-01', text: 'I sang.' },
    ]);
    await share([mine.entryId, theirs.entryId]).expect(404);
    await share([]).expect(400);
    await share([NOWHERE]).expect(404);

    const { scenes } = (await user.call('get', 'magical/recap')).body;
    expect(scenes).toMatchObject([
      { text: 'I rested.', title: null },
      { text: 'I sang.', title: 'First concert', photoUrl: null },
    ]);
  });
});
