# Database Design

Updated: 1 January 2027. Migrations 0001 to 0007 are implemented.

The full schema, SQL and indexes are in [07-database-schema.md](../02-design/07-database-schema.md). The SQL is in `apps/api/migrations/`. This file maps features to tables and records the corrections.

## 1. Feature to table map

| Feature | Tables |
|---|---|
| Sign-up, login, tokens | `users`, `identities`, `sessions` |
| Settings | `preferences` |
| Preview before save | `preview_sessions` |
| Journal, calendar | `entries` |
| Structured memory | `memories` |
| Semantic search | `memory_embeddings` (`vector(1536)`) |
| Audio, photos, files | `media_objects`; their contents in `stored_files` when there is no R2 |
| Milestones | `milestones` |
| Biography | `biographies`, `chapters` |
| Insights | `insights`; counts come from `entries` |
| Streak, XP, badges | `gamification`, `badges`, `user_badges` |
| Reminders | `reminders`, `device_tokens` |
| Premium | `subscriptions`, `biography_exports` |
| Privacy export | `data_export_requests` |
| Future Letter | `future_letters` |
| Background work | `jobs`, plus pg-boss's own tables |

## 2. Rules

- Every private table has `user_id`, and every private query filters by it.
- `raw_text` never changes after insert. A database trigger will enforce this as well as the code.
- Schema changes are numbered SQL migrations. Applied migrations are never edited.
- One embedding model per index.

## 3. Corrections

DB-01 to DB-07, DB-09 and DB-10 are in migration 0001. DB-08 came with sign-up in Sprint 4. DB-11 is not needed (D-51).

| ID | Gap | Correction |
|---|---|---|
| DB-01 | Reused refresh tokens must revoke the "session family", but `sessions` cannot identify a family | Add `family_id` and an index on `refresh_token_hash` |
| DB-02 | FR-AI-02 requires achievements to be extracted, but `memories` and `extract_v1` have no such field | Add `achievements jsonb`, and the matching prompt field |
| DB-03 | Documents say the prompt version is stored on the preview; there is no column | Add `prompt_version` to `preview_sessions` and `memories` |
| DB-04 | Two scheduler runs could send the same reminder twice | Add `local_date` and a unique key on user, date and channel |
| DB-05 | `entries_user_bookmark_idx` is listed but missing from the SQL | Add it |
| DB-06 | Nothing in the database prevents two entries from one preview | Make `entries.preview_id` unique |
| DB-07 | A deleted user's email stays unique, so that person cannot register again until physical deletion | Unique email for active users only |
| DB-08 | `users.timezone` defaults to UTC and sign-up does not send one, so streak days would be wrong in India | Accept a timezone at sign-up |
| DB-09 | `badges` has no goal or rule, but the screens show "12 / 30" | Add rule type and goal; values wait for D-19 |
| DB-10 | A repeated insight refresh would create duplicates | Unique key on user, period and type |
| DB-11 | Movie and podcast results have nowhere to be stored | Not needed: both play on the device (D-51) |

Mood and category lists are in `apps/api/src/common/diary-options.ts` (D-46).

## 4. Search index warning

With an HNSW index, PostgreSQL can find the nearest vectors across all users first and then remove other users' rows. That never leaks data, but a user could get few or no results. One person's diary is small, so the plan is:

1. Start with an exact search over the user's own rows, using the `user_id` index.
2. Add HNSW with pgvector's iterative scan only if measurements show it is needed.
3. Test with one small diary beside a much larger one.

Accepted as D-37.

## 5. Migration plan

| Migration | Sprint | Content |
|---|---|---|
| 0001 | 3 | Extensions and the doc 07 schema with the approved corrections |
| 0002 | 3 | `raw_text` protection trigger |
| 0003 | 4 | Email codes |
| 0004 | 5 | `users.tagline`; default theme `light` |
| 0005 | 7 | Badges, best streak, early entries; default theme `cartoon` (D-46, D-47) |
| 0006 | After 16 | `users.avatar`, `users.setup_completed_at` (existing users count as done), reminder default 20:30 (D-56) |
| 0007 | After 16 | `stored_files`: file contents, found by object key (D-58) |
| Later | As needed | One migration per change |
