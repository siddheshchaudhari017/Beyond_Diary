import { z } from 'zod';
import { AppError } from '../../common/app-error.js';
import type { Env } from '../../config/env.js';
import { EMBEDDING_DIMENSIONS } from '../ports.js';
import type { EmbeddingPort } from '../ports.js';
import { AiClient } from './ai-client.js';

/** Fixed: vectors of different models can never be compared. */
const MODEL = 'embed-v4.0';
const TEXTS_PER_CALL = 96;

const replySchema = z.object({
  embeddings: z.object({
    float: z.array(z.array(z.number()).length(EMBEDDING_DIMENSIONS)),
  }),
});

export class CohereEmbedding implements EmbeddingPort {
  private readonly client: AiClient;

  constructor(env: Env) {
    this.client = new AiClient('Cohere', {
      base: 'https://api.cohere.com/v2',
      key: env.COHERE_API_KEY,
      timeoutMs: env.AI_TIMEOUT_MS,
    });
  }

  async embedDocuments(texts: string[]) {
    const vectors: number[][] = [];
    for (let i = 0; i < texts.length; i += TEXTS_PER_CALL) {
      vectors.push(
        ...(await this.embed(
          texts.slice(i, i + TEXTS_PER_CALL),
          'search_document',
        )),
      );
    }
    return { vectors, model: MODEL, dimensions: EMBEDDING_DIMENSIONS };
  }

  async embedQuery(text: string) {
    const [vector] = await this.embed([text], 'search_query');
    return { vector: vector!, model: MODEL, dimensions: EMBEDDING_DIMENSIONS };
  }

  private async embed(texts: string[], inputType: string): Promise<number[][]> {
    const reply = replySchema.safeParse(
      await this.client.postJson('/embed', {
        model: MODEL,
        texts,
        input_type: inputType,
        embedding_types: ['float'],
        output_dimension: EMBEDDING_DIMENSIONS,
      }),
    );
    if (reply.data?.embeddings.float.length !== texts.length) {
      throw new AppError('AI_UNAVAILABLE', 'The AI service is not available');
    }
    return reply.data.embeddings.float;
  }
}
