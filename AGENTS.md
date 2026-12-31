# AGENTS.md — Beyond Diary

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |

You are implementing **Beyond Diary**, a production personal biography system for Android and iOS.

Quality bar: production, not localhost. Mobile first. React web is future scope.

## Read before coding

1. `docs/00-inception/03-open-decisions.md`
2. `docs/01-requirements/01-prd.md`
3. `docs/01-requirements/02-srs.md`
4. `docs/01-requirements/03-user-stories-and-acceptance-criteria.md`
5. `docs/02-design/`
6. `docs/03-ai/`
7. `docs/05-security/`
8. `docs/04-engineering/15-coding-standards.md`

If Stage-I materials conflict with these docs, the docs win. MVP follows the screen boards, not the LifeStory prototype.

## Stack

- Flutter Android + iOS
- NestJS API + worker
- PostgreSQL + pgvector
- Durable DB-backed jobs
- Cloudflare R2 private buckets and signed URLs
- Whisper `whisper-large-v3` and `openai/gpt-oss-120b`, both on Groq (D-29, D-30); Cohere `embed-v4.0` at 1536 dimensions
- JWT access + refresh in Flutter secure storage
- Auth: email/password, Google, Apple
- Google Play and Apple billing for Premium local biography export/print

## Hard rules

1. No AI, R2, or JWT secrets in Flutter.
2. Preview is mandatory. `POST /v1/entries/preview` must not insert `entries` or `memories`.
3. `raw_text` is immutable and is never taken from the save or edit client as authority.
4. Every private query filters by authenticated `user_id`. Owner mismatch returns not found.
5. Premium export/print is verified on the server. Reading the book is free. Settings data export is free.
6. Do not invent TBD values: languages, TTLs, media limits, XP, SLOs, push provider, cloud host, completion formula.
7. No LifeStory branding or prototype demo tools.
8. Schema changes use numbered migrations. Do not edit applied migrations. Do not mix embedding models in one index.
9. Do not log tokens, passwords, raw or refined diary text, audio, receipts, or signed URLs.
10. User-edited chapters are not silently overwritten.
11. Jobs re-check that the user is still active before writing.
12. Save must not wait on embedding, biography generation, or PDF rendering.
13. Search SQL always includes the owner filter. Keyword fallback stays owner-scoped.
14. Controllers do not call providers. Services use adapters.
15. Do not mark tests passed unless they were run.

## Build order

Platform -> auth -> settings -> media -> capture/preview -> save/memories -> gamification -> search -> biography -> reminders -> insights -> premium/export -> magical features.

## Done means

Acceptance criteria pass, owner scoping is tested, contracts and docs match, and TBD values remain configurable rather than guessed.
