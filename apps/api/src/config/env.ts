import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { z } from 'zod';

const DEVELOPMENT_SECRET = 'development-only-secret-not-for-deployment';
/** Nothing real is sent as this, so mail stays in the local test inbox. */
export const TEST_SENDER = 'Beyond Diary <no-reply@example.com>';
const PLACEHOLDERS = new Set(['tbd', 'change-me', 'changeme']);

const blankToUndefined = (value: unknown): unknown =>
  typeof value === 'string' && value.trim() === '' ? undefined : value;

const text = z
  .string()
  .trim()
  .refine((value) => !PLACEHOLDERS.has(value.toLowerCase()), {
    message: 'still has a placeholder value',
  });

const optional = <T extends z.ZodType>(schema: T) =>
  z.preprocess(blankToUndefined, schema.optional());

const list = z.string().transform((value) =>
  value
    .split(',')
    .map((item) => item.trim())
    .filter((item) => item !== ''),
);

const count = z.coerce.number().int().min(1);

const schema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'staging', 'production']),
    PORT: z.preprocess(
      blankToUndefined,
      z.coerce.number().int().min(1).max(65535).default(3000),
    ),
    PUBLIC_API_BASE_URL: z.url({ protocol: /^https?$/ }),
    DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
    WEB_ORIGINS: optional(list),
    JWT_ACCESS_SECRET: optional(text.min(32, 'must be at least 32 characters')),
    GROQ_API_KEY: optional(text),
    COHERE_API_KEY: optional(text),
    STORAGE: optional(z.enum(['local', 'database', 'r2'])),
    R2_ENDPOINT: optional(z.url({ protocol: /^https?$/ })),
    R2_ACCESS_KEY_ID: optional(text),
    R2_SECRET_ACCESS_KEY: optional(text),
    R2_BUCKET: optional(text),
    STORAGE_DIR: optional(text),
    GROQ_LLM_MODEL: optional(text),
    GROQ_SPEECH_MODEL: optional(text),
    AI_TIMEOUT_MS: optional(count),
    PREVIEW_TTL: optional(count),
    SIGNED_URL_TTL: optional(count),
    AUDIO_MAX_BYTES: optional(count),
    PHOTO_MAX_BYTES: optional(count),
    PHOTOS_PER_ENTRY: optional(count),
    SEARCH_MIN_SCORE: optional(z.coerce.number().min(0).max(1)),
    BOOK_WORDS_PER_PAGE: optional(count),
    BIOGRAPHY_COMPLETE_DAYS: optional(count),
    XP_PER_ENTRY: optional(count),
    XP_PER_LEVEL: optional(count),
    JWT_ACCESS_TTL: optional(count),
    JWT_REFRESH_TTL: optional(count),
    EMAIL_CODE_TTL: optional(count),
    BREVO_API_KEY: optional(text),
    SMTP_HOST: optional(text),
    SMTP_PORT: optional(count.max(65535)),
    SMTP_USER: optional(text),
    SMTP_PASS: optional(text),
    SMTP_FROM: optional(text),
    SOCIAL_LOGIN: optional(z.enum(['off', 'mock'])),
    BILLING: optional(z.enum(['off', 'mock'])),
    FREE_PREMIUM: optional(z.enum(['on', 'off'])),
    PREMIUM_PRODUCT_ID: optional(text),
    FCM_SERVICE_ACCOUNT: optional(text),
    DATA_EXPORT_MEDIA_BYTES: optional(count),
    AUTH_RATE_LIMIT_PER_MINUTE: optional(count),
    RATE_LIMIT_PER_MINUTE: optional(count),
    TRUSTED_PROXIES: optional(z.coerce.number().int().min(0).max(10)),
    JOB_MAX_ATTEMPTS: optional(count),
    WORKER_IN_API: optional(z.enum(['on', 'off'])),
  })
  .superRefine((env, ctx) => {
    if (storageOf(env) === 'r2') {
      for (const key of R2_SETTINGS) {
        if (env[key] === undefined) {
          ctx.addIssue({
            code: 'custom',
            path: [key],
            message: 'is required for R2',
          });
        }
      }
    }
    if (env.NODE_ENV !== 'staging' && env.NODE_ENV !== 'production') return;

    const required = env.BREVO_API_KEY
      ? REQUIRED_WHEN_DEPLOYED
      : [...REQUIRED_WHEN_DEPLOYED, ...SMTP_SERVER];
    for (const key of required) {
      if (env[key] === undefined) {
        ctx.addIssue({
          code: 'custom',
          path: [key],
          message: `is required in ${env.NODE_ENV}`,
        });
      }
    }
    if (env.JWT_ACCESS_SECRET === DEVELOPMENT_SECRET) {
      ctx.addIssue({
        code: 'custom',
        path: ['JWT_ACCESS_SECRET'],
        message: 'is the public development value',
      });
    }
    if (env.STORAGE === 'local') {
      ctx.addIssue({
        code: 'custom',
        path: ['STORAGE'],
        message: `local would lose files at every restart, so it is refused in ${env.NODE_ENV}`,
      });
    }
    if (env.SOCIAL_LOGIN === 'mock') {
      ctx.addIssue({
        code: 'custom',
        path: ['SOCIAL_LOGIN'],
        message: `mock would let anyone sign in, so it is refused in ${env.NODE_ENV}`,
      });
    }
    if (env.BILLING === 'mock') {
      ctx.addIssue({
        code: 'custom',
        path: ['BILLING'],
        message: `mock would give Premium away, so it is refused in ${env.NODE_ENV}`,
      });
    }
    if (!(env.WEB_ORIGINS ?? []).every(isPublicOrigin)) {
      ctx.addIssue({
        code: 'custom',
        path: ['WEB_ORIGINS'],
        message:
          'must be public https origins without a path, such as https://diary.example.com',
      });
    }
    const url = new URL(env.PUBLIC_API_BASE_URL);
    if (url.protocol !== 'https:' || url.hostname === 'localhost') {
      ctx.addIssue({
        code: 'custom',
        path: ['PUBLIC_API_BASE_URL'],
        message: 'must be a public https address',
      });
    }
  })
  // Development values only. The owner has not chosen the real ones, so
  // staging and production must set them.
  .transform((env) => ({
    ...env,
    WEB_ORIGINS: env.WEB_ORIGINS ?? [],
    JWT_ACCESS_SECRET: env.JWT_ACCESS_SECRET ?? DEVELOPMENT_SECRET,
    JWT_ACCESS_TTL: env.JWT_ACCESS_TTL ?? 15 * 60,
    JWT_REFRESH_TTL: env.JWT_REFRESH_TTL ?? 30 * 24 * 60 * 60,
    EMAIL_CODE_TTL: env.EMAIL_CODE_TTL ?? 10 * 60,
    SMTP_HOST: env.SMTP_HOST ?? '127.0.0.1',
    SMTP_PORT: env.SMTP_PORT ?? 1025,
    SMTP_FROM: env.SMTP_FROM ?? TEST_SENDER,
    SOCIAL_LOGIN:
      env.SOCIAL_LOGIN ?? (env.NODE_ENV === 'development' ? 'mock' : 'off'),
    BILLING: env.BILLING ?? (env.NODE_ENV === 'development' ? 'mock' : 'off'),
    // Gives everyone Premium while the owner's trial runs (D-60).
    FREE_PREMIUM: env.FREE_PREMIUM ?? 'off',
    // The store listing decides the real name.
    PREMIUM_PRODUCT_ID: env.PREMIUM_PRODUCT_ID ?? 'premium_export',
    DATA_EXPORT_MEDIA_BYTES: env.DATA_EXPORT_MEDIA_BYTES ?? 200 * 1024 * 1024,
    AUTH_RATE_LIMIT_PER_MINUTE: env.AUTH_RATE_LIMIT_PER_MINUTE ?? 10,
    RATE_LIMIT_PER_MINUTE: env.RATE_LIMIT_PER_MINUTE ?? 300,
    // Zero believes no forwarded address, so nobody can invent one.
    TRUSTED_PROXIES: env.TRUSTED_PROXIES ?? 0,
    JOB_MAX_ATTEMPTS: env.JOB_MAX_ATTEMPTS ?? 3,
    // Only for a trial on one small server. Jobs wait while it sleeps.
    WORKER_IN_API: env.WORKER_IN_API ?? 'off',
    STORAGE: storageOf(env),
    STORAGE_DIR:
      env.STORAGE_DIR ?? join(import.meta.dirname, '../../../../.data/media'),
    // Decided in D-30, D-29 and D-46. Changing them needs no new code.
    GROQ_LLM_MODEL: env.GROQ_LLM_MODEL ?? 'openai/gpt-oss-120b',
    GROQ_SPEECH_MODEL: env.GROQ_SPEECH_MODEL ?? 'whisper-large-v3',
    AI_TIMEOUT_MS: env.AI_TIMEOUT_MS ?? 30_000,
    PREVIEW_TTL: env.PREVIEW_TTL ?? 24 * 60 * 60,
    SIGNED_URL_TTL: env.SIGNED_URL_TTL ?? 10 * 60,
    AUDIO_MAX_BYTES: env.AUDIO_MAX_BYTES ?? 25 * 1024 * 1024,
    PHOTO_MAX_BYTES: env.PHOTO_MAX_BYTES ?? 10 * 1024 * 1024,
    PHOTOS_PER_ENTRY: env.PHOTOS_PER_ENTRY ?? 5,
    // Provisional until search quality is measured on real samples.
    SEARCH_MIN_SCORE: env.SEARCH_MIN_SCORE ?? 0.15,
    // D-48: a full year of recorded days makes a complete book.
    BOOK_WORDS_PER_PAGE: env.BOOK_WORDS_PER_PAGE ?? 250,
    BIOGRAPHY_COMPLETE_DAYS: env.BIOGRAPHY_COMPLETE_DAYS ?? 365,
    XP_PER_ENTRY: env.XP_PER_ENTRY ?? 20,
    XP_PER_LEVEL: env.XP_PER_LEVEL ?? 100,
  }));

