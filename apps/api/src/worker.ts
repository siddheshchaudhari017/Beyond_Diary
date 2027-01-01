import { loadEnv } from './config/env.js';
import { run } from './run.js';
import { startWorker } from './start-worker.js';

await run(() => startWorker(loadEnv()));
