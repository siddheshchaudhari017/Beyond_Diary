import { ConfigError, parseEnv } from './env.js';

const development = {
  NODE_ENV: 'development',
  PUBLIC_API_BASE_URL: 'http://localhost:3000',
  DATABASE_URL: 'postgres://user:pass@localhost:5433/db',
};

const production = {
  ...development,
  NODE_ENV: 'production',
  PUBLIC_API_BASE_URL: 'https://api.example.com',
  JWT_ACCESS_SECRET: 'x'.repeat(32),
  GROQ_API_KEY: 'groq',
  COHERE_API_KEY: 'cohere',
  R2_ENDPOINT: 'https://r2.example.com',
  R2_ACCESS_KEY_ID: 'id',
  R2_SECRET_ACCESS_KEY: 'secret',
  R2_BUCKET: 'bucket',
  JWT_ACCESS_TTL: '900',
  JWT_REFRESH_TTL: '86400',
  EMAIL_CODE_TTL: '600',
  SMTP_HOST: 'smtp.example.com',
  SMTP_PORT: '587',
  SMTP_USER: 'user',
  SMTP_PASS: 'pass',
  SMTP_FROM: 'diary@example.com',
  AUTH_RATE_LIMIT_PER_MINUTE: '10',
  RATE_LIMIT_PER_MINUTE: '60',
  JOB_MAX_ATTEMPTS: '5',
};

describe('parseEnv', () => {
  it('accepts minimal development settings and defaults the port', () => {
    expect(parseEnv(development).PORT).toBe(3000);
  });

  it('treats blank optional settings as not set', () => {
    expect(
      parseEnv({ ...development, GROQ_API_KEY: '  ' }).GROQ_API_KEY,
    ).toBeUndefined();
  });

  it('names every missing setting', () => {
    expect(() => parseEnv({})).toThrow(
      /NODE_ENV: is missing[\s\S]*PUBLIC_API_BASE_URL: is missing[\s\S]*DATABASE_URL: is missing/,
    );
  });

  it.each(['0', '70000', 'abc', '30.5'])('rejects port %s', (PORT) => {
    expect(() => parseEnv({ ...development, PORT })).toThrow(ConfigError);
  });

  it('rejects a database address that is not PostgreSQL', () => {
    expect(() =>
      parseEnv({ ...development, DATABASE_URL: 'mysql://localhost/db' }),
    ).toThrow(/DATABASE_URL/);
  });

  it('refuses mock sign-in and the development secret when deployed', () => {
    expect(() => parseEnv({ ...production, SOCIAL_LOGIN: 'mock' })).toThrow(
      /SOCIAL_LOGIN/,
    );
    expect(parseEnv(production).SOCIAL_LOGIN).toBe('off');
    expect(() =>
      parseEnv({
        ...production,
        JWT_ACCESS_SECRET: parseEnv(development).JWT_ACCESS_SECRET,
      }),
    ).toThrow(/JWT_ACCESS_SECRET/);
  });

  it('accepts complete production settings', () => {
    expect(parseEnv(production).NODE_ENV).toBe('production');
  });

  it.each(['JWT_ACCESS_SECRET', 'GROQ_API_KEY', 'COHERE_API_KEY', 'SMTP_HOST'])(
    'requires %s in staging and production',
    (key) => {
      for (const NODE_ENV of ['staging', 'production']) {
        expect(() => parseEnv({ ...production, NODE_ENV, [key]: '' })).toThrow(
          `${key}: is required in ${NODE_ENV}`,
        );
      }
    },
  );

  it('keeps files on R2, in the database or in a local folder', () => {
    const noR2 = {
      ...production,
      R2_ENDPOINT: '',
      R2_ACCESS_KEY_ID: '',
      R2_SECRET_ACCESS_KEY: '',
      R2_BUCKET: '',
    };
    expect(parseEnv(production).STORAGE).toBe('r2');
    expect(parseEnv(noR2).STORAGE).toBe('database');
    expect(parseEnv(development).STORAGE).toBe('local');
    expect(parseEnv({ ...production, STORAGE: 'database' }).STORAGE).toBe(
      'database',
    );
    expect(() => parseEnv({ ...noR2, STORAGE: 'local' })).toThrow(/STORAGE/);
    expect(() => parseEnv({ ...noR2, STORAGE: 'r2' })).toThrow(/R2_BUCKET/);
  });

  it.each([
    'R2_ENDPOINT',
    'R2_ACCESS_KEY_ID',
    'R2_SECRET_ACCESS_KEY',
    'R2_BUCKET',
  ])('notices when only %s of R2 is missing', (key) => {
    expect(() => parseEnv({ ...production, [key]: '' })).toThrow(
      `${key}: is required for R2`,
    );
  });

  it('needs no SMTP server when Brevo sends the mail', () => {
    const brevo = {
      ...production,
      SMTP_HOST: '',
      SMTP_PORT: '',
      SMTP_USER: '',
      SMTP_PASS: '',
      BREVO_API_KEY: 'key',
    };
    expect(parseEnv(brevo).BREVO_API_KEY).toBe('key');
    expect(() => parseEnv({ ...brevo, SMTP_FROM: '' })).toThrow(/SMTP_FROM/);
  });

  it.each(['http://api.example.com', 'https://localhost'])(
    'rejects %s as a production address',
    (PUBLIC_API_BASE_URL) => {
      expect(() => parseEnv({ ...production, PUBLIC_API_BASE_URL })).toThrow(
        /public https address/,
      );
    },
  );

  it('reads the addresses of the website', () => {
    expect(parseEnv(production).WEB_ORIGINS).toEqual([]);
    expect(parseEnv({ ...production, WEB_ORIGINS: ' ' }).WEB_ORIGINS).toEqual(
      [],
    );
    expect(
      parseEnv({
        ...production,
        WEB_ORIGINS:
          'https://web-phi-sable-85.vercel.app, https://diary.example.com',
      }).WEB_ORIGINS,
    ).toEqual([
      'https://web-phi-sable-85.vercel.app',
      'https://diary.example.com',
    ]);
  });

  it.each([
    'http://diary.example.com',
    'https://localhost',
    'https://diary.example.com/app',
    '*',
    'https://diary.example.com, http://other.example.com',
  ])('rejects %s as a website address in production', (WEB_ORIGINS) => {
    expect(() => parseEnv({ ...production, WEB_ORIGINS })).toThrow(
      /WEB_ORIGINS: must be public https origins/,
    );
  });

  it.each(['TBD', 'change-me'])('rejects the placeholder %s', (value) => {
    expect(() => parseEnv({ ...production, GROQ_API_KEY: value })).toThrow(
      /GROQ_API_KEY: still has a placeholder/,
    );
  });

  it('never prints a rejected value', () => {
    const secret = 'short-secret-value';
    let message = '';
    try {
      parseEnv({
        ...production,
        JWT_ACCESS_SECRET: secret,
        DATABASE_URL: `mysql://${secret}`,
      });
    } catch (error) {
      message = (error as Error).message;
    }
    expect(message).toContain('JWT_ACCESS_SECRET');
    expect(message).toContain('DATABASE_URL');
    expect(message).not.toContain(secret);
  });
});
