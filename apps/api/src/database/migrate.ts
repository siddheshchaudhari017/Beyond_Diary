import { createHash } from 'node:crypto';
import { readdir, readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { Client } from 'pg';

const MIGRATIONS = join(import.meta.dirname, '../../migrations');
const LOCK_ID = 72_616_001;

/**
 * Applies new numbered SQL files in order, each in its own transaction, and
 * returns their names. Refuses to run if an applied file was edited or removed.
 */
export async function migrate(
  connectionString: string,
  directory = MIGRATIONS,
): Promise<string[]> {
  const names = (await readdir(directory))
    .filter((name) => /^\d{4}_\w+\.sql$/.test(name))
    .sort();
  const files = await Promise.all(
    names.map(async (name) => {
      const sql = (await readFile(join(directory, name), 'utf8')).replaceAll(
        '\r\n',
        '\n',
      );
      const checksum = createHash('sha256').update(sql).digest('hex');
      return { name, sql, checksum };
    }),
  );

  const client = new Client({ connectionString });
  await client.connect();
  try {
    // Two deployments starting together must not both apply a file. The lock is
    // released when this connection closes.
    await client.query('SELECT pg_advisory_lock($1)', [LOCK_ID]);
    await client.query(
      `CREATE TABLE IF NOT EXISTS schema_migrations (
         name text PRIMARY KEY,
         checksum text NOT NULL,
         applied_at timestamptz NOT NULL DEFAULT now()
       )`,
    );
    const { rows } = await client.query<{ name: string; checksum: string }>(
      'SELECT name, checksum FROM schema_migrations ORDER BY name',
    );
    rows.forEach((row, index) => {
      const file = files[index];
      if (file?.name !== row.name || file.checksum !== row.checksum) {
        throw new Error(
          `Applied migration ${row.name} was edited, removed or reordered`,
        );
      }
    });

    const pending = files.slice(rows.length);
    for (const { name, sql, checksum } of pending) {
      await client.query('BEGIN');
      try {
        await client.query(sql);
        await client.query(
          'INSERT INTO schema_migrations (name, checksum) VALUES ($1, $2)',
          [name, checksum],
        );
        await client.query('COMMIT');
      } catch (error) {
        await client.query('ROLLBACK');
        throw new Error(`Migration ${name} failed`, { cause: error });
      }
    }
    return pending.map(({ name }) => name);
  } finally {
    await client.end();
  }
}
