# Document 05 — High-Level Design (HLD)

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Document status | Deepened for implementation |
| Date | 30 December 2026 |
| Depends on | SRS, FBS, decision log |

---

## 1. Purpose and quality goals

This HLD is the system architecture contract for Beyond Diary. Implementation, API design, schema, and operations must stay consistent with it.

| Quality | Architectural response |
|---|---|
| Privacy | Owner-scoped data, private object storage, secrets only on the server |
| Faithfulness | Raw text retained; preview before save; generation from stored memories |
| Reliability | Durable save before side effects; retryable jobs; no in-memory session affinity |
| Scalability | Stateless API, separate workers, pgvector indexes, direct-to-R2 media transfer |
| Operability | Health checks, structured redacted logs, cloud-portable deployment |
| Evolvability | Provider adapters; versioned prompts; embedding model stored per row |

Numeric SLOs, cloud vendor, push provider, and token lifetimes remain TBD and are not invented here.

---

## 2. System context

```text
                 +------------------+
                 | Identity: Google |
                 | Identity: Apple  |
                 +---------+--------+
                           |
+-------------+    HTTPS   |    +-------------------+
| Flutter     | <--------->+--->| NestJS API        |
| Android/iOS |            |    +--+-----+-----+----+
+------+------+            |       |     |     |
       | signed URLs       |       |     |     +--> Play / App Store billing
       v                   |       |     +-------> Email + Push (TBD)
+-------------+            |       +-------------> Whisper / Groq / Cohere
| Cloudflare  | <----------+
| R2 private  |
+-------------+
                           |
                    PostgreSQL + pgvector
```

Actors:

- Guest: onboarding and authentication only
- Authenticated user: full diary, search, biography, settings, magical features
- Premium user: authenticated user with active store entitlement for local biography export/print
- Worker: internal actor for jobs
- External providers: AI, storage, email, push, stores

---

## 3. Architectural style

Beyond Diary uses:

1. **Mobile client-server**: Flutter apps talk only to the NestJS API, except for signed R2 uploads/downloads and store/identity SDKs.
2. **Modular monolith backend**: one NestJS codebase, two process types — API and worker.
3. **Shared relational store**: transactional records and vectors live in PostgreSQL.
4. **Asynchronous side effects**: embedding, biography, insights refresh, reminders, export rendering, magical generation.

This is preferred over microservices for the current team size. Module boundaries still allow later extraction.

---

## 4. Runtime components

| Component | Process | Responsibility |
|---|---|---|
| Flutter app | Device | UI, permissions, secure tokens, local drafts, Premium file save |
| API | NestJS `main` | Authn/authz, validation, synchronous use cases, signed URLs |
| Worker | NestJS `worker` | Queue consumption, retries, scheduled reminders |
| PostgreSQL | Managed DB | Source of truth for accounts, memories, chapters, entitlements |
| pgvector | DB extension | Owner-scoped semantic retrieval |
| Job queue | PostgreSQL-backed, pg-boss default | Durable jobs |
| Preview store | PostgreSQL table `preview_sessions` | Temporary reviewed-before-save payloads |
| R2 | Object storage | Audio, photos, PDFs, generated media |
| Adapters | API/worker libraries | Whisper, Groq, Cohere, mail, push, billing |

Preview sessions are server-side so a second device cannot save another user's preview and so save can reuse the original `raw_text`.

---

## 5. Trust boundaries

| Boundary | Rule |
|---|---|
| Device ↔ API | TLS; bearer access token on private routes |
| Device ↔ R2 | Only short-lived signed URLs issued after authz |
| API ↔ AI providers | Server-side keys; minimum necessary payload |
| API ↔ stores | Receipt verification on server |
| Worker ↔ DB | Same owner identifiers as API; jobs carry `user_id` |
| Logs | No tokens, passwords, raw diary text, or audio |

The Flutter binary is untrusted. Premium, ownership, and AI keys are never enforced only in the UI.

---

## 6. Backend module design

| Module | Sync responsibilities | Async responsibilities |
|---|---|---|
| Auth | Register, login, social verify, refresh, logout | Session cleanup |
| Users | Profile, preferences, deletion request | Deletion execution |
| Media | Sign upload/download, confirm object | Orphan cleanup |
| Entries | Preview, save, edit, journal, calendar | None for save itself |
| AI | Adapter calls used by preview and jobs | Retries inside jobs |
| Memories | Detail, milestones, bookmarks | Re-embed after edit |
| Search | Keyword + semantic query | Embedding writes |
| Insights | Read insights/mood/mentor | Insight refresh |
| Biography | Read/edit book | Chapter update |
| Gamification | Read streak/XP/badges | Updated in save transaction |
| Reminders | Preference-driven schedule | Push + email delivery |
| Billing | Verify receipts, entitlement | Subscription refresh |
| Export | Entitlement check, start export | PDF render, data export |
| Magical | Start jobs, letters, time machine, share payload | Movie/podcast generation |
| Jobs | Status read | Queue, retry, idempotency |

Controllers never call providers directly. Services call adapters.

---

## 7. Canonical data flows

### 7.1 Text preview and save

```text
App POST /v1/entries/preview {text}
API validates, calls Groq, validates JSON, stores preview_sessions
App shows preview
User edits and POST /v1/entries {previewId, edits}
API transaction: entries + memories + milestones? + gamification
API enqueues embed_memory, update_biography, refresh_insights
API returns saved entry
```

