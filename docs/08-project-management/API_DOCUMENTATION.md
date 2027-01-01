# API Documentation

Updated: 31 December 2026 (Sprint 16). Every endpoint in the contract is implemented, except where the table says otherwise.

Request and response formats are defined in [08-api-documentation.md](../02-design/08-api-documentation.md), which remains the contract. This file tracks implementation status and lists corrections. The interactive reference is at `/docs`, outside production only.

## 1. Conventions

- Base path `/v1`, JSON, HTTPS. Private routes need `Authorization: Bearer <access token>`.
- The user is always taken from the token, never from the request.
- Another user's resource returns 404.
- Errors use `{ "error": { code, message, details, requestId } }`.

## 2. Endpoint status

| Area | Endpoints | Sprint | Status |
|---|---|---|---|
| Health | `GET /health`, `/health/jobs`, `/ready` | 1, 3, 15 | Completed |
| Auth | `POST /auth/register`, `/login`, `/google`, `/apple`, `/refresh`, `/logout`, `/verify-email`, `/verify-email/resend`, `/forgot-password`, `/reset-password` | 4 | Completed; Google and Apple with mock accounts only |
| User | `GET`, `PATCH /me` (also `avatar`, `setupDone`), `GET /me/avatar-catalogue` | 4 | Completed; 403 for a Premium item without Premium |
| User | `GET`, `PATCH /me/preferences` | 5 | Completed |
| Media | `POST /media/sign-upload`, `/media/confirm`; `GET /media/{id}/sign-download` | 6 | Completed; real R2 not tried |
| Capture | `POST /entries/preview`, `POST /entries` | 6, 7 | Completed; real AI not tried |
| Journal | `GET /entries`, `/entries/calendar`, `/entries/{id}`; `PATCH`, `DELETE /entries/{id}`; `GET /milestones` | 8 | Completed |
| Gamification | `GET /gamification`, `GET /achievements` | 8 | Completed |
| Search | `POST /search` | 9 | Completed; real Cohere not tried |
| Biography | `GET /biography`; chapter list (`?content=true` adds the words), read and edit; `POST /biography/regenerate` | 10 | Completed |
| Jobs | `GET /jobs/{id}` | 10 | Completed |
| Devices | `PUT`, `DELETE /devices/push-token` | 11 | Completed; no app uses it yet |
| Insights | `GET /insights`, `GET /insights/motivation` (reason, count, feeling, gesture, message), `GET /mood` (also `period=all_time`), `POST /mentor/messages` | 12 | Completed; 503 without an AI key |
| Billing | `POST /billing/verify`, `GET /billing/entitlement` | 13 | Test purchases only |
| Export | `POST /biography/export` (optional `character`, a PNG of the avatar for the cover), `GET /biography/exports/{id}` | 13 | Completed |
| Privacy | `POST /me/export-data`, `GET /me/export-data/{id}`, `DELETE /me` | 13 | Completed |
| Magical | `GET /magical/time-machine`, `GET /magical/recap`; future letters: list, read, write, delete; `POST /share/highlights` | 14 | Completed. The recap replaces the movie and podcast jobs (D-51) |

## 3. Corrections proposed

| ID | Gap | Correction |
|---|---|---|
| API-G1 | Test API-06 expects an access token to fail straight after logout, but the design's JWT holds only the user ID and cannot be cancelled | Done in Sprint 4 |
| API-G2 | Free data export has no way to check progress or download the file | Done |
| API-G3 | Movie and podcast start a job, but the result cannot be fetched | Not needed: both play on the device (D-51) |
| API-G4 | Photos can be uploaded but not attached to an entry | Done |
| API-G5 | Test API-35 reads one future letter; only a list exists | Done |
| API-G6 | The preview example omits guided-prompt answers from `rawText`; the AI document says they are included | Done: answers are part of `rawText` |
| API-G7 | Unpaid export is "402/403" | Done |
| API-G8 | A failed save is "404 or 409" | Already used: 409. Missing, expired or another user's: 404 |
| API-G9 | Subscription renewals and refunds are not received | **Open** until store accounts exist |
| API-G10 | Retrying an upload or save on a weak network is only partly covered | A repeated save of the user's own used preview returns 409 with the existing entry ID |
| API-G11 | `achievements`, `emotions`, `learnings` and `challenges` are missing from the preview response | Done |

`GET /health/jobs` answers 503 when a job has waited more than 10 minutes, so monitoring notices a stopped worker.

Answers are never cached (`Cache-Control: no-store`). Download links keep the same address for half their life, so a phone can reuse a photo it already has.

## 4. Limits

Sign-in, preview, search and mentor are rate limited. Limits are configuration. Development allows 10 account requests a minute from one address. Production values need test evidence (D-22).
