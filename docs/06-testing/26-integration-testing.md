# Document 26 — Integration Testing Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened; Not executed |
| Environment | Staging preferred; local allowed for DB+fake AI |

---

## 1. Scope

Verify components together. Integration tests prove that the contracts in Documents 05–12 survive real adapters, storage, jobs, and stores.

---

## 2. Topology under test

```text
Flutter or API client
  -> NestJS API
  -> PostgreSQL + pgvector
  -> Worker
  -> R2
  -> Whisper / Groq / Cohere   (live in staging, fake in CI)
  -> Mail
  -> Push (when provider chosen)
  -> Store sandbox
```

---

## 3. Flows

| ID | Flow | Systems | Assertion |
|---|---|---|---|
| INT-01 | Voice preview | App, API, R2, Whisper, Groq | Preview text reasonably matches speech; no entry yet |
| INT-02 | Save + embed | API, worker, Cohere, pgvector | Embedding row exists; search finds entry |
| INT-03 | Biography job | Worker, Groq, DB | Chapter created; save latency unaffected |
| INT-04 | Reminder | Worker, mail, push | Both channels attempted independently |
| INT-05 | Premium | App, store sandbox, API, R2 | PDF download after purchase |
| INT-06 | Deletion | API, worker, R2 | Objects gone; login fails |
| INT-07 | Provider outage | API, failing Groq | Fallback preview available; no journal row |
| INT-08 | Worker down at save | API, DB | Save 201; jobs catch up when worker returns |
| INT-09 | Edited chapter | API, worker | Later save does not overwrite edit |
| INT-10 | Data export | API, worker, R2 | Free user receives private export |
| INT-11 | Time machine | API, DB | Owner past-year entries only |
| INT-12 | Refresh + private call | App, API | Expired access token refreshes once |
| INT-13 | Photo upload | App, API, R2 | Confirm required before media is ready |
| INT-14 | Search isolation live | API, Cohere, DB | User A never sees B |

---

## 4. Detailed procedures

### INT-01 Voice preview

1. Sign in as A on a device.
2. Sign upload, PUT audio, confirm.
3. Request voice preview.
4. Assert preview fields.
5. Assert journal count unchanged.
6. Discard.
7. Assert journal still unchanged.

### INT-02 Save and embed

1. Save a unique sentence.
2. Assert 201 immediately.
3. Wait for `embed_memory` success.
4. Search a paraphrase.
5. Assert hit belongs to A.
6. Repeat search as B; assert no A hit.

### INT-03 Biography

1. Note chapter `updatedAt`.
2. Save entry.
3. Assert save did not wait for chapter job.
4. Poll job or book `updating`.
5. Assert chapter reflects new memory or records job failure without deleting the entry.

### INT-04 Reminders

1. Set reminder a few minutes ahead in the user's timezone.
2. Keep push permission granted if provider exists.
3. Assert email received.
4. Assert push received when configured.
5. Deny notification permission on a second run; assert email still sent.

### INT-05 Premium

1. Free export -> `PREMIUM_REQUIRED`, no local file.
2. Sandbox purchase and verify.
3. Export -> job -> signed download -> local file.
4. Restore on reinstall.

### INT-06 Deletion

1. Create entry and media.
2. Delete account.
3. Assert old token fails.
4. Assert login fails.
5. Assert R2 prefix deleted or scheduled according to privacy policy.
6. Assert a queued job does not recreate chapters.

### INT-07 Outage

1. Force Groq failure.
2. Preview request.
3. Assert retry or manual fallback.
4. Do not save; assert no memory.

---

## 5. Data

Use synthetic diaries. Include at least one non-English sample once the language list exists. Do not use production user data.

---

## 6. Fault injection

| Fault | Method |
|---|---|
| Groq 500 | Staging stub or fake in a dedicated staging config |
| Cohere timeout | Same |
| Worker stopped | Scale worker to zero |
| R2 confirm missing object | Skip PUT |
| Invalid receipt | Sandbox invalid payload |

---

## 7. Pass rule

Each flow completes and security assertions hold. Live AI quality is recorded, not given an invented numeric gate. If push provider is still TBD, INT-04 push half is Blocked, not Pass; email half must still run.

---

## 8. Evidence

For each INT case: date, build, environment, pass/fail/blocked, request IDs, defects.

Next: **Document 27 — Bug Tracking**.
