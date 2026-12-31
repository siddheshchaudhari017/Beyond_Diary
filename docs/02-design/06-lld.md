# Document 06 — Low-Level Design (LLD)

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Depends on | HLD, workflows, schema, API |
| Status | Module-level implementation design |

---

## 1. Flutter low-level structure

```text
lib/
  app/                 bootstrap, router, theme
  core/                api client, errors, result types
  features/<name>/
    presentation/      screens, widgets
    application/       controllers
    domain/            models
    data/              dto + repository impl
  platform/            mic, push, billing, share, files, secure storage
```

### 1.1 Token handling

1. Attach access token to private calls.
2. On 401, attempt one refresh.
3. If refresh fails, clear secure storage and route to login.
4. Never persist tokens in plain shared preferences.

### 1.2 Local draft

During capture, keep:

- input type
- raw text or local audio path
- last preview payload

Clear the draft only after save 201. If preview fails, the draft remains.

### 1.3 Screen state

Each screen handles loading, empty, error, and content. Preview and export show determinate or indeterminate progress. Biography shows `updating` from `GET /biography`.

---

## 2. NestJS request pipeline

```text
Request
  -> request ID
  -> auth guard (except public routes)
  -> DTO validation
  -> controller
  -> service
  -> repository / adapter
  -> error filter mapping to standard error object
```

Public routes: register, login, google, apple, refresh, forgot-password, reset-password, health, ready.

---

## 3. Auth internals

### Password registration

```text
validate DTO
if email exists -> CONFLICT
hash password
tx: insert user, identity(password), preferences, gamification, biography
    add job send_email_code(verify_email)
    create refresh session hash
sign access JWT { sub: userId, sid: session family }
return tokens
```

Passwords are hashed with Argon2id (D-14a).

### Social login

```text
verify provider token with Google/Apple
extract subject + email
find identity
if missing and the email is already used -> CONFLICT
if missing: create user + identity
if user deleted: reject
issue session
```

### Refresh rotation

```text
hash presented refresh token
find session where hash matches, not revoked, not expired
revoke old session
insert new session
return new tokens
if the token was already used: revoke every session in its family
otherwise: UNAUTHENTICATED
```

### Email codes

```text
request: refuse within 60 seconds or after 5 in an hour; add job in the same transaction
job:     create the code, store its keyed hash and expiry, send the email
use:     count the try, then compare; a correct code is cleared
reset:   save the new password hash, mark the email verified, revoke all sessions
```

Forgot-password always answers 202, whether or not the address has an account.

---

## 4. Preview internals

### 4.1 Text

```text
assert text not blank
raw = normalised text plus optional prompt answers, stored as the user's words
call Groq extract_v1(raw, language)
validate extraction schema
insert preview_sessions(expires_at = now + PREVIEW_TTL)
return preview
```

`PREVIEW_TTL` is TBD and comes from config.

### 4.2 Voice

```text
load media_objects by key + user_id + status=ready
fetch audio from R2 using server credentials
transcript = Whisper(audio, language)
raw = transcript
continue as text extraction
```

### 4.3 Manual fallback

If AI fails, API may return:

```json
{ "fallback": true, "rawText": "...", "refinedText": "...", "previewId": "..." }
```

Manual preview copies raw text into refined text and uses empty extraction arrays. Save path stays the same.

---

## 5. Save transaction

```text
BEGIN
  preview = SELECT ... WHERE id=:previewId AND user_id=:uid AND consumed_at IS NULL AND expires_at > now() FOR UPDATE
  if missing -> NOT_FOUND or CONFLICT
  insert entries(..., raw_text=preview.raw_text, refined_text=dto.refinedText ?? preview.refined_text)
  insert memories from preview.extraction with user edits applied to mood/category/refined text
  if milestone: insert milestones
  apply streak/xp
  update preview consumed_at
  enqueue jobs
COMMIT
```

Client-supplied `rawText` is ignored.

---

## 6. Edit entry

```text
load entry by id + user_id
update refined fields only
if refined_text changed:
  update memory summary
  enqueue embed_memory with new hash
  enqueue update_biography
```

