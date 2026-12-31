import { Logger } from '@nestjs/common';
import { AppError } from '../../common/app-error.js';

const ATTEMPTS = 2;

/** Logs duration and status only. Diary text never reaches the logs. */
export class AiClient {
  private readonly logger: Logger;

  constructor(
    name: string,
    private readonly options: { base: string; key?: string; timeoutMs: number },
  ) {
    this.logger = new Logger(name);
  }

  /** The body is a function, because a sent form cannot be sent again. */
  async post(
    path: string,
    body: () => BodyInit,
    headers: Record<string, string> = {},
  ): Promise<unknown> {
    for (let attempt = 1; ; attempt++) {
      const started = Date.now();
      let status = 0;
      try {
        const response = await fetch(this.options.base + path, {
          method: 'POST',
          headers: { Authorization: `Bearer ${this.options.key}`, ...headers },
          body: body(),
          signal: AbortSignal.timeout(this.options.timeoutMs),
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

  postJson(path: string, body: object): Promise<unknown> {
    const text = JSON.stringify(body);
    return this.post(path, () => text, { 'Content-Type': 'application/json' });
  }
}
