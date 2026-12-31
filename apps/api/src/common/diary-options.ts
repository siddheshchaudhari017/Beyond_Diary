/**
 * Moods and categories (D-46). The app has the same codes and shows their
 * names in the user's language. The calendar draws the four mood levels.
 */
export const MOODS = [
  'happy',
  'excited',
  'grateful',
  'calm',
  'reflective',
  'tired',
  'sad',
  'stressed',
  'angry',
] as const;
export type Mood = (typeof MOODS)[number];

export const CATEGORIES = [
  'achievement',
  'personal',
  'learning',
  'family',
  'work',
  'health',
  'friends',
  'travel',
  'hobbies',
  'money',
] as const;
export type Category = (typeof CATEGORIES)[number];
