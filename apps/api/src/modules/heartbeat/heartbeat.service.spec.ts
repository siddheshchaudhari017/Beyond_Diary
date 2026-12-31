import { Logger } from '@nestjs/common';
import { HEARTBEAT_MS, HeartbeatService } from './heartbeat.service.js';

describe('HeartbeatService', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => {
    vi.useRealTimers();
    vi.restoreAllMocks();
  });

  it('logs while running and stops on shutdown', () => {
    const log = vi.spyOn(Logger.prototype, 'log').mockReturnValue();
    const service = new HeartbeatService();

    service.onApplicationBootstrap();
    vi.advanceTimersByTime(HEARTBEAT_MS * 2);
    expect(log.mock.calls.map(([message]) => String(message))).toEqual([
      'worker started',
      'worker heartbeat',
      'worker heartbeat',
    ]);

    service.onApplicationShutdown();
    expect(vi.getTimerCount()).toBe(0);
  });
});
