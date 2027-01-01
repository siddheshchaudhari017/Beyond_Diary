import { z } from 'zod';
import { MOODS } from '../../common/diary-options.js';
import type { Mood } from '../../common/diary-options.js';

/** What the user's character can do with its hands on the Home page. */
export const GESTURES = [
  'wave',
  'cheer',
  'motivate',
  'clap',
  'proud',
  'comfort',
  'think',
] as const;
export type Gesture = (typeof GESTURES)[number];

/** Why the character behaves like this. The app has words for each. */
export type Reason =
  | 'first_entry'
  | 'hard_days'
  | 'hard_today'
  | 'achievement'
  | 'streak_goal'
  | 'improving'
  | 'done_today'
  | 'keep_streak'
  | 'come_back'
  | 'steady';

/** Everything is counted in the database, from the whole diary. */
export type DiaryFacts = {
  entries: number;
  entriesToday: number;
  streak: number;
  /** Null without any entry. */
  daysSinceLastEntry: number | null;
  /** From 0 to 1 over seven days. Null without moods. */
  recentMood: number | null;
  /** The three weeks before those seven days. */
  earlierMood: number | null;
  /** The last thing written today was about something hard. */
  hardToday: boolean;
  /** Achievements and milestones of yesterday and today. */
  newAchievements: number;
  achievements: number;
};

export type Motivation = {
  reason: Reason;
  /** The number that belongs to the reason, such as the days of the streak. */
  count: number;
  feeling: Mood;
  gesture: Gesture;
};

const HARD = 0.35;
const CLEARLY_BETTER = 0.15;
const isStreakGoal = (days: number) =>
  [3, 7, 14, 21, 30, 50].includes(days) || (days >= 100 && days % 50 === 0);

export const isHard = (mood: number | null | undefined): boolean =>
  typeof mood === 'number' && mood <= HARD;
/** After something hard nobody wants to be cheered at. */
const needsComfort = (facts: DiaryFacts): boolean =>
  facts.hardToday || isHard(facts.recentMood);
const GENTLE: readonly Gesture[] = ['comfort', 'wave', 'think'];
const SOFT: readonly Mood[] = ['grateful', 'calm', 'reflective'];
/** Faces that lift someone up. A sad character would not. */
const UPLIFTING: readonly Mood[] = ['happy', 'excited', ...SOFT];

/** What the numbers alone say. Used without an AI and until it answers. */
export function motivate(facts: DiaryFacts): Motivation {
  const away = facts.daysSinceLastEntry;
  if (facts.entries === 0 || away === null) {
    return {
      reason: 'first_entry',
      count: 0,
      feeling: 'happy',
      gesture: 'wave',
    };
  }
  if (needsComfort(facts)) {
    return {
      reason: isHard(facts.recentMood) ? 'hard_days' : 'hard_today',
      count: 0,
      feeling: 'grateful',
      gesture: 'comfort',
    };
  }
  if (facts.newAchievements > 0) {
    return {
      reason: 'achievement',
      count: facts.newAchievements,
      feeling: 'excited',
      gesture: 'cheer',
    };
  }
  if (facts.entriesToday > 0 && isStreakGoal(facts.streak)) {
    return {
      reason: 'streak_goal',
      count: facts.streak,
      feeling: 'excited',
      gesture: 'cheer',
    };
  }
  if (away > 1) {
    return {
      reason: 'come_back',
      count: away,
      feeling: 'happy',
      gesture: 'wave',
    };
  }
  if (facts.entriesToday === 0) {
    return {
      reason: 'keep_streak',
      count: facts.streak,
      feeling: 'happy',
      gesture: 'motivate',
    };
  }
  if (
    facts.recentMood !== null &&
    facts.earlierMood !== null &&
    facts.recentMood - facts.earlierMood >= CLEARLY_BETTER
  ) {
    return { reason: 'improving', count: 0, feeling: 'happy', gesture: 'clap' };
  }
  return facts.streak > 1
    ? {
        reason: 'steady',
        count: facts.streak,
        feeling: 'happy',
        gesture: 'motivate',
      }
    : {
        reason: 'done_today',
        count: facts.entriesToday,
        feeling: 'happy',
        gesture: 'proud',
      };
}

export const MOTIVATION_FORMAT = {
  type: 'object',
  additionalProperties: false,
  required: ['message', 'feeling', 'gesture'],
  properties: {
    message: { type: 'string' },
    feeling: { type: 'string', enum: [...UPLIFTING] },
    gesture: { type: 'string', enum: [...GESTURES] },
  },
};
export const motivationReply = z.object({
  message: z.string().trim().min(1).max(110),
  feeling: z.enum(MOODS),
  gesture: z.enum(GESTURES),
});
export type MotivationReply = z.infer<typeof motivationReply>;

/** The AI chooses, but never a dance on a sad day. */
export function fitting(
  reply: MotivationReply,
  facts: DiaryFacts,
): MotivationReply {
  const hard = needsComfort(facts);
  const gestures = hard ? GENTLE : GESTURES;
  const feelings = hard ? SOFT : UPLIFTING;
  return {
    message: reply.message,
    gesture: gestures.includes(reply.gesture) ? reply.gesture : 'comfort',
    feeling: feelings.includes(reply.feeling)
      ? reply.feeling
      : hard
        ? 'grateful'
        : 'happy',
  };
}
