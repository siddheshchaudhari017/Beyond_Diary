import { R2Storage } from '../src/adapters/storage/r2-storage.js';
import { steadyTime } from '../src/adapters/storage/steady-time.js';
import { testEnv } from './support/test-app.js';

const at = (time: string) => Date.parse(`2026-05-25T${time}Z`);

describe('download links', () => {
  afterEach(() => vi.useRealTimers());

  it('stay the same for half of their life', () => {
    expect(steadyTime(600, at('10:04:59'))).toEqual(new Date(at('10:00:00')));
    expect(steadyTime(600, at('10:05:00'))).toEqual(new Date(at('10:05:00')));
    expect(steadyTime(1, at('10:05:00'))).toEqual(new Date(at('10:05:00')));
  });

  it('are signed for that moment on R2, but uploads for now', async () => {
    const storage = new R2Storage(
      testEnv({
        R2_ENDPOINT: 'https://r2.test',
        R2_ACCESS_KEY_ID: 'id',
        R2_SECRET_ACCESS_KEY: 'secret',
        R2_BUCKET: 'diary',
      }),
    );
    vi.useFakeTimers({ now: at('10:01:00') });
    const first = await storage.signDownload('users/1/a.jpg', 600);
    vi.setSystemTime(at('10:04:00'));
    expect(await storage.signDownload('users/1/a.jpg', 600)).toBe(first);
    expect(new URL(first).searchParams.get('X-Amz-Date')).toBe(
      '20260525T100000Z',
    );
    expect(new URL(first).searchParams.get('X-Amz-Expires')).toBe('600');
    vi.setSystemTime(at('10:05:00'));
    expect(await storage.signDownload('users/1/a.jpg', 600)).not.toBe(first);

    const upload = await storage.signUpload('users/1/b.jpg', 'image/jpeg', 600);
    expect(new URL(upload).searchParams.get('X-Amz-Date')).toBe(
      '20260525T100500Z',
    );
  });
});
