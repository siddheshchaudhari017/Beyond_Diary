-- Document 07 schema with corrections DB-01 to DB-10.
-- Keys that pair an id with user_id stop a row from pointing at another
-- user's data. Never edit this file after it has been applied.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email citext NOT NULL,
  password_hash text,
  display_name text NOT NULL,
  photo_object_key text,
  timezone text NOT NULL DEFAULT 'UTC',
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','deleted')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE TABLE identities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('password','google','apple')),
  provider_subject text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider, provider_subject)
);

CREATE TABLE sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  family_id uuid NOT NULL,
  refresh_token_hash text NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE preferences (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  language text NOT NULL DEFAULT 'en',
  biography_style text NOT NULL DEFAULT 'storytelling',
  theme text NOT NULL DEFAULT 'cartoon',
  reminder_time time,
  reminder_sound text,
  email_reminders boolean NOT NULL DEFAULT true,
  push_reminders boolean NOT NULL DEFAULT true,
  backup_sync boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE preview_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  input_type text NOT NULL CHECK (input_type IN ('text','voice')),
  raw_text text NOT NULL,
  refined_text text NOT NULL,
  language text,
  mood text,
  category text,
  is_milestone boolean NOT NULL DEFAULT false,
  milestone_title text,
  extraction jsonb NOT NULL,
  prompt_version text,
  audio_object_key text,
  consumed_at timestamptz,
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  preview_id uuid UNIQUE,
  entry_date date NOT NULL,
  input_type text NOT NULL CHECK (input_type IN ('text','voice')),
  raw_text text NOT NULL,
  refined_text text NOT NULL,
  language text,
  mood text,
  category text,
  is_milestone boolean NOT NULL DEFAULT false,
  is_bookmarked boolean NOT NULL DEFAULT false,
  audio_object_key text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, user_id)
);

CREATE TABLE memories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid NOT NULL UNIQUE,
  summary text NOT NULL,
  events jsonb NOT NULL DEFAULT '[]',
  people jsonb NOT NULL DEFAULT '[]',
  emotions jsonb NOT NULL DEFAULT '[]',
  learnings jsonb NOT NULL DEFAULT '[]',
  challenges jsonb NOT NULL DEFAULT '[]',
  achievements jsonb NOT NULL DEFAULT '[]',
  prompt_version text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, user_id),
  FOREIGN KEY (entry_id, user_id) REFERENCES entries (id, user_id) ON DELETE CASCADE
);

CREATE TABLE memory_embeddings (
  memory_id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  embedding vector(1536) NOT NULL,
  embedding_model text NOT NULL,
  embedding_dimensions integer NOT NULL DEFAULT 1536 CHECK (embedding_dimensions = 1536),
  source_text_hash text NOT NULL,
  embedded_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (memory_id, user_id) REFERENCES memories (id, user_id) ON DELETE CASCADE
);

CREATE TABLE media_objects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid,
  object_key text NOT NULL UNIQUE,
  content_type text NOT NULL,
  byte_size bigint,
  purpose text NOT NULL CHECK (purpose IN ('profile_photo','entry_audio','entry_photo','biography_pdf','data_export','podcast','movie')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','ready','deleted')),
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (entry_id, user_id) REFERENCES entries (id, user_id) ON DELETE SET NULL (entry_id)
);

CREATE TABLE milestones (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid,
  title text NOT NULL,
  occurred_on date NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (entry_id, user_id) REFERENCES entries (id, user_id) ON DELETE SET NULL (entry_id)
);

CREATE TABLE biographies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  style text NOT NULL DEFAULT 'storytelling',
  language text NOT NULL DEFAULT 'en',
  completion_pct numeric(5,2) NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, user_id)
);

CREATE TABLE chapters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  biography_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title text NOT NULL,
  content text NOT NULL,
  sort_order integer NOT NULL,
  user_edited boolean NOT NULL DEFAULT false,
  source_memory_ids jsonb NOT NULL DEFAULT '[]',
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (biography_id, sort_order),
  FOREIGN KEY (biography_id, user_id) REFERENCES biographies (id, user_id) ON DELETE CASCADE
);

