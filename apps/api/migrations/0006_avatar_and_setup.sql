-- The cartoon character a user puts together (D-56). The server checks every
-- part against its catalogue before it is stored.
ALTER TABLE users ADD COLUMN avatar jsonb;

-- Null until the first-time setup was finished or skipped. People who already
-- have an account are not asked again.
ALTER TABLE users ADD COLUMN setup_completed_at timestamptz;
UPDATE users SET setup_completed_at = now();

-- New accounts are reminded at 8:30 PM unless they choose otherwise.
ALTER TABLE preferences ALTER COLUMN reminder_time SET DEFAULT '20:30';
