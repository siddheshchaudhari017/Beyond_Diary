/**
 * Interfaces for outside services. Services depend on these, never on a
 * provider's SDK. Real versions arrive in the sprint that first needs them.
 */
export const EMBEDDING_DIMENSIONS = 1536;

export const SPEECH_TO_TEXT = Symbol('SPEECH_TO_TEXT');
export interface SpeechToTextPort {
  transcribe(
    audio: Uint8Array,
    contentType: string,
    languageHint?: string,
  ): Promise<{ text: string; language: string; providerRequestId?: string }>;
}

export const LLM = Symbol('LLM');
export interface LlmPort {
  /** The result is untrusted. Callers must validate it against a schema. */
  completeJson(
    promptVersion: string,
    systemPrompt: string,
    userPayload: string,
    /** JSON Schema the reply should follow. */
    schema?: object,
  ): Promise<unknown>;
}

export const EMBEDDING = Symbol('EMBEDDING');
export interface EmbeddingPort {
  embedDocuments(
    texts: string[],
  ): Promise<{ vectors: number[][]; model: string; dimensions: number }>;
  embedQuery(
    text: string,
  ): Promise<{ vector: number[]; model: string; dimensions: number }>;
}

export const OBJECT_STORAGE = Symbol('OBJECT_STORAGE');
export interface ObjectStoragePort {
  signUpload(
    key: string,
    contentType: string,
    expiresInSeconds: number,
  ): Promise<string>;
  signDownload(key: string, expiresInSeconds: number): Promise<string>;
  /** Null when nothing was uploaded. */
  stat(key: string): Promise<{ byteSize: number; contentType: string } | null>;
  read(key: string): Promise<Uint8Array>;
  write(key: string, body: Uint8Array, contentType: string): Promise<void>;
  deletePrefix(prefix: string): Promise<void>;
}

export const MAIL = Symbol('MAIL');
export interface MailPort {
  send(mail: { to: string; subject: string; text: string }): Promise<void>;
}

export const PUSH = Symbol('PUSH');
export interface PushPort {
  send(
    token: string,
    message: { title: string; body: string },
  ): Promise<'sent' | 'token_invalid'>;
}

export const BILLING = Symbol('BILLING');
export interface BillingPort {
  /** Null when the store does not recognise the purchase. */
  verify(
    store: 'google' | 'apple',
    productId: string,
    purchaseToken: string,
  ): Promise<{
    originalTransactionId: string;
    status: 'active' | 'expired' | 'revoked' | 'pending';
    expiresAt: Date | null;
  } | null>;
}

export type SocialProvider = 'google' | 'apple';

export const IDENTITY = Symbol('IDENTITY');
export interface IdentityPort {
  /** Null when the token is not genuine, is expired or is for another app. */
  verify(
    provider: SocialProvider,
    idToken: string,
    nonce?: string,
  ): Promise<{
    subject: string;
    email: string;
    emailVerified: boolean;
    displayName?: string;
  } | null>;
}
