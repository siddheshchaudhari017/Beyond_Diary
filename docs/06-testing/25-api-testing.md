# Document 25 — API Testing Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened; Not executed |
| Contract | Document 08 |

---

## 1. Setup

- Test database with Document 07 migrations and pgvector
- Two users, A and B
- Fake AI adapters in CI
- Auth helper to obtain tokens
- Synthetic payloads only

Record request, response code, error code, and DB assertion. Do not store tokens in shared reports.

---

## 2. Global contract checks

| Check | Expect |
|---|---|
| Private endpoint, missing token | 401 `UNAUTHENTICATED` |
| Private resource, user A requests user B id | 404 `NOT_FOUND` |
| Invalid body | 400 `VALIDATION_ERROR` |
| Error body shape | `{ error: { code, message, details?, requestId } }` |
| Health | 200 without auth |

Apply the 401/404 checks to every private resource family: entries, media, chapters, jobs, letters, exports, search is list-scoped.

---

## 3. Auth cases

| ID | Request | Expect |
|---|---|---|
| API-01 | POST `/v1/auth/register` valid | 201 + tokens |
| API-02 | POST `/v1/auth/register` duplicate email | 409 `CONFLICT` |
| API-03 | POST `/v1/auth/login` wrong password | 401 |
| API-04 | POST `/v1/auth/refresh` | rotated tokens; old refresh fails |
| API-05 | Refresh reuse after rotation | family revoked |
| API-06 | POST `/v1/auth/logout` then private GET | 401 |
| API-07 | Deleted user token | 401 |
| API-08 | GET `/v1/me` | owner profile only |

Google/Apple token verify cases run in staging with provider test tokens.

---

## 4. Preview and save cases

| ID | Request | Expect |
|---|---|---|
| API-09 | POST `/v1/entries/preview` text | 200 previewId; `entries` count unchanged |
| API-10 | POST preview blank text | 400 |
| API-11 | POST preview voice with B's audio key as A | 404 or 400; no B transcript leak |
| API-12 | POST `/v1/entries` save | 201; entries+memories rows exist |
| API-13 | POST save reuse previewId | 409 |
| API-14 | POST save with client rawText different from preview | stored raw_text equals preview |
| API-15 | PATCH `/v1/entries/{id}` with rawText | raw_text unchanged |
| API-16 | POST save other user's previewId | 404 |
| API-17 | GET `/v1/entries` as A | only A items |
| API-18 | GET `/v1/entries/{B}` as A | 404 |
| API-19 | Save then GET journal immediately | entry visible; jobs queued |

Example:

```text
POST /v1/entries/preview
Authorization: Bearer A
{ "inputType": "text", "text": "Walked after the interview." }
Expect 200
SELECT count(*) FROM entries WHERE user_id = A  -- unchanged
```

---

## 5. Search, media, biography

| ID | Request | Expect |
|---|---|---|
| API-20 | POST `/v1/search` as A | only A IDs |
| API-21 | POST search blank query | 400 |
| API-22 | POST `/v1/media/sign-upload` | key contains caller user id |
| API-23 | GET sign-download for B media as A | 404 |
| API-24 | GET `/v1/biography` free user | 200, readable |
| API-25 | PATCH chapter | `userEdited` true |
| API-26 | GET chapter of B as A | 404 |

---

## 6. Premium, privacy, deletion

| ID | Request | Expect |
|---|---|---|
| API-27 | POST `/v1/biography/export` free | `PREMIUM_REQUIRED` |
| API-28 | POST export premium | 202 |
| API-29 | POST `/v1/me/export-data` free | 202 |
| API-30 | DELETE `/v1/me` without confirm | 400 |
| API-31 | DELETE `/v1/me` confirm | 202; subsequent token 401 |
| API-32 | POST `/v1/billing/verify` invalid receipt | remains Free |

---

## 7. Jobs, reminders, magical

| ID | Request | Expect |
|---|---|---|
| API-33 | GET `/v1/jobs/{B}` as A | 404 |
| API-34 | GET time-machine as A | only A items |
| API-35 | GET future letter of B as A | 404 |
| API-36 | POST mentor as A | sourceEntryIds belong to A |
| API-37 | GET `/health` `/ready` | 200 when DB up |

---

## 8. Negative authz matrix

For each of `entries`, `media`, `chapters`, `jobs`, `future-letters`, `biography/exports`:

1. No token -> 401
2. Other user id -> 404
3. Owner id -> success or documented empty

---

## 9. CI command intent

Once the skeleton exists:

```text
npm test                 # unit
npm run test:api         # API + Postgres + fakes
```

Exact script names may change. The API suite must include isolation cases.

---

## 10. Evidence template

```text
Case ID:
Build:
Request: method path, no token value
Status:
Error code:
DB assertion:
Result: Not executed | Pass | Fail | Blocked
```

Next: **Document 26 — Integration Testing**.
