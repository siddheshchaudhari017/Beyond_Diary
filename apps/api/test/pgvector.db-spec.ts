import { Client } from 'pg';

describe('local database', () => {
  let client: Client;

  beforeAll(async () => {
    const connectionString = process.env.DATABASE_URL;
    if (!connectionString) throw new Error('Set DATABASE_URL');
    client = new Client({ connectionString });
    await client.connect();
    await client.query('BEGIN');
  });

  afterAll(async () => {
    await client?.query('ROLLBACK');
    await client?.end();
  });

  it('orders 1536-dimension vectors by cosine distance', async () => {
    await client.query('CREATE EXTENSION IF NOT EXISTS vector');
    await client.query(
      'CREATE TEMP TABLE sample (name text, embedding vector(1536))',
    );
    const unit = (index: number) =>
      JSON.stringify(Array.from({ length: 1536 }, (_, i) => +(i === index)));
    await client.query('INSERT INTO sample VALUES ($1, $2), ($3, $4)', [
      'far',
      unit(1),
      'near',
      unit(0),
    ]);

    const { rows } = await client.query<{ name: string }>(
      'SELECT name FROM sample ORDER BY embedding <=> $1::vector',
      [unit(0)],
    );
    expect(rows.map((row) => row.name)).toEqual(['near', 'far']);
  });
});
