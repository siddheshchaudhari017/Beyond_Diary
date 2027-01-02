import request from 'supertest';
import { createTestApp } from './support/test-app.js';

const SITE = 'https://diary.example.com';

describe('the website', () => {
  const ask = async (settings: Record<string, string>, origin: string) => {
    const app = await createTestApp(settings);
    try {
      // What a browser asks before it sends a token or a file.
      const { headers } = await request(app.getHttpServer())
        .options('/v1/me')
        .set('Origin', origin)
        .set('Access-Control-Request-Method', 'PUT')
        .set('Access-Control-Request-Headers', 'authorization,content-type');
      return headers;
    } finally {
      await app.close();
    }
  };

  it('may call the API from its own address only', async () => {
    const settings = { WEB_ORIGINS: `https://other.example.com, ${SITE}` };
    const allowed = await ask(settings, SITE);
    expect(allowed['access-control-allow-origin']).toBe(SITE);
    expect(allowed['access-control-allow-methods']).toContain('PUT');
    expect(allowed['access-control-allow-headers']).toContain('authorization');
    for (const origin of [
      'https://evil.example.com',
      'http://localhost:5050',
    ]) {
      expect(await ask(settings, origin)).not.toHaveProperty(
        'access-control-allow-origin',
      );
    }
  });

  it('may not call it when no address is set', async () => {
    expect(await ask({}, SITE)).not.toHaveProperty(
      'access-control-allow-origin',
    );
  });
});
