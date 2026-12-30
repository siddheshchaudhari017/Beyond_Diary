# Document 09 — System Workflow and Interaction Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Depends on | HLD, SRS |
| Status | Canonical workflows for implementation |

These flows replace conflicting Stage-I diagrams. If a Stage-I activity diagram saves immediately after AI analysis, that diagram is obsolete.

---

## 1. Application start

```mermaid
flowchart TD
  A[Launch] --> B{Secure tokens present?}
  B -- No --> C{First install?}
  C -- Yes --> D[Onboarding]
  C -- No --> E[Login]
  D --> E
  B -- Yes --> F{Access token valid?}
  F -- Yes --> G[Home]
  F -- No --> H[Refresh token]
  H -- Success --> G
  H -- Failure --> E
```

---

## 2. Canonical recording workflow

```mermaid
flowchart TD
  A[Add entry] --> B{Voice or text?}
  B -- Voice --> C[Request mic permission]
  C --> D[Record and show timer]
  D --> E[Sign and upload audio]
  E --> F[Confirm media]
  F --> G[Preview request]
  B -- Text --> G
  G --> H{AI success?}
  H -- No --> I[Retry or manual preview]
  H -- Yes --> J[Preview screen]
  I --> J
  J --> K{User action}
  K -- Edit --> J
  K -- Discard --> L[No memory created]
  K -- Save --> M[Persist entry + memory]
  M --> N[Update streak]
  M --> O[Enqueue embed / biography / insights]
  N --> P[Journal / Home]
```

Invariants:

- Preview is not a journal row.
- Save is the first durable memory write.
- `raw_text` is copied from the preview session, not from the client.

---

## 3. Level 0 and Level 1 DFD

### Level 0

```text
User -> Beyond Diary: credentials, voice/text, edits, queries, export requests
Beyond Diary -> User: preview, timeline, search hits, chapters, insights, files
Beyond Diary <-> AI: audio/text in, transcript/JSON/vectors out
Beyond Diary <-> R2: signed object transfer
Beyond Diary <-> Stores: receipts and entitlement
Beyond Diary <-> Email/Push: reminders
```

### Level 1

| ID | Process | Inputs | Outputs | Stores |
|---|---|---|---|---|
| P1 | Authenticate | Credentials / ID tokens | Tokens | users, identities, sessions |
| P2 | Capture media | Audio/photo | Object key | media_objects, R2 |
| P3 | Build preview | Text or audio key | previewId + fields | preview_sessions, AI |
| P4 | Save memory | previewId + edits | entry | entries, memories, gamification |
| P5 | Index/search | Saved memory / query | vectors / hits | memory_embeddings |
| P6 | Generate | Memories | chapters, insights, mentor | biographies, chapters, insights |
| P7 | Engage | Preferences, clock | reminders, badges | reminders, user_badges |
| P8 | Export/bill | Receipt / export request | entitlement / file | subscriptions, R2 |

---

## 4. Use-case catalogue

| Use case | Actor | Preconditions | Success postcondition |
|---|---|---|---|
| Register | Guest | Valid unique email | Account + session |
| Login | Guest | Valid identity | Session |
| Record and preview | User | Signed in | Preview exists, no journal row |
| Save memory | User | Valid preview | Entry visible, jobs queued |
| Search | User | Signed in | Owner-only hits |
| Read biography | User | Signed in | Chapters visible without Premium |
| Export locally | Premium user | Active entitlement | File on device |
| Delete account | User | Confirmed | Access revoked |

`<<include>>` relationships:

- Record voice includes upload, transcribe, extract
- Save includes gamification update and job enqueue
- Local export includes entitlement check

---

## 5. Sequence: registration

```mermaid
sequenceDiagram
  actor User
  participant App as Flutter
  participant API as NestJS
  participant DB as PostgreSQL

  User->>App: Submit name, email, password
  App->>API: POST /v1/auth/register
  API->>DB: Check email
  alt Email exists
    API-->>App: CONFLICT
  else New user
    API->>DB: Insert user, identity, preferences, gamification, biography
    API->>DB: Insert hashed refresh session
    API-->>App: Tokens + user
    App->>App: Store tokens securely
  end
```

Social login is the same after provider token verification. If the provider subject is new, create the user; if it exists, issue a session.

---

## 6. Sequence: voice save

```mermaid
sequenceDiagram
  actor User
  participant App as Flutter
  participant API as NestJS
  participant R2 as R2
  participant W as Whisper
  participant G as Groq
  participant DB as PostgreSQL

  User->>App: Record
  App->>API: sign-upload
  API-->>App: objectKey + uploadUrl
  App->>R2: PUT audio
  App->>API: confirm media
  App->>API: preview voice
  API->>DB: Verify media owner
  API->>W: Transcribe
  API->>G: Extract JSON
  API->>DB: Insert preview_sessions
  API-->>App: Preview
  User->>App: Save
  App->>API: POST /entries
  API->>DB: Consume preview, insert entry/memory, update streak
  API->>DB: Enqueue jobs
  API-->>App: 201 entry
```