### 7.2 Voice preview and save

```text
App POST /v1/media/sign-upload {purpose: entry_audio}
App PUT audio to R2
App POST /v1/media/confirm
App POST /v1/entries/preview {audioObjectKey}
API verifies object owner, Whisper, Groq, preview_sessions
Save path identical to text
```

### 7.3 Search

```text
If embedding pending: keyword fallback on owner entries
Else: Cohere search_query -> pgvector WHERE user_id = owner
```

### 7.4 Biography

```text
Save returns immediately
Worker loads owner memories, retrieves context, generates chapters
User-edited chapters are not silently overwritten
```

### 7.5 Premium export

```text
POST /v1/biography/export
API checks subscriptions
If inactive: PREMIUM_REQUIRED
If active: enqueue or render PDF to R2, return signed download
App saves locally
```

---

## 8. Consistency model

| Action | Consistency |
|---|---|
| Save entry | Strong: journal can read it immediately after 201 |
| Streak/XP | Strong: updated in the save transaction |
| Embedding | Eventual |
| Biography chapters | Eventual |
| Insights | Eventual |
| Entitlement | Strong at export time after verification |
| Account deletion | Access revoked immediately; physical deletion may be asynchronous |

The app must tolerate "Biography updating" after save.

---

## 9. Job catalogue

| Job type | Trigger | Idempotency key | Failure effect |
|---|---|---|---|
| `embed_memory` | Save or text edit | `memory_id + text_hash` | Search uses keyword fallback |
| `update_biography` | Save or regenerate | `user_id + trigger_id` | Previous chapters remain |
| `refresh_insights` | Save | `user_id + period` | Previous insights remain |
| `send_reminder` | Schedule | `user_id + date + channel` | Retry; other channel still attempted |
| `render_biography_pdf` | Premium export | `user_id + export_id` | User can retry export |
| `export_user_data` | Settings | `user_id + request_id` | User can retry |
| `generate_movie` / `generate_podcast` | User request | `job_id` | Feature shows failure |
| `delete_account` | User request | `user_id` | Access already revoked |

Jobs store `user_id` and must re-check that the user is still active before writing.

---

## 10. Integration design

| Integration | Pattern | Timeout/retry | Fallback |
|---|---|---|---|
| Whisper | Sync during preview | TBD / retry then fail | Manual text preview |
| Groq | Sync preview; async generation | TBD / retry | Manual preview or keep old chapters |
| Cohere | Sync search; async embed | TBD / retry job | Keyword search |
| R2 | Signed URL | Client retry | Do not confirm media |
| Google/Apple | Verify ID token | Fail closed | Reject login |
| Stores | Verify receipt | Fail closed | Remain Free |
| Email | Async | Retry | Log redacted failure |
| Push | Async | Retry | Email reminder still sent |

Fail closed means deny the privileged action. AI preview may fail open to a manual path because the user can still record.

---

## 11. Flutter architecture at HLD level

```text
UI screens
  -> feature controllers
    -> repositories
      -> API client + token refresh
      -> platform services: mic, notifications, billing, share, files
```

Rules:

- Access token refresh is centralised.
- Local drafts survive preview failure.
- No provider SDKs for Whisper/Groq/Cohere/R2 secrets.
- Navigation matches Home, Journal, Add, Book, Profile.

State-management library remains TBD. Layering is mandatory.

---

## 12. Deployment view

Vendor TBD. Required production topology:

```text
Stores -> Flutter apps -> HTTPS -> API replicas
                              -> Worker replicas
                              -> PostgreSQL primary (+ backups)
                              -> R2
```

Constraints:

- API and worker scale independently
- No sticky sessions
- Migrations run before new API version receives traffic
- Secrets injected at runtime
- Separate development, staging, production configs

---

## 13. Cross-cutting mechanisms

| Concern | Mechanism |
|---|---|
| Request identity | Access JWT |
| Authorization | Owner predicates in repositories |
| Validation | Request DTOs + AI schema validation |
| Idempotency | Save uses previewId once; jobs use idempotency keys |
| Pagination | Cursor pagination for journal |
| Time | Persist UTC; interpret streak day in user timezone |
| Observability | Request ID, user ID, route, latency, redacted errors |
| Config | Environment variables listed in Document 16 |

---

## 14. Key design decisions

| Decision | Choice | Rationale |
|---|---|---|
| Client | Flutter Android + iOS | Approved |
| Backend | NestJS modular monolith | Production structure on Node.js |
| Vectors | pgvector in PostgreSQL | Transactional consistency with memories |
| Embeddings | Cohere embed-v4.0 / 1536 | Multilingual accuracy |
| Files | Private R2 + signed URLs | Simple and safe |
| Preview | Server-side session | Protect raw text and prevent unsaved persistence |
| Jobs | Durable DB queue | Retries and multi-instance workers |
| Premium | Server entitlement | Prevent local-export bypass |

---

## 15. Open architecture items

- Cloud vendor and region
- Push provider
- Job library confirmation if not pg-boss
- Numeric SLOs
- Preview TTL
- Signed URL TTL

Next: **Document 09 — Workflows and Interactions**.
