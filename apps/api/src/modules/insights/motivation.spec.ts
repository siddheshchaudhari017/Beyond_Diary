import { fitting, motivate } from './motivation.js';
import type { DiaryFacts } from './motivation.js';

const facts = (changes: Partial<DiaryFacts> = {}): DiaryFacts => ({
  entries: 20,
  entriesToday: 1,
  streak: 5,
  daysSinceLastEntry: 0,
  recentMood: 0.75,
  earlierMood: 0.75,
  hardToday: false,
  newAchievements: 0,
  achievements: 0,
  ...changes,
});

describe('the character on the Home page', () => {
  it.each([
    [{ entries: 0, daysSinceLastEntry: null }, 'first_entry', 'wave', 0],
    [{ recentMood: 0.2, newAchievements: 1 }, 'hard_days', 'comfort', 0],
    [{ hardToday: true, streak: 7 }, 'hard_today', 'comfort', 0],
    [{ newAchievements: 2 }, 'achievement', 'cheer', 2],
    [{ streak: 7 }, 'streak_goal', 'cheer', 7],
    [{ streak: 150 }, 'streak_goal', 'cheer', 150],
    [
      { entriesToday: 0, streak: 0, daysSinceLastEntry: 4 },
      'come_back',
      'wave',
      4,
    ],
    [{ entriesToday: 0, daysSinceLastEntry: 1 }, 'keep_streak', 'motivate', 5],
    [{ earlierMood: 0.4 }, 'improving', 'clap', 0],
    [{}, 'steady', 'motivate', 5],
    [{ streak: 1, entriesToday: 3 }, 'done_today', 'proud', 3],
  ] as const)('%j gives %s', (changes, reason, gesture, count) => {
    expect(motivate(facts(changes))).toMatchObject({ reason, gesture, count });
  });

  it('never cheers after hard days, whatever the AI says', () => {
    const reply = {
      message: 'x',
      feeling: 'excited',
      gesture: 'cheer',
    } as const;
    expect(fitting(reply, facts({ recentMood: 0.1 }))).toEqual({
      message: 'x',
      feeling: 'grateful',
      gesture: 'comfort',
    });
    expect(fitting(reply, facts({ hardToday: true })).gesture).toBe('comfort');
    expect(fitting(reply, facts())).toEqual(reply);
  });

  it('never looks sad or angry at the user', () => {
    const reply = { message: 'x', feeling: 'angry', gesture: 'wave' } as const;
    expect(fitting(reply, facts()).feeling).toBe('happy');
  });
});
