import { Global, Module } from '@nestjs/common';
import { ENV } from '../config/config.module.js';
import { TEST_SENDER } from '../config/env.js';
import type { Env } from '../config/env.js';
import { DATABASE } from '../database/database.module.js';
import type { Database } from '../database/database.module.js';
import { MockIdentity } from './identity/mock-identity.js';
import { CohereEmbedding } from './ai/cohere.js';
import { GroqLlm, GroqSpeechToText } from './ai/groq.js';
import {
  MissingEmbedding,
  MissingLlm,
  MissingSpeechToText,
} from './ai/missing.js';
import { BrevoMail } from './mail/brevo-mail.js';
import { SmtpMail } from './mail/smtp-mail.js';
import { MockBilling } from './billing/mock-billing.js';
import { FcmPush } from './push/fcm-push.js';
import {
  BILLING,
  EMBEDDING,
  IDENTITY,
  LLM,
  MAIL,
  OBJECT_STORAGE,
  PUSH,
  SPEECH_TO_TEXT,
} from './ports.js';
import { DatabaseStorage } from './storage/database-storage.js';
import { LocalStorage } from './storage/local-storage.js';
import { R2Storage } from './storage/r2-storage.js';

@Global()
@Module({
  providers: [
    {
      provide: MAIL,
      inject: [ENV],
      useFactory: (env: Env) =>
        env.BREVO_API_KEY && env.SMTP_FROM !== TEST_SENDER
          ? new BrevoMail(env.BREVO_API_KEY, env.SMTP_FROM)
          : new SmtpMail(env),
    },
    {
      provide: OBJECT_STORAGE,
      inject: [ENV, DATABASE],
      useFactory: (env: Env, db: Database) => {
        if (env.STORAGE === 'r2') return new R2Storage(env);
        if (env.STORAGE === 'database') return new DatabaseStorage(env, db);
        return new LocalStorage(env);
      },
    },
    {
      provide: LLM,
      inject: [ENV],
      useFactory: (env: Env) =>
        env.GROQ_API_KEY ? new GroqLlm(env) : new MissingLlm(),
    },
    {
      provide: SPEECH_TO_TEXT,
      inject: [ENV],
      useFactory: (env: Env) =>
        env.GROQ_API_KEY
          ? new GroqSpeechToText(env)
          : new MissingSpeechToText(),
    },
    {
      provide: EMBEDDING,
      inject: [ENV],
      useFactory: (env: Env) =>
        env.COHERE_API_KEY ? new CohereEmbedding(env) : new MissingEmbedding(),
    },
    {
      provide: PUSH,
      inject: [ENV],
      // Null until the project has Firebase. Email reminders still work.
      useFactory: (env: Env) =>
        env.FCM_SERVICE_ACCOUNT ? new FcmPush(env.FCM_SERVICE_ACCOUNT) : null,
    },
    {
      provide: BILLING,
      inject: [ENV],
      // Null until the store accounts exist.
      useFactory: (env: Env) =>
        env.BILLING === 'mock' ? new MockBilling() : null,
    },
    {
      provide: IDENTITY,
      inject: [ENV],
      // Null until real Google and Apple sign-in are added.
      useFactory: (env: Env) =>
        env.SOCIAL_LOGIN === 'mock' ? new MockIdentity() : null,
    },
  ],
  exports: [
    MAIL,
    IDENTITY,
    OBJECT_STORAGE,
    LLM,
    SPEECH_TO_TEXT,
    EMBEDDING,
    PUSH,
    BILLING,
  ],
})
export class AdaptersModule {}
