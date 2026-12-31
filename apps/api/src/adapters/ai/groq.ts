import { z } from 'zod';
import { AppError } from '../../common/app-error.js';
import type { Env } from '../../config/env.js';
import type { LlmPort, SpeechToTextPort } from '../ports.js';
import { AiClient } from './ai-client.js';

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

const client = (env: Env) =>
  new AiClient('Groq', {
    base: 'https://api.groq.com/openai/v1',
    key: env.GROQ_API_KEY,
    timeoutMs: env.AI_TIMEOUT_MS,
  });

export class GroqLlm implements LlmPort {
  private readonly client: AiClient;

  constructor(private readonly env: Env) {
    this.client = client(env);
  }

  async completeJson(
    promptVersion: string,
    systemPrompt: string,
    userPayload: string,
    schema?: object,
  ): Promise<unknown> {
    const request = {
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
    };
    const reply = chatReply.safeParse(
      await this.client.postJson('/chat/completions', request),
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
  private readonly client: AiClient;

  constructor(private readonly env: Env) {
    this.client = client(env);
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
