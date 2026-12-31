-- The badges drawn on the boards. Goals are data, so changing one needs only
-- a new migration (D-46).
INSERT INTO badges (code, name, description, rule_type, goal) VALUES
  ('early_bird', 'Early Bird', 'Write an entry before 8 AM', 'early_entries', 1),
  ('streak_champion', 'Streak Champion', 'Keep a 14 day streak', 'streak', 14),
  ('story_keeper', 'Story Keeper', 'Write 30 entries', 'entries', 30),
  ('story_writer', 'Story Writer', 'Write 50 entries', 'entries', 50),
  ('consistent_one', 'Consistent One', 'Keep a 30 day streak', 'streak', 30),
  ('explorer', 'Explorer', 'Try all 10 categories', 'categories', 10),
  ('legend', 'Legend', 'Keep a 100 day streak', 'streak', 100);

-- The best streak and early entries stay counted after a streak ends or an
-- entry is deleted.
ALTER TABLE gamification ADD COLUMN best_streak integer NOT NULL DEFAULT 0;
ALTER TABLE gamification ADD COLUMN early_entries integer NOT NULL DEFAULT 0;

-- The owner made Cartoon the main theme (D-47). Nothing is released yet, so
-- accounts that have the old default move with it.
ALTER TABLE preferences ALTER COLUMN theme SET DEFAULT 'cartoon';
UPDATE preferences SET theme = 'cartoon' WHERE theme = 'light';
