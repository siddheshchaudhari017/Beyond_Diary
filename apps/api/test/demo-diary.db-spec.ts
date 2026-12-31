import type { INestApplication } from '@nestjs/common';
import type { App } from 'supertest/types.js';
import { MOODS } from '../src/common/diary-options.js';
import { DATABASE } from '../src/database/database.module.js';
import type { Database } from '../src/database/database.module.js';
import { DEMO_DIARY } from '../src/dev/demo-diary.js';
import { fillDiary } from '../src/dev/fill-diary.js';
import { GamificationService } from '../src/modules/gamification/gamification.service.js';
import { MemoryJobs } from '../src/modules/memories/memory-jobs.js';
import { NO_LIMITS, register } from './support/diary.js';
import { createTestApp } from './support/test-app.js';
import { createTestDatabase } from './support/test-database.js';
import type { TestDatabase } from './support/test-database.js';

describe('the demo diary', () => {
  let app: INestApplication<App>;
  let database: TestDatabase;

  beforeAll(async () => {
    database = await createTestDatabase();
    app = await createTestApp({ ...NO_LIMITS, DATABASE_URL: database.url });
  });
  afterAll(async () => {
    await app.close();
    await database.drop();
  });

  it('is in order, without repeated days or words', () => {
    const days = DEMO_DIARY.map(([day]) => day);
    expect(days).toEqual([...new Set(days)].sort((a, b) => b - a));
    expect(new Set(DEMO_DIARY.map((entry) => entry[3])).size).toBe(
      DEMO_DIARY.length,
    );
    expect(new Set(DEMO_DIARY.map((entry) => entry[1])).size).toBe(
      MOODS.length,
    );
  });

  it('fills one account and no other', async () => {
    const demo = await register(app, 'Asia/Kolkata');
    const other = await register(app);
    const db = app.get<Database>(DATABASE);
    await fillDiary(
      {
        db,
        gamification: app.get(GamificationService, { strict: false }),
        jobs: app.get(MemoryJobs, { strict: false }),
      },
      demo.id,
      DEMO_DIARY,
    );

    const { body: me } = await demo.call('get', 'me').expect(200);
    expect(me.stats).toMatchObject({
      entries: DEMO_DIARY.length,
      entriesToday: 0,
      streak: 7,
      milestones: DEMO_DIARY.filter((entry) => entry[4]?.milestone).length,
    });
    const { body: machine } = await demo
      .call('get', 'magical/time-machine')
      .expect(200);
    expect(machine.items.length).toBeGreaterThan(0);

    const { body: untouched } = await other.call('get', 'me').expect(200);
    expect(untouched.stats.entries).toBe(0);
  });
});
