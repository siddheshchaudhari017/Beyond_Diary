import { currentStreak, nextStreak } from './gamification.service.js';

describe('streak', () => {
  it.each([
    ['first entry', 0, null, '2026-05-25', 1],
    ['the next day', 4, '2026-05-24', '2026-05-25', 5],
    ['a second entry the same day', 4, '2026-05-25', '2026-05-25', 4],
    ['a missed day', 4, '2026-05-23', '2026-05-25', 1],
    ['across a month', 4, '2026-04-30', '2026-05-01', 5],
    ['across a leap day', 4, '2028-02-29', '2028-03-01', 5],
    ['across a year', 4, '2026-12-31', '2027-01-01', 5],
    ['after flying west', 4, '2026-05-26', '2026-05-25', 4],
  ])('%s', (_, streak, last, today, expected) => {
    expect(nextStreak(streak, last, today)).toBe(expected);
  });

  it('is shown until a whole day has passed', () => {
    expect(currentStreak(4, '2026-05-24', '2026-05-25')).toBe(4);
    expect(currentStreak(4, '2026-05-23', '2026-05-25')).toBe(0);
    expect(currentStreak(0, null, '2026-05-25')).toBe(0);
  });
});
