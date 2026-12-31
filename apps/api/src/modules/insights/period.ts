export const PERIODS = [
  'this_week',
  'this_month',
  'last_month',
  'this_year',
] as const;
export type Period = (typeof PERIODS)[number];

/** Everything ever written. Offered for moods, which need no AI. */
export const ALL_TIME = 'all_time';

/** Both days belong to the period. Dates are `YYYY-MM-DD`. */
export type Range = { start: string; end: string; days: number };

const day = (date: Date): string => date.toISOString().slice(0, 10);
const DAY_MS = 86_400_000;

/** `days` counts only the days up to today. */
export function rangeOf(period: Period, today: string): Range {
  const now = new Date(`${today}T00:00:00Z`);
  const [year, month] = [now.getUTCFullYear(), now.getUTCMonth()];
  const monday = new Date(now.getTime() - ((now.getUTCDay() + 6) % 7) * DAY_MS);
  const [start, end] = {
    this_week: [monday, new Date(monday.getTime() + 6 * DAY_MS)],
    this_month: [
      new Date(Date.UTC(year, month, 1)),
      new Date(Date.UTC(year, month + 1, 0)),
    ],
    last_month: [
      new Date(Date.UTC(year, month - 1, 1)),
      new Date(Date.UTC(year, month, 0)),
    ],
    this_year: [
      new Date(Date.UTC(year, 0, 1)),
      new Date(Date.UTC(year, 11, 31)),
    ],
  }[period] as [Date, Date];
  const last = Math.min(end.getTime(), now.getTime());
  return {
    start: day(start),
    end: day(end),
    days: Math.round((last - start.getTime()) / DAY_MS) + 1,
  };
}
