# Document 08 — API Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Style | HTTPS JSON REST |
| Base path | `/v1` |
| Auth | `Authorization: Bearer <accessToken>` unless noted |
| Status | Implementation contract |

## Conventions

- UTF-8 JSON
- Timestamps ISO-8601 UTC
- IDs are UUID strings
- Pagination: `cursor` + `limit`. Default/max limit TBD; until set, clients must send `limit` and servers must enforce a configured maximum
- Owner mismatch returns `NOT_FOUND`
- Idempotent save: reusing a consumed `previewId` returns `CONFLICT`

### Error object

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Readable message",
    "details": [{ "field": "email", "issue": "invalid" }],
    "requestId": "..."
  }
}
```

| HTTP | Code | When |
|---|---|---|
| 400 | VALIDATION_ERROR | Invalid body/query |
| 401 | UNAUTHENTICATED | Missing/invalid/expired access token |
| 403 | PREMIUM_REQUIRED | Local biography export or print without entitlement |
| 404 | NOT_FOUND | Missing resource or not owner |
| 409 | CONFLICT | Duplicate email, consumed preview |
| 429 | RATE_LIMITED | Limit TBD |
| 413 | VALIDATION_ERROR | Request too large |
| 500 | INTERNAL_ERROR | Unexpected failure; the cause is only in the logs |
| 503 | AI_UNAVAILABLE | Provider failure after retries |
| 503 | SERVICE_UNAVAILABLE | `/ready` cannot reach the database |

Every response has an `X-Request-Id` header. Error responses repeat it as `requestId`.

---

## 1. Auth

### POST `/v1/auth/register` — public

Request:

```json
{ "displayName": "Aanya", "email": "aanya@example.com", "password": "********" }
```

201:

```json
{
  "user": { "id": "uuid", "email": "aanya@example.com", "displayName": "Aanya", "emailVerified": false },
  "accessToken": "jwt",
  "refreshToken": "opaque"
}
```

Errors: `VALIDATION_ERROR`, `CONFLICT`.

### POST `/v1/auth/login` — public

```json
{ "email": "aanya@example.com", "password": "********" }
```

200 same token shape. Invalid credentials: `UNAUTHENTICATED`.

### POST `/v1/auth/google` — public

```json
{ "idToken": "google-id-token" }
```

### POST `/v1/auth/apple` — public

```json
{ "idToken": "apple-id-token", "nonce": "optional-nonce" }
```

### POST `/v1/auth/refresh` — public

```json
{ "refreshToken": "opaque" }
```

200 returns rotated tokens. Reuse of a revoked refresh token revokes the session family.

### POST `/v1/auth/logout`

Revokes current refresh session. 204.

### POST `/v1/auth/verify-email`

Body: `{ "code": "123456" }`. `204`. A wrong, old or used code gives `VALIDATION_ERROR` on `code`.

### POST `/v1/auth/verify-email/resend`

`202`. `RATE_LIMITED` within 60 seconds of the last code, or after 5 in an hour.

### POST `/v1/auth/forgot-password` — public

Body: `{ "email": "aanya@example.com" }`. Always `202`, so it never reveals whether an account exists.

### POST `/v1/auth/reset-password` — public

Body: `{ "email", "code", "newPassword" }`. `204`, and every session of the user ends. A wrong, old or used code gives `VALIDATION_ERROR` on `code`.

---

## 2. Current user

### GET `/v1/me`

```json
{
  "id": "uuid",
  "email": "aanya@example.com",
  "displayName": "Aanya",
  "tagline": "Dream. Plan. Achieve.",
  "photoUrl": null,
  "accountType": "free",
  "stats": { "entries": 56, "entriesToday": 1, "streak": 12, "milestones": 5 },
  "gamification": { "level": 5, "xp": 300, "xpToNext": 500 }
}
```

`tagline` may be null. `entriesToday` uses the user's own timezone. `photoUrl` is a short-lived signed URL when a photo exists. `xpToNext` depends on TBD XP rules.

### PATCH `/v1/me`

```json
{ "displayName": "Aanya S", "tagline": "Dream. Plan. Achieve.", "timezone": "Asia/Kolkata" }
```

An empty `tagline` removes it.

### GET/PATCH `/v1/me/preferences`

```json
{
  "language": "en",
  "biographyStyle": "storytelling",
  "theme": "light",
  "reminderTime": "19:30",
  "reminderSound": "chime",
  "emailReminders": true,
  "pushReminders": true
}
```

`PATCH` accepts any part and returns the whole record. Allowed values: `language` `en`; `biographyStyle` `storytelling`; `theme` `light`, `dark` or `cartoon`; `reminderSound` `chime`, `default` or `silent`; `reminderTime` `HH:MM`, or null when off.

### POST `/v1/me/export-data`

Starts privacy export. 202 `{ "requestId": "uuid", "status": "queued" }`. Not Premium-gated.

### DELETE `/v1/me`

Requires confirmation body `{ "confirm": true }`. 202. Sessions revoked immediately.

---

## 3. Media

### POST `/v1/media/sign-upload`

```json
{ "purpose": "entry_audio", "contentType": "audio/m4a", "byteSize": 123456 }
```

`byteSize` validated once limits are TBD.

200:

```json
{
  "mediaId": "uuid",
  "objectKey": "users/uuid/audio/uuid.m4a",
  "uploadUrl": "https://...",
  "expiresIn": "TBD"
}
```

### POST `/v1/media/confirm`

```json
{ "mediaId": "uuid" }
```

Marks object `ready` after verifying ownership. Preview of voice requires `ready` media.

### GET `/v1/media/{id}/sign-download`

Returns signed GET URL for owner only.

---

## 4. Preview and save

### POST `/v1/entries/preview`

Text:

```json
{
  "inputType": "text",
  "text": "Completed my placement interview today.",
  "language": "en",
  "prompts": {
    "smile": "placement interview",
    "toughest": "handling it well",
    "learned": "stay calm"
  }
}
```

Voice:

```json
{ "inputType": "voice", "audioObjectKey": "users/uuid/audio/uuid.m4a", "language": "en" }
```

200:

```json
{
  "previewId": "uuid",
  "rawText": "Completed my placement interview today.",
  "refinedText": "Today was an amazing day...",
  "mood": "happy",
  "category": "achievement",
  "isMilestone": true,
  "milestoneTitle": "First interview",
  "events": ["placement interview"],
  "people": [],
  "expiresAt": "2026-12-30T12:00:00Z"
}
```

This call does not insert `entries`.

### POST `/v1/entries`

```json
{
  "previewId": "uuid",
  "refinedText": "Today was an amazing day...",
  "mood": "happy",
  "category": "achievement",
  "isBookmarked": true,
  "isMilestone": true
}
```

201:

```json
{
  "id": "uuid",
  "entryDate": "2026-12-30",
  "rawText": "Completed my placement interview today.",
  "refinedText": "Today was an amazing day...",
  "mood": "happy",
  "category": "achievement",
  "isBookmarked": true,
  "jobs": { "embedding": "queued", "biography": "queued" }
}
```

---

## 5. Journal, calendar, milestones

### GET `/v1/entries?cursor=&limit=`

```json
{
  "items": [
    {
      "id": "uuid",
      "entryDate": "2026-05-25",
      "title": "Completed my placement interview today!",
      "category": "achievement",
      "mood": "happy",
      "isBookmarked": true
    }
  ],
  "nextCursor": null
}
```

### GET `/v1/entries/calendar?month=2026-05`

```json
{
  "month": "2026-05",
  "days": [{ "date": "2026-05-25", "mood": "happy", "entryCount": 1 }]
}
```

### GET `/v1/entries/{id}`

Returns full entry including `rawText` and `refinedText`.

### PATCH `/v1/entries/{id}`

```json
{ "refinedText": "...", "mood": "calm", "category": "learning", "isBookmarked": false }
```

`rawText` is ignored if sent. Text changes enqueue re-embedding.

### GET `/v1/milestones`

```json
{ "items": [{ "id": "uuid", "title": "First Internship", "occurredOn": "2026-05-10", "entryId": "uuid" }] }
```

---

## 6. Search

### POST `/v1/search`

```json
{ "query": "When did I crack the interview?", "limit": 10, "from": null, "to": null }
```

```json
{
  "mode": "semantic",
  "results": [
    { "entryId": "uuid", "score": 0.82, "snippet": "...", "entryDate": "2026-05-25" }
  ]
}
```

`mode` is `semantic` or `keyword_fallback`.

---

## 7. Insights, mood, mentor

### GET `/v1/insights?period=this_month`

```json
{
  "period": "this_month",
  "mood": { "label": "mostly happy", "score": 0.85 },
  "productiveDays": 18,
  "newLearnings": 12,
  "achievements": 7,
  "summary": "You were super productive this month..."
}
```

### GET `/v1/mood?period=this_month`

```json
{
  "points": [{ "date": "2026-05-01", "mood": "happy" }],
  "summary": { "happy": 18, "calm": 7, "sad": 3, "angry": 2 }
}
```

### POST `/v1/mentor/messages`

```json
{ "message": "How was my week?" }
```

```json
{ "reply": "Here's what I noticed about you this week...", "sourceEntryIds": ["uuid"] }
```

---

## 8. Biography

### GET `/v1/biography`

```json
{
  "title": "My Life Story",
  "chapters": 56,
  "pages": 248,
  "completionPct": 32,
  "updating": false
}
```

### GET `/v1/biography/chapters`

List of `{ id, title, sortOrder, updatedAt }`.

### GET `/v1/biography/chapters/{id}`

Includes `content`, `userEdited`, `sourceMemoryIds`.

### PATCH `/v1/biography/chapters/{id}`

```json
{ "title": "The Day I Cracked The Interview", "content": "..." }
```

Sets `userEdited = true`.

### POST `/v1/biography/regenerate`

```json
{ "chapterId": null }
```

`chapterId = null` regenerates non-protected chapters. Explicit chapter regenerate may overwrite that chapter after confirmation in the client.

---

## 9. Gamification and devices

### GET `/v1/gamification`

```json
{ "streak": 12, "xp": 300, "level": 5, "week": [true, true, true, true, true, false, false] }
```

### GET `/v1/achievements`

```json
{ "items": [{ "code": "early_bird", "name": "Early Bird", "unlocked": true, "progress": 1, "goal": 1 }] }
```

Achievement thresholds that are not yet decided remain configuration.

### PUT `/v1/devices/push-token`

```json
{ "platform": "android", "token": "..." }
```

---

## 10. Billing and export

### POST `/v1/billing/verify`

```json
{ "store": "google", "productId": "premium_export", "receipt": "..." }
```

Product IDs TBD at store setup. Server verifies with the store.

### GET `/v1/billing/entitlement`

```json
{ "premium": false, "expiresAt": null, "store": null }
```

### POST `/v1/biography/export`

```json
{ "format": "pdf" }
```

Unpaid: `PREMIUM_REQUIRED`.  
Paid: 202 `{ "exportId": "uuid", "jobId": "uuid" }`.

### GET `/v1/biography/exports/{id}`

When ready:

```json
{ "status": "ready", "downloadUrl": "https://...", "expiresIn": "TBD" }
```

Print uses the same entitlement and PDF artefact.

---

## 11. Magical features

| Method | Path | Result |
|---|---|---|
| POST | `/v1/magical/movie` | 202 job |
| POST | `/v1/magical/podcast` | 202 job |
| GET | `/v1/magical/time-machine?monthDay=05-25` | Owner entries for that day in previous years |
| POST | `/v1/future-letters` | `{ "body": "...", "deliverOn": "2027-12-30" }` |
| GET | `/v1/future-letters` | Owner letters |
| POST | `/v1/share/highlights` | Share text/payload, no public profile |

Time machine example:

```json
{ "monthDay": "05-25", "items": [{ "year": 2025, "entryId": "uuid", "snippet": "..." }] }
```

---

## 12. Jobs and health

### GET `/v1/jobs/{id}`

```json
{ "id": "uuid", "type": "update_biography", "status": "running", "error": null }
```

### GET `/health` / GET `/ready`

No auth. Ready checks database connectivity.

---

## 13. Security requirements on the API

- Private endpoints require a valid access token
- Refresh tokens are hashed at rest
- Media URLs are signed and owner-checked
- Export endpoints re-check entitlement at request time
- CORS is irrelevant to native apps but production must still restrict browser origins if a future web client appears

Next: **Document 06 — LLD**.
