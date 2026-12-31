/**
 * When a download link counts as signed. The time moves in steps of half the
 * link's life, so the same photo keeps the same address for a while and the
 * app does not fetch it again. At least half of the life is always left.
 */
export function steadyTime(expiresInSeconds: number, now = Date.now()): Date {
  const step = Math.max(Math.floor(expiresInSeconds / 2), 1) * 1000;
  return new Date(Math.floor(now / step) * step);
}
