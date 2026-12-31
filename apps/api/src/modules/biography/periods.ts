/**
 * One chapter covers one calendar month (D-48), so the same diary always gives
 * the same book. A chapter's place in the book comes from its month and never
 * moves. A month has a second chapter when the user edited the first one and
 * then kept writing.
 */
const PARTS = 100;

export const firstPlace = (period: string): number => {
  const [year, month] = period.split('-').map(Number);
  return (year! * 12 + month! - 1) * PARTS;
};

export const lastPlace = (period: string): number =>
  firstPlace(period) + PARTS - 1;

export const periodOf = (place: number): string => {
  const months = Math.floor(place / PARTS);
  const month = String((months % 12) + 1).padStart(2, '0');
  return `${Math.floor(months / 12)}-${month}`;
};
