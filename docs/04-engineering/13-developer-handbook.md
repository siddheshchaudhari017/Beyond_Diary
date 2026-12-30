# Document 13 — Developer Handbook

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Depends on | Documents 06–09, 14, 15, 16 |
| Status | Deepened handbook for skeleton creation and daily work |

Application code is not in the repository yet. Use this handbook to create the skeleton and to work after it exists.

---

## 1. Read first

1. `docs/00-inception/03-open-decisions.md`
2. PRD, SRS, user stories
3. HLD, LLD, schema, API, workflows
4. AI docs, security docs, `AGENTS.md`

If a Stage-I artefact conflicts with these docs, the docs win.

---

## 2. Prerequisites

| Tool | Use |
|---|---|
| Flutter stable | Android and iOS apps |
| Node.js LTS | NestJS API and worker |
| PostgreSQL with pgvector | Source of truth |
| Docker optional | Local Postgres, MailHog, S3 stub |
| Android Studio and/or Xcode | Device builds |
| Real Android or iOS device | Mic, push, billing, local file save |

Credentials, when live providers are used: R2, Whisper, Groq, Cohere, Google/Apple identity, SMTP. Push provider TBD.

---

## 3. First-time setup

```text
git clone <repo>
cp .env.example .env
# fill secrets; leave TBD values marked TBD until decided
docker compose -f infra/docker-compose.yml up -d
cd apps/api
npm install
npm run migrate
npm run start:dev
npm run start:worker
cd ../mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<dev-host>:3000
```

Script names may be adjusted when the skeleton is created. The process split API vs worker must remain.

iOS simulator cannot reach `localhost` of the host the same way as some Android emulators. Use the correct host address for the target.

---

## 4. Daily run

1. Start database
2. Start API and confirm `GET /health` and `GET /ready`
3. Start worker
4. Run Flutter on emulator, simulator, or device
5. Use synthetic accounts only

Voice, push, billing, and local PDF save need a real device for full verification.

---

## 5. Story workflow

1. Pick a story ID from Document 03, for example `US-06`.
2. Read acceptance criteria and the matching API/schema/LLD sections.
3. Implement backend contract first if it is new.
4. Implement Flutter against the contract.
5. Add unit/API tests. Add owner-isolation tests for private reads.
6. Open a PR with story ID, test evidence, and doc updates if the contract changed.

Build order is in Document 04 and `AGENTS.md`. Do not start magical features before save, search, and biography exist.

---

## 6. Local fakes

CI and optional local mode use adapter fakes:

- Whisper returns a fixture transcript
- Groq returns fixture JSON
- Cohere returns deterministic 1536-d vectors
- Mail/push record messages without sending
- Billing fake can mark a test user Premium after an explicit test verify

Fakes must still enforce owner scoping. A fake is not a reason to skip authz.

---

## 7. Synthetic data

Use invented diaries, for example "Completed my placement interview today." Do not copy real personal diaries, classmates' private writing, or production dumps into development.

Two users, A and B, are the minimum fixture for isolation tests.

---

## 8. Debugging guide

| Symptom | Check |
|---|---|
| 401 loop | Refresh rotation, device clock, secure storage, deleted user |
| Preview 503 / AI_UNAVAILABLE | Provider keys, adapter logs by request ID, fallback path |
| Preview created a journal row | Preview/save split is broken |
| Empty journal after save | Save transaction, auth user mismatch |
| Empty search | Embed job status, `user_id` filter, keyword fallback |
| Duplicate save | Preview lock and `consumed_at` |
| `raw_text` changed after edit | Immutability bug |
| Export denied for paid user | Subscription row, store verify, expiry |
| Export allowed for free user | Server entitlement check missing |
| Missing reminder | Timezone, worker running, token registration, channel flags |
| Biography never updates | Job enqueue after commit, worker process, user still active |
| Cross-user 200 | Owner predicate missing; treat as S1 |

Do not print diary text into shared debug channels, chat, or tickets. Use entry IDs and request IDs.

---

## 9. Request tracing

Every API response path should be traceable by `requestId`. Worker jobs spawned by a user action should carry the originating request or job id in logs.

---

## 10. Definition of done

A story is done when:

- Acceptance criteria pass on the intended platform
- Owner scoping is tested for new private endpoints
- Preview/save, raw text, and Premium rules still hold
- No secrets committed
- Docs updated if a contract changed
- Empty, error, and permission-denied states exist where the story needs them
- Android and iOS are both considered; a platform-specific gap is recorded, not ignored

---

## 11. Release support

Developers supporting a release use Documents 28–31: UAT journeys, deployment smoke tests, backup awareness, and redacted monitoring.

---

## 12. Hard no

- Localhost-only "production"
- React mobile client in this release
- Client-side Whisper/Groq/Cohere
- Invented languages, TTLs, XP, media limits, SLOs, push vendor, or cloud host

Next: **Document 17 — Git and Collaboration**.
