# API Documentation

Updated: 31 December 2026 (Sprint 5). Health, accounts, `/me` and preferences are implemented.

Request and response formats are defined in [08-api-documentation.md](../02-design/08-api-documentation.md), which remains the contract. This file tracks implementation status and lists corrections. The interactive reference is at `/docs`, outside production only.

## 1. Conventions

- Base path `/v1`, JSON, HTTPS. Private routes need `Authorization: Bearer <access token>`.
- The user is always taken from the token, never from the request.
- Another user's resource returns 404.
- Errors use `{ "error": { code, message, details, requestId } }`.

## 2. Endpoint status

| Area | Endpoints | Sprint | Status |
|---|---|---|---|
| Health | `GET /health`, `GET /ready` | 1, 3 | Completed |
| Auth | `POST /auth/register`, `/login`, `/google`, `/apple`, `/refresh`, `/logout`, `/verify-email`, `/verify-email/resend`, `/forgot-password`, `/reset-password` | 4 | Completed; Google and Apple with mock accounts only |
| User | `GET`, `PATCH /me` | 4 | Completed |
| User | `GET`, `PATCH /me/preferences` | 5 | Completed |
| Media | `POST /media/sign-upload`, `/media/confirm`; `GET /media/{id}/sign-download` | 6 | Pending |
| Capture | `POST /entries/preview`, `POST /entries` | 6, 7 | Pending |
| Journal | `GET /entries`, `/entries/calendar`, `/entries/{id}`; `PATCH /entries/{id}`; `GET /milestones` | 8 | Pending |
| Gamification | `GET /gamification`, `GET /achievements` | 8 | Pending |
| Search | `POST /search` | 9 | Pending |
| Biography | `GET /biography`; chapter list, read and edit; `POST /biography/regenerate` | 10 | Pending |
| Jobs | `GET /jobs/{id}` | 10 | Pending |
| Devices | `PUT /devices/push-token` | 11 | Pending |
| Insights | `GET /insights`, `GET /mood`, `POST /mentor/messages` | 12 | Pending |
| Billing | `POST /billing/verify`, `GET /billing/entitlement` | 13 | Pending |
| Export | `POST /biography/export`, `GET /biography/exports/{id}` | 13 | Pending |
| Privacy | `POST /me/export-data`, `DELETE /me` | 13 | Pending |
| Magical | Movie, podcast, time machine, future letters, share highlights | 14 | Pending |

## 3. Corrections proposed

| ID | Gap | Correction |
|---|---|---|
| API-G1 | Test API-06 expects an access token to fail straight after logout, but the design's JWT holds only the user ID and cannot be cancelled | Done in Sprint 4 |
| API-G2 | Free data export has no way to check progress or download the file | Add `GET /me/export-data/{requestId}` |
| API-G3 | Movie and podcast start a job, but the result cannot be fetched | Add `GET /magical/outputs/{id}` |
| API-G4 | Photos can be uploaded but not attached to an entry | Add `mediaIds` on save, and `media` on entry detail |
| API-G5 | Test API-35 reads one future letter; only a list exists | Add `GET /future-letters/{id}` |
| API-G6 | The preview example omits guided-prompt answers from `rawText`; the AI document says they are included | Follow the AI document and correct the example |
| API-G7 | Unpaid export is "402/403" | Use 403 with `PREMIUM_REQUIRED` |
| API-G8 | A failed save is "404 or 409" | Already used: 409. Missing, expired or another user's: 404 |
| API-G9 | Subscription renewals and refunds are not received | Add Google and Apple server notifications, plus a refresh job |
| API-G10 | Retrying an upload or save on a weak network is only partly covered | A repeated save of the user's own used preview returns 409 with the existing entry ID |
| API-G11 | `achievements`, `emotions`, `learnings` and `challenges` are missing from the preview response | Add them |

Dependent on owner decisions: entry deletion (OD-24), entry date (OD-25).

## 4. Limits

Sign-in, preview, search and mentor are rate limited. Limits are configuration. Development allows 10 account requests a minute from one address. Production values need test evidence (D-22).
