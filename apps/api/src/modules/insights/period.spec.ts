import { moodOf } from './insights.service.js';
import { rangeOf } from './period.js';

describe('insight periods', () => {
  it.each([
    ['this_week', '2026-12-31', '2026-12-28', '2027-01-03', 4],
    ['this_week', '2026-12-27', '2026-12-21', '2026-12-27', 7],
    ['this_month', '2028-02-10', '2028-02-01', '2028-02-29', 10],
    ['last_month', '2026-01-15', '2025-12-01', '2025-12-31', 31],
    ['this_year', '2026-03-01', '2026-01-01', '2026-12-31', 60],
  ] as const)('%s on %s', (period, today, start, end, days) => {
    expect(rangeOf(period, today)).toEqual({ start, end, days });
  });

  it('names the mood of most days and averages all of them', () => {
    expect(moodOf(['happy', 'happy', 'sad', 'calm'])).toEqual({
      label: 'happy',
      score: 0.69,
    });
    expect(moodOf([])).toBeNull();
  });
});