---

## 7. Embedding worker

```text
job embed_memory { memoryId, userId }
load memory+entry where user active
text = refined_text + "\n" + summary
hash = sha256(text)
if existing embedding hash matches: succeed
vector = Cohere embed-v4.0 search_document 1536
upsert memory_embeddings
```

---

## 8. Search internals

```text
validate query
if owner has no embeddings: keyword search
else:
  try semantic
  on Cohere failure: keyword fallback
return snippets truncated from refined_text
```

Keyword search:

```sql
SELECT ... FROM entries
WHERE user_id = $1
  AND (refined_text ILIKE '%'||$2||'%' OR raw_text ILIKE '%'||$2||'%')
ORDER BY entry_date DESC
LIMIT $3;
```

---

## 9. Biography worker

Context selection algorithm:

1. Load all milestone memories.
2. Load memories from the last N days. N TBD; until set, use a configured window.
3. Embed a chapter query and retrieve additional memories.
4. Deduplicate by memory id.
5. Sort by entry date.

Generation:

```text
for chapter plan in planned chapters:
  if chapter.user_edited and not explicit regenerate: continue
  prompt with memories JSON only
  validate non-empty content
  upsert chapter
update biography.updated_at
```

Faithfulness check: extracted event strings in the chapter should be supported by source memories. If the check fails, keep the previous chapter and fail the job.

---

## 10. Insights and mentor

Insights can be computed from structured fields without an LLM for counts, and optionally summarised by Groq. Mentor always retrieves owner memories first and sends only those snippets.

Mentor must refuse or ignore requests to reveal another user's data; there is no API for that.

---

## 11. Gamification

```text
today = date in users.timezone
if last_entry_date == today: no streak change
else if last_entry_date == today - 1 day: streak += 1
else: streak = 1
last_entry_date = today
xp += configured save award   # TBD
level = configured level curve # TBD
evaluate badge rules
```

Multiple saves on the same local day do not increase streak twice.

---

## 12. Reminder scheduler

```text
every minute or configured tick:
  for users with reminder_time:
    compute next local reminder instant
    if due and no reminder row for that local date+channel:
      insert pending reminder rows for enabled channels
worker sends pending rows
```

---

## 13. Billing and export

```text
verify receipt with store
upsert subscription by original_transaction_id
export:
  if not active premium: PREMIUM_REQUIRED
  insert biography_exports
  enqueue render_biography_pdf
worker renders PDF from chapters, stores R2, marks ready
```

Restore purchase re-verifies with the store and updates entitlement.

---

## 14. Media

Object key format:

```text
users/{userId}/{purpose}/{uuid}
```

Confirm step:

```text
HEAD object in R2
if missing: VALIDATION_ERROR
set status=ready
```

Download signing checks `media.user_id == auth.user_id`.

---

## 15. Account deletion

```text
PATCH user status=deleted, deleted_at=now
revoke all sessions
enqueue delete_account
worker deletes R2 prefix users/{userId}/
cascade DB delete or anonymise according to privacy policy
```

---

## 16. Error handling matrix

| Layer | Example | Handling |
|---|---|---|
| DTO | bad email | 400 |
| Auth | expired JWT | 401 |
| Domain | preview expired | 404 |
| Provider | Groq 500 | retry, then 503 or fallback |
| DB | unique email | 409 |
| Queue | job crash | retry with backoff; attempts recorded |

Retries use exponential backoff. Maximum attempts TBD in config.

---

## 17. Idempotency

- Save: preview row lock + consumed_at
- Verify billing: unique store transaction id
- Jobs: idempotency_key unique
- Confirm media: already-ready returns success

---

## 18. Testing seams

Adapters are interfaces:

- `SpeechToTextPort`
- `LlmPort`
- `EmbeddingPort`
- `ObjectStoragePort`
- `BillingPort`
- `MailPort`
- `PushPort`

Unit tests use fakes. Integration tests use Postgres and fake AI.

Next: **Document 10 — AI Integration**.