CREATE TABLE insights (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  period_start date NOT NULL,
  period_end date NOT NULL,
  insight_type text NOT NULL,
  content jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, period_start, period_end, insight_type)
);

CREATE TABLE gamification (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  streak integer NOT NULL DEFAULT 0,
  xp integer NOT NULL DEFAULT 0,
  level integer NOT NULL DEFAULT 1,
  last_entry_date date,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  description text NOT NULL,
  rule_type text NOT NULL,
  goal integer NOT NULL CHECK (goal > 0)
);

CREATE TABLE user_badges (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  badge_id uuid NOT NULL REFERENCES badges(id),
  unlocked_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, badge_id)
);

CREATE TABLE device_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  platform text NOT NULL CHECK (platform IN ('android','ios')),
  token text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, token)
);

CREATE TABLE reminders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  scheduled_for timestamptz NOT NULL,
  local_date date NOT NULL,
  channel text NOT NULL CHECK (channel IN ('push','email')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','sent','failed','skipped')),
  last_error text,
  sent_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, local_date, channel)
);

CREATE TABLE subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  store text NOT NULL CHECK (store IN ('google','apple')),
  product_id text NOT NULL,
  status text NOT NULL CHECK (status IN ('active','expired','revoked','pending')),
  expires_at timestamptz,
  original_transaction_id text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (store, original_transaction_id)
);

CREATE TABLE future_letters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  body text NOT NULL,
  deliver_on date,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE jobs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  job_type text NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'queued' CHECK (status IN ('queued','running','succeeded','failed')),
  attempts integer NOT NULL DEFAULT 0,
  idempotency_key text,
  run_after timestamptz NOT NULL DEFAULT now(),
  last_error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE biography_exports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  format text NOT NULL CHECK (format IN ('pdf')),
  status text NOT NULL DEFAULT 'queued',
  object_key text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE data_export_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'queued',
  object_key text,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- A deleted account's email can be registered again.
CREATE UNIQUE INDEX users_email_uidx ON users (email) WHERE status = 'active';
CREATE INDEX sessions_user_idx ON sessions (user_id);
CREATE INDEX preview_user_exp_idx ON preview_sessions (user_id, expires_at);
CREATE INDEX entries_user_date_idx ON entries (user_id, entry_date DESC, created_at DESC);
CREATE INDEX entries_user_bookmark_idx ON entries (user_id, is_bookmarked);
CREATE INDEX memories_user_idx ON memories (user_id);
CREATE INDEX embeddings_user_idx ON memory_embeddings (user_id);
CREATE INDEX jobs_status_run_idx ON jobs (status, run_after);
CREATE INDEX subscriptions_user_status_idx ON subscriptions (user_id, status);
CREATE INDEX reminders_due_idx ON reminders (status, scheduled_for);
CREATE UNIQUE INDEX jobs_idempotency_uidx ON jobs (idempotency_key) WHERE idempotency_key IS NOT NULL;

-- Used by owner-scoped lists and by account deletion.
CREATE INDEX identities_user_idx ON identities (user_id);
CREATE INDEX sessions_family_idx ON sessions (family_id);
CREATE INDEX media_user_idx ON media_objects (user_id);
CREATE INDEX media_entry_idx ON media_objects (entry_id);
CREATE INDEX milestones_user_date_idx ON milestones (user_id, occurred_on DESC);
CREATE INDEX milestones_entry_idx ON milestones (entry_id);
CREATE INDEX chapters_user_idx ON chapters (user_id);
CREATE INDEX future_letters_user_idx ON future_letters (user_id);
CREATE INDEX jobs_user_idx ON jobs (user_id);
CREATE INDEX biography_exports_user_idx ON biography_exports (user_id);
CREATE INDEX data_export_requests_user_idx ON data_export_requests (user_id);
