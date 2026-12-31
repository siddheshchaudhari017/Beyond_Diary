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
Account root, with an optional `tagline` of up to 80 characters. `email` unique among active users. `password_hash` null for social-only accounts.

### identities
Links a user to password, Google, or Apple subject. Unique `(provider, provider_subject)`.

### sessions
Stores hashed refresh tokens. Access tokens are JWTs and are not stored.

### email_codes
The current code for each user and purpose (`verify_email`, `reset_password`): keyed hash, expiry, tries and request limits. The code itself is never stored.

### preferences
One row per user: language, biography style, theme, reminder time/sound, channel flags, backup flag. The backup flag is not used by the API or the app (D-44).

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
| users_email_uidx | unique email of active users | Login |
| identities_provider_uidx | unique provider subject | Social login |
| sessions_user_idx | `(user_id)` | Logout all |
| preview_user_exp_idx | `(user_id, expires_at)` | Preview lookup / sweep |
| entries_user_date_idx | `(user_id, entry_date DESC, created_at DESC)` | Journal |
| entries_user_bookmark_idx | `(user_id, is_bookmarked)` | Bookmarks |
| memories_user_idx | `(user_id)` | Owner listing |
| embeddings_user_idx | `(user_id)` | Scoped search |
| chapters unique key | `(biography_id, sort_order)` | Book |
| jobs_status_run_idx | `(status, run_after)` | Worker |
| subscriptions_user_status_idx | `(user_id, status)` | Premium |
| reminders_due_idx | `(status, scheduled_for)` | Scheduler |

Search is exact over the user's own rows. HNSW is added only if measurements show it is needed. Search queries should filter by `user_id` and then order by distance. If the planner cannot combine them well at scale, a later optimisation may use partitioned or iterative filtered search; the correctness rule remains owner scoping.

---

## 5. Migrations

The SQL is in `apps/api/migrations/` and is the source of truth. This section used to hold a copy; it was removed so the two cannot disagree.

| File | Content |
|---|---|
| `0001_initial_schema.sql` | All tables and indexes, with corrections DB-01 to DB-10 |
| `0002_protect_raw_text.sql` | Refuses any change to `raw_text` in `entries` and `preview_sessions` |
| `0003_email_codes.sql` | `users.email_verified_at` and the `email_codes` table |
| `0004_profile_and_preferences.sql` | `users.tagline`; the default theme becomes `light` |

Two rules go beyond the original design:

- Links between private tables use the ID together with `user_id`. The database itself refuses a memory, embedding, milestone, media file or chapter that points at another user's data.
- There is no HNSW index yet (D-37).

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
