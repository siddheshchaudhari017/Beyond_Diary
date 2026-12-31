import { loadEnv } from './config/env.js';
import { migrate } from './database/migrate.js';
import { run } from './run.js';

await run(async () => {
  const applied = await migrate(loadEnv().DATABASE_URL);
  console.log(
    applied.length > 0 ? `Applied: ${applied.join(', ')}` : 'Up to date',
  );
});
