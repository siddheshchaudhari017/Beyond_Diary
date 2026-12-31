import { defineConfig } from 'vitest/config';

// Needs a real PostgreSQL with pgvector. Set DATABASE_URL.
export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['test/**/*.db-spec.ts'],
    testTimeout: 30_000,
    hookTimeout: 30_000,
  },
});