const REQUIRED_WHEN_DEPLOYED = [
  'JWT_ACCESS_SECRET',
  'GROQ_API_KEY',
  'COHERE_API_KEY',
  'JWT_ACCESS_TTL',
  'JWT_REFRESH_TTL',
  'EMAIL_CODE_TTL',
  'SMTP_FROM',
  'AUTH_RATE_LIMIT_PER_MINUTE',
  'RATE_LIMIT_PER_MINUTE',
  'JOB_MAX_ATTEMPTS',
] as const;
/** Exactly what a browser sends as its origin, so a typing mistake is noticed. */
function isPublicOrigin(value: string): boolean {
  const url = URL.canParse(value) ? new URL(value) : null;
  return (
    url?.protocol === 'https:' &&
    url.origin === value &&
    !/(^|\.)localhost$|^127\.|^\[/.test(url.hostname)
  );
}

const R2_SETTINGS = [
  'R2_ENDPOINT',
  'R2_ACCESS_KEY_ID',
  'R2_SECRET_ACCESS_KEY',
  'R2_BUCKET',
] as const;

/** R2 as soon as one of its settings is given, so none can be forgotten. */
function storageOf(
  env: { NODE_ENV: string; STORAGE?: 'local' | 'database' | 'r2' } & {
    [key in (typeof R2_SETTINGS)[number]]?: string;
  },
): 'local' | 'database' | 'r2' {
  if (env.STORAGE) return env.STORAGE;
  if (R2_SETTINGS.some((key) => env[key] !== undefined)) return 'r2';
  return env.NODE_ENV === 'staging' || env.NODE_ENV === 'production'
    ? 'database'
    : 'local';
}

/** Not needed when Brevo sends the mail. */
const SMTP_SERVER = [
  'SMTP_HOST',
  'SMTP_PORT',
  'SMTP_USER',
  'SMTP_PASS',
] as const;

export type Env = Readonly<z.infer<typeof schema>>;

/** Lists setting names and reasons only. It never contains their values. */
export class ConfigError extends Error {
  constructor(problems: string[]) {
    super(
      `Invalid configuration:\n${problems.map((p) => `  - ${p}`).join('\n')}`,
    );
    this.name = 'ConfigError';
  }
}

export function parseEnv(source: Record<string, string | undefined>): Env {
  const result = schema.safeParse(source);
  if (result.success) return Object.freeze(result.data);

  throw new ConfigError(
    result.error.issues.map((issue) => {
      const key = issue.path.join('.');
      const missing = source[key] === undefined || source[key]?.trim() === '';
      return `${key}: ${missing && issue.code !== 'custom' ? 'is missing' : issue.message}`;
    }),
  );
}

/** Reads the repository's .env file when present. Real variables take priority. */
export function loadEnv(): Env {
  const file = join(import.meta.dirname, '../../../../.env');
  if (existsSync(file)) process.loadEnvFile(file);
  return parseEnv(process.env);
}
