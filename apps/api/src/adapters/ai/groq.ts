import { Logger } from '@nestjs/common';
import { z } from 'zod';
import { AppError } from '../../common/app-error.js';
import type { Env } from '../../config/env.js';
import type { LlmPort, SpeechToTextPort } from '../ports.js';

const BASE = 'https://api.groq.com/openai/v1';
const ATTEMPTS = 2;

const chatReply = z.object({
  choices: z.array(z.object({ message: z.object({ content: z.string() }) })),
});
const speechReply = z.object({
  text: z.string(),
  language: z.string().optional(),
  x_groq: z.object({ id: z.string() }).optional(),
});

const EXTENSIONS: Record<string, string> = {
  'audio/mp4': 'm4a',
  'audio/webm': 'webm',
  'audio/wav': 'wav',
  'audio/ogg': 'ogg',
};

/** Logs duration and status only. Diary text never reaches the logs. */
class GroqClient {
  private readonly logger = new Logger('Groq');

  constructor(private readonly env: Env) {}

  async post(
    path: string,
    body: () => BodyInit,
    headers: Record<string, string> = {},
  ): Promise<unknown> {
    for (let attempt = 1; ; attempt++) {
      const started = Date.now();
      let status = 0;
      try {
        const response = await fetch(BASE + path, {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${this.env.GROQ_API_KEY}`,
            ...headers,
          },
          body: body(),
          signal: AbortSignal.timeout(this.env.AI_TIMEOUT_MS),
        });
        status = response.status;
        if (response.ok) {
          const reply: unknown = await response.json();
          this.logger.log(`${path} ok in ${Date.now() - started} ms`);
          return reply;
        }
        await response.body?.cancel();
      } catch {
        // Handled below: no connection, a timeout or a broken reply.
      }
      this.logger.warn(`${path} failed with ${status || 'no reply'}`);
      const worthRepeating = status === 0 || status === 429 || status >= 500;
      if (!worthRepeating || attempt === ATTEMPTS) {
        throw new AppError('AI_UNAVAILABLE', 'The AI service is not available');
      }
      await new Promise((resolve) => setTimeout(resolve, 500 * attempt));
    }
  }
}

export class GroqLlm implements LlmPort {
  private readonly client: GroqClient;

  constructor(private readonly env: Env) {
    this.client = new GroqClient(env);
  }

  async completeJson(
    promptVersion: string,
    systemPrompt: string,
    userPayload: string,
    schema?: object,
  ): Promise<unknown> {
    const body = JSON.stringify({
      model: this.env.GROQ_LLM_MODEL,
      temperature: 0.2,
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: userPayload },
      ],
      response_format: schema
        ? {
            type: 'json_schema',
            json_schema: { name: promptVersion, strict: true, schema },
          }
        : { type: 'json_object' },
    });
    const reply = chatReply.safeParse(
      await this.client.post('/chat/completions', () => body, {
        'Content-Type': 'application/json',
      }),
    );
    // Undefined fails the caller's own check, which then asks for a repair.
    const content = reply.data?.choices[0]?.message.content;
    try {
      return content === undefined ? undefined : JSON.parse(content);
    } catch {
      return content;
    }
  }
}

export class GroqSpeechToText implements SpeechToTextPort {
  private readonly client: GroqClient;

  constructor(private readonly env: Env) {
    this.client = new GroqClient(env);
  }

  async transcribe(
    audio: Uint8Array,
    contentType: string,
    languageHint?: string,
  ) {
    const reply = await this.client.post('/audio/transcriptions', () => {
      const form = new FormData();
      const file = new Blob([new Uint8Array(audio)], { type: contentType });
      form.set('file', file, `entry.${EXTENSIONS[contentType] ?? 'm4a'}`);
      form.set('model', this.env.GROQ_SPEECH_MODEL);
      form.set('response_format', 'verbose_json');
      if (languageHint) form.set('language', languageHint);
      return form;
    });
    const result = speechReply.safeParse(reply);
    if (!result.success) {
      throw new AppError('AI_UNAVAILABLE', 'The AI service is not available');
    }
    return {
      text: result.data.text,
      language: result.data.language ?? languageHint ?? '',
      providerRequestId: result.data.x_groq?.id,
    };
  }
}
