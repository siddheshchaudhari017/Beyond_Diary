# Architecture

Updated: 31 December 2026 (Sprint 0). Proposed for approval.

This is the summary. The detailed contracts are the [HLD](../02-design/05-hld.md), [LLD](../02-design/06-lld.md), [workflows](../02-design/09-workflows-and-interactions.md) and [AI design](../03-ai/10-ai-integration-and-processing.md).

## 1. System

```mermaid
flowchart LR
  App[Flutter app<br/>Android and iOS] -->|HTTPS + JWT| API[NestJS API]
  App -->|signed URL| R2[(Cloudflare R2<br/>private)]
  API --> DB[(PostgreSQL<br/>+ pgvector + pg-boss)]
  API --> R2
  Worker[NestJS worker] --> DB
  Worker --> R2
  API --> AI[Whisper, LLM, Cohere]
  Worker --> AI
  Worker --> Notify[Email and push]
  API --> Stores[Google Play and App Store]
```

One NestJS codebase runs as two processes: the API answers the app, and the worker does slow jobs. This is simpler to run than microservices and still lets each part scale separately.

## 2. Technology

Versions are the latest published on 31 December 2026. Exact versions will be locked in Sprint 1 after they install and build together.

| Part | Choice | Status |
|---|---|---|
| Mobile | Flutter 3.50.3 (installed) | Approved |
| Server | Node.js 24 LTS line (24.12.0 installed), NestJS 12 | Approved |
| Database | PostgreSQL 17 + pgvector | Approved |
| Jobs | pg-boss 12; needs Node 22.12 or later | Approved |
| Language model | Groq; LLaMA 3 unavailable | **OD-01** |
| Speech to text | Whisper; OpenAI endpoint closes February 2027 | **OD-02** |
| Embeddings | Cohere `embed-v4.0`, 1536 dimensions | Approved; not listed as deprecated. A newer v5 exists, but no change is proposed |
| Files | Cloudflare R2 | Approved |
| State, routing, HTTP, SQL, hashing | Riverpod, go_router, dio, Kysely, Argon2id | **OD-08** |
| Push / hosting | Firebase proposed / undecided | D-18 / D-12 |

## 3. Mobile app

```text
Screen -> Controller -> Repository -> API client
                                   -> Phone services (mic, files, billing, notifications)
```

- Screens never call the network directly.
- One place attaches tokens and refreshes them. Several requests failing at once share one refresh, because a second use of the old refresh token would sign the user out.
- Tokens are kept in secure storage. A local draft is kept until the server confirms the save.
- No AI, storage or signing keys are in the app.

## 4. Server

```text
Controller -> Service -> Repository (SQL, always takes userId)
                      -> Port -> Adapter (Groq, Cohere, R2, mail, push, stores)
```

Each external service sits behind an interface with a fake version, so tests run without keys or cost. This is also what makes replacing LLaMA or Whisper a small change.

## 5. From experience to biography

```mermaid
sequenceDiagram
  actor U as User
  participant A as App
  participant S as API
  participant W as Worker
  U->>A: Speak or type
  A->>S: Preview (audio already in R2)
  S->>S: Transcribe, extract, validate
  S-->>A: Preview only, not a memory
  U->>A: Review, edit, save
  A->>S: Save
  S->>S: One transaction: entry, memory, milestone, streak
  S-->>A: Saved
  S->>W: Jobs
  W->>W: Embedding, chapters, insights
```

Safeguards:

1. The user's original words are stored separately and never change.
2. Nothing becomes a memory without the user's approval.
3. AI output must match a fixed structure, and its events and names must be supported by the user's words. Otherwise the user gets a manual version.
4. Chapters record which memories they used. Chapters the user edited are not overwritten automatically.
5. Prompts are versioned files (`extract_v1`, `chapter_v1`).

**Limit to be aware of:** automatic checking can catch unsupported names and events, but not every subtle invention, especially across languages. User review is the main protection.

## 6. Jobs

pg-boss runs the queue; the `jobs` table is the status shown to users. The documents add jobs after the save commits and use a sweeper to repair missed ones. In Sprint 3 we will check whether pg-boss can add jobs inside the save transaction, which would remove that gap. The sweeper stays either way.

## 7. Security

| Area | Design |
|---|---|
| Passwords | Argon2id (proposed) |
| Access token | Short-lived JWT with user and session ID |
| Refresh token | Random, stored hashed, replaced on each use; reuse cancels that login family |
| Data ownership | `user_id` in every private query; tested with two users on every private endpoint |
| Files | Private bucket, short signed URLs issued after an ownership check |
| Premium | Checked on the server at export time |
| Logs | Request IDs only; no diary text, tokens or signed URLs |

## 8. Environments

Development, staging and production have separate databases, buckets and keys. CI uses fake AI services and a temporary PostgreSQL.
