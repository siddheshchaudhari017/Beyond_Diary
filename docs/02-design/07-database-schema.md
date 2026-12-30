# Document 07 — Consolidated Database Schema

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Engine | PostgreSQL + pgvector |
| Depends on | SRS, HLD, workflows |
| Status | Implementation schema |

Conventions:

- Primary keys are UUID `gen_random_uuid()`
- Timestamps are `timestamptz` UTC
- Private tables include `user_id`
- Soft-deleted users have `deleted_at` set and `status = 'deleted'`
- `raw_text` is immutable after insert

---

## 1. ER diagram

```mermaid
erDiagram
  users ||--|| preferences : has
  users ||--o{ identities : has
  users ||--o{ sessions : has
  users ||--o{ preview_sessions : has
  users ||--o{ entries : writes
  entries ||--|| memories : becomes
  memories ||--|| memory_embeddings : indexed_as
  entries ||--o{ media_objects : attaches
  users ||--o{ milestones : has
  users ||--|| biographies : owns
  biographies ||--o{ chapters : contains
  users ||--o{ insights : has
  users ||--|| gamification : has
  users ||--o{ user_badges : earns
  badges ||--o{ user_badges : awarded
  users ||--o{ reminders : has
  users ||--o{ device_tokens : has
  users ||--o{ subscriptions : has
  users ||--o{ future_letters : writes
  users ||--o{ jobs : owns
```

---

## 2. Table specifications

### users
Account root. `email` unique. `password_hash` null for social-only accounts.

### identities
Links a user to password, Google, or Apple subject. Unique `(provider, provider_subject)`.

### sessions
Stores hashed refresh tokens. Access tokens are JWTs and are not stored.

### preferences
One row per user: language, biography style, theme, reminder time/sound, channel flags, backup flag.

### preview_sessions
Temporary AI output. Not visible in journal. Consumed on save. Expired rows are deleted by a sweeper.

### entries
Saved diary records. Holds immutable `raw_text` and editable `refined_text`.

### memories
Structured extraction for one entry. JSON arrays for events, people, emotions, learnings, challenges.

### memory_embeddings
`vector(1536)` plus model metadata. `user_id` duplicated for safe search filters.

### media_objects
R2 object metadata. `status` is `pending` until upload confirm.

### milestones
Important events linked optionally to an entry.

### biographies / chapters
One biography per user. Chapters ordered by `sort_order`. `user_edited` protects manual changes.

### insights
Period summaries as JSON.

### gamification / badges / user_badges
Streak, XP, level. Badge catalogue plus unlocks. XP thresholds live in config, values TBD.

### reminders / device_tokens
Delivery records and push tokens.

### subscriptions
Store entitlement. Premium if `status = 'active'` and `expires_at > now()`.

### future_letters
User-authored letters.

### jobs
Application job audit. pg-boss may own runtime queue tables separately.

### data_export_requests / biography_exports
Track privacy export and Premium PDF export.

---

## 3. Integrity rules

1. Save consumes exactly one preview belonging to the same user.
2. One memory per entry.
3. Embedding row belongs to the same user as the memory.
4. Chapter `user_id` matches biography owner.
5. Media object key is unique and owner-bound.
6. Search SQL always includes `memory_embeddings.user_id = $1`.
7. Deleting a user revokes sessions immediately.

Recommended FK behaviour: `ON DELETE CASCADE` from users to owned rows after access revocation, executed by the deletion job.

---

## 4. Indexing

| Index | Definition | Use |
|---|---|---|
| users_email_uidx | unique email | Login |
| identities_provider_uidx | unique provider subject | Social login |
| sessions_user_idx | `(user_id)` | Logout all |
| preview_user_exp_idx | `(user_id, expires_at)` | Preview lookup / sweep |
| entries_user_date_idx | `(user_id, entry_date DESC, created_at DESC)` | Journal |
| entries_user_bookmark_idx | `(user_id, is_bookmarked)` | Bookmarks |
| memories_user_idx | `(user_id)` | Owner listing |
| embeddings_user_idx | `(user_id)` | Scoped search |
| embeddings_hnsw_idx | HNSW cosine | Semantic ranking |
| chapters_bio_order_idx | `(biography_id, sort_order)` | Book |
| jobs_status_run_idx | `(status, run_after)` | Worker |
| subscriptions_user_status_idx | `(user_id, status)` | Premium |
| reminders_due_idx | `(status, scheduled_for)` | Scheduler |

HNSW is created after the extension exists. Search queries should filter by `user_id` and then order by distance. If the planner cannot combine them well at scale, a later optimisation may use partitioned or iterative filtered search; the correctness rule remains owner scoping.

