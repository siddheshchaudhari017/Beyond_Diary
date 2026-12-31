import { createHash } from 'node:crypto';
import { AppError } from '../../src/common/app-error.js';
import { EMBEDDING_DIMENSIONS } from '../../src/adapters/ports.js';
import type {
  BillingPort,
  EmbeddingPort,
  LlmPort,
  MailPort,
  ObjectStoragePort,
  PushPort,
  SpeechToTextPort,
} from '../../src/adapters/ports.js';

/** Returns queued replies in order. A queued error is thrown. */
class Replies<T> {
  private readonly queue: (T | Error)[] = [];

  add(...replies: (T | Error)[]): void {
    this.queue.push(...replies);
  }

  next(): T {
    const reply = this.queue.shift();
    if (reply === undefined) throw new Error('No fake reply was prepared');
    if (reply instanceof Error) throw reply;
    return reply;
  }
}

export const providerDown = () =>
  new AppError('AI_UNAVAILABLE', 'The AI service is not available');

export class FakeSpeechToText implements SpeechToTextPort {
  readonly replies = new Replies<{ text: string; language: string }>();

  async transcribe() {
    return this.replies.next();
  }
}

export class FakeLlm implements LlmPort {
  readonly replies = new Replies<object>();
  readonly calls: { promptVersion: string; userPayload: string }[] = [];

  async completeJson(
    promptVersion: string,
    _systemPrompt: string,
    userPayload: string,
  ) {
    this.calls.push({ promptVersion, userPayload });
    return this.replies.next();
  }
}

/** Texts sharing words get similar vectors, so search order can be tested. */
export class FakeEmbedding implements EmbeddingPort {
  private readonly model = 'fake-embedding';

  async embedDocuments(texts: string[]) {
    return {
      vectors: texts.map((text) => this.vector(text)),
      model: this.model,
      dimensions: EMBEDDING_DIMENSIONS,
    };
  }

  async embedQuery(text: string) {
    return {
      vector: this.vector(text),
      model: this.model,
      dimensions: EMBEDDING_DIMENSIONS,
    };
  }

  private vector(text: string): number[] {
    const vector = Array.from({ length: EMBEDDING_DIMENSIONS }, () => 0);
    for (const word of text.toLowerCase().match(/[\p{L}\p{M}\p{N}]+/gu) ?? []) {
      const hash = createHash('sha256').update(word).digest().readUInt32BE();
      vector[hash % EMBEDDING_DIMENSIONS]! += 1;
    }
    const length = Math.hypot(...vector) || 1;
    return vector.map((value) => value / length);
  }
}

export class FakeObjectStorage implements ObjectStoragePort {
  readonly objects = new Map<
    string,
    { body: Uint8Array; contentType: string }
  >();

  async signUpload(key: string) {
    return `https://storage.invalid/${key}?upload`;
  }

  async signDownload(key: string) {
    return `https://storage.invalid/${key}?download`;
  }

  async stat(key: string) {
    const object = this.objects.get(key);
    return object
      ? { byteSize: object.body.byteLength, contentType: object.contentType }
      : null;
  }

  async read(key: string) {
    const object = this.objects.get(key);
    if (!object) throw new Error('No such object');
    return object.body;
  }

  async write(key: string, body: Uint8Array, contentType: string) {
    this.objects.set(key, { body, contentType });
  }

  async deletePrefix(prefix: string) {
    for (const key of this.objects.keys()) {
      if (key.startsWith(prefix)) this.objects.delete(key);
    }
  }
}

export class FakeMail implements MailPort {
  readonly sent: { to: string; subject: string; text: string }[] = [];

  async send(mail: { to: string; subject: string; text: string }) {
    this.sent.push(mail);
  }
}

export class FakePush implements PushPort {
  readonly sent: { token: string; title: string; body: string }[] = [];
  readonly invalidTokens = new Set<string>();

  async send(token: string, message: { title: string; body: string }) {
    if (this.invalidTokens.has(token)) return 'token_invalid' as const;
    this.sent.push({ token, ...message });
    return 'sent' as const;
  }
}

type Purchase = Awaited<ReturnType<BillingPort['verify']>>;

export class FakeBilling implements BillingPort {
  readonly purchases = new Map<string, Purchase>();

  async verify(_store: string, _productId: string, purchaseToken: string) {
    return this.purchases.get(purchaseToken) ?? null;
  }
}