---

## 7. Sequence: search with embedding fallback

```mermaid
sequenceDiagram
  actor User
  participant App as Flutter
  participant API as NestJS
  participant C as Cohere
  participant DB as PostgreSQL

  User->>App: Query
  App->>API: POST /v1/search
  API->>DB: Count owner embeddings
  alt Embeddings available
    API->>C: search_query embed
    API->>DB: Vector search WHERE user_id
  else Index pending
    API->>DB: Keyword search WHERE user_id
  end
  API-->>App: Results
```

---

## 8. Sequence: reminder

```mermaid
sequenceDiagram
  participant Worker
  participant DB as PostgreSQL
  participant Push
  participant Mail

  Worker->>DB: Load due reminders
  loop each due reminder
    Worker->>Push: Send if token and permissioned
    Worker->>Mail: Send email reminder
    Worker->>DB: Record delivery status
  end
```

Both channels are attempted independently. Failure of one does not skip the other.

---

## 9. Sequence: Premium export

```mermaid
sequenceDiagram
  actor User
  participant App as Flutter
  participant API as NestJS
  participant Store
  participant DB as PostgreSQL
  participant Worker
  participant R2

  User->>App: Export
  App->>API: POST /biography/export
  API->>DB: Read entitlement
  alt Not premium
    API-->>App: PREMIUM_REQUIRED
    App->>Store: Purchase or restore
    App->>API: POST /billing/verify
    API->>Store: Verify receipt
    API->>DB: Upsert subscription
  end
  App->>API: POST /biography/export
  API->>DB: Enqueue render job
  Worker->>DB: Load chapters
  Worker->>R2: Store PDF
  App->>API: Poll job
  API-->>App: Signed download URL
  App->>R2: Download and save locally
```

---

## 10. Sequence: account deletion

```text
User confirms deletion
API marks user deleted / status=deleted
API revokes sessions
API enqueues delete_account
Worker deletes or schedules deletion of DB rows and R2 objects
Subsequent tokens fail closed
```

---

## 11. Activity: biography job

```text
job start
  load user; abort if deleted
  load memories + milestones
  retrieve related memories
  load chapters and edited flags
  for each target chapter:
    if user_edited and trigger != explicit regenerate: skip overwrite
    else generate from source memories
    validate faithfulness
    upsert chapter + source_memory_ids
  mark job complete
on error: increment attempts, retry or fail; do not delete memories
```

---

## 12. Module interaction on save

```text
EntriesService.save
  -> PreviewRepository.consume
  -> EntriesRepository.insert
  -> MemoriesRepository.insert
  -> MilestonesRepository.insertIfNeeded
  -> GamificationService.applySave
  -> JobsService.enqueue(embed_memory, update_biography, refresh_insights)
```

All of the durable writes except jobs enqueue occur in one DB transaction. Job enqueue happens after commit so a rolled-back save cannot create jobs. If enqueue fails after commit, a sweeper re-enqueues missing jobs for saved memories without embeddings.

---

## 13. Domain model

| Entity | Key fields | Notes |
|---|---|---|
| User | id, email, password_hash, timezone, status | Soft delete |
| Identity | provider, provider_subject | Google/Apple/password |
| Session | refresh_token_hash, expires_at, revoked_at | |
| Preference | language, theme, reminder_time | |
| PreviewSession | raw_text, extraction JSON, expires_at | Not a memory |
| Entry | raw_text, refined_text, mood, category | raw_text immutable |
| Memory | summary, events, people, emotions | 1:1 with entry |
| MemoryEmbedding | vector(1536), model | Owner denormalised |
| Chapter | content, user_edited, source_memory_ids | |
| Subscription | store, status, expires_at | Premium source |
| Job | type, payload, status, attempts | |

Stage-I field name `experienced` is invalid. Use `entry_id`.

---

## 14. Error workflows

| Situation | User-visible result | System result |
|---|---|---|
| Mic denied | Voice unavailable, text still possible | No preview call |
| Upload fail | Retry upload | No preview |
| Whisper fail | Retry or type instead | No memory |
| Groq fail | Retry or manual preview | No memory unless user saves manual text |
| Save conflict / reused preview | Error, refresh | No duplicate if preview consumed |
| Search embed fail | Keyword results or error | No cross-user fallback |
| Export unpaid | Premium screen | No file written |

Next: **Document 07 — Database Schema**.
