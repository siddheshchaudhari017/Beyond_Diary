import { ConfigError } from './config/env.js';

/** Starts a process, or exits with code 1 and a readable reason. */
export async function run(start: () => Promise<void>): Promise<void> {
  try {
    await start();
  } catch (error) {
    console.error(error instanceof ConfigError ? error.message : error);
    process.exit(1);
  }
}
