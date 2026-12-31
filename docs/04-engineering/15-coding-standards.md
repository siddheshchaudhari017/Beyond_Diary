# Document 15 — Coding Standards and Best Practices

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened implementation standard |

---

## 1. Naming

| Item | Rule | Example |
|---|---|---|
| Dart file | snake_case | `preview_screen.dart` |
| Dart type | PascalCase | `PreviewController` |
| TS file | kebab-case | `entries.service.ts` |
| Nest class | PascalCase | `EntriesService` |
| DB table/column | snake_case | `preview_sessions`, `raw_text` |
| API path | `/v1/...` kebab where needed | `/v1/entries/preview` |
| JSON field | camelCase | `refinedText` |
| Env var | UPPER_SNAKE | `COHERE_API_KEY` |
| Job type | snake_case | `embed_memory` |
| Prompt version | snake + version | `extract_v1` |
| Error code | UPPER_SNAKE | `PREMIUM_REQUIRED` |

Stage-I field name `experienced` is invalid. Use `entry_id` / `entryId`.

---

## 2. Layering

### Flutter

- Widgets do not call HTTP directly.
- Controllers call repositories.
- Repositories call the API client.
- Platform services wrap mic, notifications, billing, share, files, secure storage.
- Token refresh is centralised in the API client interceptor.

### NestJS

- Controllers validate and delegate.
- Controllers do not contain SQL or provider SDK calls.
- Services own use cases and transactions.
- Repositories own SQL and always take `userId` for private data.
- Adapters own provider-specific code only.

---

## 3. API and data rules

1. Use DTOs with validation.
2. Return the standard error object from Document 08.
3. Take `userId` from the access token. Never trust a client-supplied user id.
4. Owner mismatch returns `NOT_FOUND`, not `FORBIDDEN` with existence leaks.
5. Never update `raw_text` after insert.
6. Ignore client `rawText` on save and edit.
7. `POST /v1/entries/preview` must not insert `entries`.
8. Parameterised SQL only.
9. Cursor pagination for journal lists.
10. Persist timestamps in UTC. Interpret streak day in `users.timezone`.

---

## 4. Transactions and async

Save transaction includes preview consume, entry, memory, optional milestone, gamification, and preview `consumed_at`.

Jobs are added inside the same transaction as the change that needs them (D-36), so neither exists without the other. A sweeper still re-enqueues missing jobs for saved memories without embeddings.

Do not block save on biography generation, insights narrative, or PDF rendering.

Provider errors become `AI_UNAVAILABLE` or a documented fallback. Do not return a fake successful preview that invents content.

---

## 5. Flutter behaviour rules

- Keep a local draft until save 201.
- On 401, attempt one refresh; if refresh fails, clear secure storage and route to login.
- Never persist tokens in plain shared preferences.
- Show loading, empty, error, and content states.
- Biography may show updating after save.
- Free users can read the book. Local PDF save and print require server-confirmed Premium.
- Do not write a biography file locally for a Free user.
- Permission denial must leave the rest of the app usable where the story requires it.

---

## 6. Security coding

- Hash refresh tokens at rest.
- Rotate refresh tokens on use; reuse of a revoked token revokes the session family.
- Compare secrets in constant time where applicable.
- Signed URLs only after authz.
- Private R2 bucket; no public permanent media URLs.
- Redact logs: no passwords, tokens, raw/refined diary text, audio, receipts, or signed URLs.
- Premium checks on the server at export time.
- Jobs re-check that the user is still active before writing.

Hash passwords with Argon2id (D-14a). Token TTLs TBD.

---

## 7. AI coding

- Delimit user content.
- Validate JSON schemas.
- Run faithfulness heuristics before treating extraction as success.
- Store prompt versions.
- Use `search_document` for memories and `search_query` for queries.
- Do not mix embedding models in one index.
- Do not send secrets or other users' memories to a model.

---

## 8. Errors and user messaging

User-facing errors say what failed and whether retry is possible. Internal provider stack traces stay in server logs.

| Situation | Code |
|---|---|
| Bad input | `VALIDATION_ERROR` |
| Missing/expired token | `UNAUTHENTICATED` |
| Not owner / missing | `NOT_FOUND` |
| Duplicate email or consumed preview | `CONFLICT` |
| Unpaid export/print | `PREMIUM_REQUIRED` |
| Provider failure after retries | `AI_UNAVAILABLE` |
| Rate limit | `RATE_LIMITED` |

---

## 9. Tests

- New domain rule: unit test
- New endpoint: API test for authn and owner authz
- Bug fix: regression test
- Search and entry reads: isolation test with two users
- Assistants and developers must not mark tests passed unless they were run

---

## 10. Documentation

If an API field, table, job, or prompt contract changes, update Documents 06, 07, 08, and the affected AI/security/test docs in the same change set.

---

## 11. Review blockers

A change is not mergeable if it:

- Saves without preview
- Searches or lists without `user_id`
- Exports or prints a biography without a server entitlement check
- Puts AI, R2, or JWT secrets in Flutter
- Logs diary text or tokens
- Commits secrets
- Invents TBD values
- Adds LifeStory branding or prototype demo tools
- Silently overwrites `user_edited` chapters
- Edits an already-applied migration

---

## 12. Formatting

Use the project's formatter and linter once the skeleton exists (`dart format`, analyzer, ESLint/Prettier or Nest defaults). Do not bikeshed style over the hard rules above.

Next: **Document 16 — Environment Configuration**.