---

## 5. Full initial migration

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email citext NOT NULL UNIQUE,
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
  refresh_token_hash text NOT NULL,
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
  audio_object_key text,
  consumed_at timestamptz,
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  preview_id uuid,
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
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE memories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid NOT NULL UNIQUE REFERENCES entries(id) ON DELETE CASCADE,
  summary text NOT NULL,
  events jsonb NOT NULL DEFAULT '[]',
  people jsonb NOT NULL DEFAULT '[]',
  emotions jsonb NOT NULL DEFAULT '[]',
  learnings jsonb NOT NULL DEFAULT '[]',
  challenges jsonb NOT NULL DEFAULT '[]',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE memory_embeddings (
  memory_id uuid PRIMARY KEY REFERENCES memories(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  embedding vector(1536) NOT NULL,
  embedding_model text NOT NULL,
  embedding_dimensions integer NOT NULL DEFAULT 1536,
  source_text_hash text NOT NULL,
  embedded_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE media_objects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid REFERENCES entries(id) ON DELETE SET NULL,
  object_key text NOT NULL UNIQUE,
  content_type text NOT NULL,
  byte_size bigint,
  purpose text NOT NULL CHECK (purpose IN ('profile_photo','entry_audio','entry_photo','biography_pdf','data_export','podcast','movie')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','ready','deleted')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE milestones (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  entry_id uuid REFERENCES entries(id) ON DELETE SET NULL,
  title text NOT NULL,
  occurred_on date NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE biographies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  style text NOT NULL DEFAULT 'storytelling',
  language text NOT NULL DEFAULT 'en',
  completion_pct numeric(5,2) NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE chapters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  biography_id uuid NOT NULL REFERENCES biographies(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title text NOT NULL,
  content text NOT NULL,
  sort_order integer NOT NULL,
  user_edited boolean NOT NULL DEFAULT false,
  source_memory_ids jsonb NOT NULL DEFAULT '[]',
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (biography_id, sort_order)
);

CREATE TABLE insights (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  period_start date NOT NULL,
  period_end date NOT NULL,
  insight_type text NOT NULL,
  content jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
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
  description text NOT NULL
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
  channel text NOT NULL CHECK (channel IN ('push','email')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','sent','failed','skipped')),
  last_error text,
  sent_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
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

CREATE INDEX sessions_user_idx ON sessions (user_id);
CREATE INDEX preview_user_exp_idx ON preview_sessions (user_id, expires_at);
CREATE INDEX entries_user_date_idx ON entries (user_id, entry_date DESC, created_at DESC);
CREATE INDEX memories_user_idx ON memories (user_id);
CREATE INDEX embeddings_user_idx ON memory_embeddings (user_id);
CREATE INDEX embeddings_hnsw_idx ON memory_embeddings USING hnsw (embedding vector_cosine_ops);
CREATE INDEX chapters_bio_order_idx ON chapters (biography_id, sort_order);
CREATE INDEX jobs_status_run_idx ON jobs (status, run_after);
CREATE INDEX subscriptions_user_status_idx ON subscriptions (user_id, status);
CREATE INDEX reminders_due_idx ON reminders (status, scheduled_for);
CREATE UNIQUE INDEX jobs_idempotency_uidx ON jobs (idempotency_key) WHERE idempotency_key IS NOT NULL;
```

---

## 6. Representative queries

Journal:

```sql
SELECT id, entry_date, refined_text, mood, category, is_bookmarked
FROM entries
WHERE user_id = $1
ORDER BY entry_date DESC, created_at DESC
LIMIT $2;
```

Semantic search:

```sql
SELECT m.id, e.id AS entry_id, e.refined_text,
       (me.embedding <=> $2) AS distance
FROM memory_embeddings me
JOIN memories m ON m.id = me.memory_id
JOIN entries e ON e.id = m.entry_id
WHERE me.user_id = $1
ORDER BY me.embedding <=> $2
LIMIT $3;
```

Premium check:

```sql
SELECT 1
FROM subscriptions
WHERE user_id = $1
  AND status = 'active'
  AND expires_at > now()
LIMIT 1;
```

---

## 7. Migration rules

1. Every change is a numbered migration.
2. Do not change `vector(1536)` without a re-embed plan.
3. Do not drop `raw_text`.
4. Backfill jobs are required when adding embeddings to existing memories.
5. Seed `badges` in a data migration; do not hard-code unlock logic only in the client.

Next: **Document 08 — API Documentation**.
