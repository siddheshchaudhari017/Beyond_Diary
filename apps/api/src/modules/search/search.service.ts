import { Inject, Injectable } from '@nestjs/common';
import { sql } from 'kysely';
import type { RawBuilder } from 'kysely';
import { EMBEDDING } from '../../adapters/ports.js';
import type { EmbeddingPort } from '../../adapters/ports.js';
import { AppError } from '../../common/app-error.js';
import { ENV } from '../../config/config.module.js';
import type { Env } from '../../config/env.js';
import { DATABASE } from '../../database/database.module.js';
import type { Database } from '../../database/database.module.js';
import { tellingWords } from '../capture/faithfulness.js';
import { headline } from '../entries/headline.js';

export type Query = {
  query: string;
  limit: number;
  from?: string | null;
  to?: string | null;
};

export type Hit = {
  entry_id: string;
  entry_date: string;
  refined_text: string;
  mood: string | null;
  category: string | null;
  score: number | null;
};

/** Words of a question that say nothing about the answer. */
const ASKING = new Set(
  'when what where who why how which about tell show find much many can could would should will am if so or but not no any all last time'.split(
    ' ',
  ),
);
const MAX_WORDS = 12;
const SNIPPET = 180;

/** Every query here is limited to one owner. Never loosen that. */
@Injectable()
export class SearchService {
  constructor(
    @Inject(DATABASE) private readonly db: Database,
    @Inject(EMBEDDING) private readonly embedding: EmbeddingPort,
    @Inject(ENV) private readonly env: Env,
  ) {}

  async search(userId: string, query: Query) {
    const { mode, hits, words } = await this.find(userId, query);
    return {
      mode,
      results: hits.map((hit) => ({
        entryId: hit.entry_id,
        entryDate: hit.entry_date,
        title: headline(hit.refined_text),
        snippet: snippet(hit.refined_text, words),
        mood: hit.mood,
        category: hit.category,
        score: hit.score,
      })),
    };
  }

  /** The owner's entries closest to the text. Also used by the mentor. */
  async find(userId: string, query: Query) {
    const words = tellingWords(query.query)
      .filter((word) => !ASKING.has(word))
      .slice(0, MAX_WORDS);
    const close = await this.byMeaning(userId, query);
    if (!close) {
      const hits = await this.byWords(userId, query, words, false);
      return { mode: 'keyword_fallback' as const, hits, words };
    }
    // An entry saved a moment ago is found by its words until it is embedded.
    const recent = await this.byWords(userId, query, words, true);
    const hits = [...recent, ...close].slice(0, query.limit);
    return { mode: 'semantic' as const, hits, words };
  }

  /** Null when searching by meaning is not possible now. */
  private async byMeaning(
    userId: string,
    { query, limit, from, to }: Query,
  ): Promise<Hit[] | null> {
    const any = await this.db
      .selectFrom('memory_embeddings')
      .select('memory_id')
      .where('user_id', '=', userId)
      .limit(1)
      .executeTakeFirst();
    if (!any) return null;
    let embedded;
    try {
      embedded = await this.embedding.embedQuery(query);
    } catch (error) {
      if (error instanceof AppError && error.code === 'AI_UNAVAILABLE') {
        return null;
      }
      throw error;
    }
    // The owner's memories first, then their exact distances. Searching one
    // index of everyone's memories could return too few for a small diary.
    const { rows } = await sql<Hit>`
      WITH mine AS MATERIALIZED (
        SELECT memory_id, embedding
        FROM memory_embeddings
        WHERE user_id = ${userId} AND embedding_model = ${embedded.model}
      )
      SELECT e.id AS entry_id, e.entry_date, e.refined_text, e.mood, e.category,
        1 - (mine.embedding <=> ${JSON.stringify(embedded.vector)}::vector)
          AS score
      FROM mine
      JOIN memories m ON m.id = mine.memory_id AND m.user_id = ${userId}
      JOIN entries e ON e.id = m.entry_id AND e.user_id = ${userId}
      WHERE ${within(from, to)}
      ORDER BY score DESC, e.entry_date DESC
      LIMIT ${limit}`.execute(this.db);
    return rows.filter((row) => row.score! >= this.env.SEARCH_MIN_SCORE);
  }

  /** Best match first: the whole phrase, then the most words, then newest. */
  private async byWords(
    userId: string,
    { query, limit, from, to }: Query,
    words: string[],
    onlyWithoutEmbedding: boolean,
  ): Promise<Hit[]> {
    const phrase = has(query.trim());
    const found = words.length
      ? sql<number>`(${sql.join(
          words.map((word) => sql`(${has(word)})::int`),
          sql` + `,
        )})`
      : sql<number>`0`;
    const enough = Math.max(1, Math.ceil(words.length / 2));
    const { rows } = await sql<Hit>`
      SELECT entry_id, entry_date, refined_text, mood, category, NULL AS score
      FROM (
        SELECT e.id AS entry_id, e.entry_date, e.created_at, e.refined_text,
          e.mood, e.category, ${phrase} AS phrase, ${found} AS found
        FROM entries e
        WHERE e.user_id = ${userId}
          AND ${within(from, to)}
          AND ${
            onlyWithoutEmbedding
              ? sql`NOT EXISTS (
                  SELECT 1 FROM memories m
                  JOIN memory_embeddings me ON me.memory_id = m.id
                  WHERE m.entry_id = e.id)`
              : sql`true`
          }
      ) matched
      WHERE phrase OR found >= ${enough}
      ORDER BY phrase DESC, found DESC, entry_date DESC, created_at DESC
      LIMIT ${limit}`.execute(this.db);
    return rows;
  }
}

/** `%` and `_` in what the user typed are ordinary characters. */
function has(text: string): RawBuilder<boolean> {
  const pattern = `%${text.replace(/[\\%_]/g, '\\$&')}%`;
  return sql`(e.refined_text ILIKE ${pattern} OR e.raw_text ILIKE ${pattern})`;
}

const within = (from?: string | null, to?: string | null) =>
  sql`(${from ?? null}::date IS NULL OR e.entry_date >= ${from ?? null}::date)
    AND (${to ?? null}::date IS NULL OR e.entry_date <= ${to ?? null}::date)`;

/** The owner's own words around the first match. */
export function snippet(text: string, words: string[]): string {
  const flat = text.replace(/\s+/g, ' ').trim();
  if (flat.length <= SNIPPET) return flat;
  const lower = flat.toLowerCase();
  const at = Math.min(
    ...words.map((word) => lower.indexOf(word)).filter((i) => i >= 0),
    Infinity,
  );
  const start =
    at === Infinity || at < SNIPPET / 2
      ? 0
      : flat.lastIndexOf(' ', at - SNIPPET / 3) + 1;
  const part = flat.slice(start, start + SNIPPET).replace(/\s+\S*$/, '');
  return (
    (start > 0 ? '…' : '') + part + (start + SNIPPET < flat.length ? '…' : '')
  );
}
