# Document 19 — Security Design Document

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened implementation security design |
| Depends on | SRS, HLD, API, LLD |

---

## 1. Security goals

- Only the owner can access diary data, media, search hits, chapters, and magical outputs
- Secrets stay off the Flutter binary
- Media is private by default
- Premium cannot be bypassed by editing the app
- Logs and tickets do not leak life records
- Deleted accounts fail closed immediately
- AI processing does not become an unscoped data channel

There is no admin user class in this release.

---

## 2. Trust boundaries

| Boundary | Rule |
|---|---|
| Device ↔ API | TLS in staging/production; bearer access token on private routes |
| Device ↔ R2 | Only short-lived signed URLs issued after authz |
| API ↔ AI | Server-side keys; minimum necessary payload |
| API ↔ stores | Receipt verification on server |
| API ↔ Google/Apple identity | ID token verified server-side |
| Worker ↔ DB | Jobs carry `user_id` and re-check active status |
| Logs | Redacted |
| Flutter binary | Untrusted |

Premium, ownership, and provider keys are never enforced only in the UI.

---

## 3. Authentication

| Control | Design |
|---|---|
| Password storage | Argon2id (D-14a) |
| Password policy | TBD; reject empty/weak according to configured policy once set |
| Social login | Verify Google/Apple ID tokens server-side; bind `provider_subject` |
| Access token | Short-lived JWT; TTL TBD; `sub` = user id, `sid` = sign-in. Every request checks that the sign-in and the user are still active |
| Refresh token | Opaque, hashed at rest, rotated on use |
| Refresh reuse | Reuse of a revoked refresh token revokes the session family |
| Device storage | Flutter secure storage only |
| Email codes | 6 digits, 10 minutes, one use, 5 tries, one per minute and 5 per hour. Stored as a keyed hash |
| Logout | Revoke current refresh session; clear local tokens |
| Deleted user | All auth fails closed |
| Transport | Tokens never in query strings |

Public routes: register, login, google, apple, refresh, forgot-password, reset-password, health, ready.

Brute-force protection uses rate limits on auth endpoints. Numeric limits TBD.

### 3.1 Session rules

1. Access token expiry triggers one client refresh attempt.
2. Failed refresh clears local session and routes to login.
3. Logout on one device revokes that refresh session. A later "logout all" may revoke all sessions for the user.
4. A password reset revokes every session of the user (D-38). Changing a password while signed in is not a current story.

### 3.2 Social account linking

If a Google/Apple subject is new, create the user. If it exists, issue a session. If the email already belongs to another account, refuse with `CONFLICT` and ask the user to sign in the way they did before (D-39). Accounts are never joined by email alone, because that could open one person's diary to another.

---

## 4. Authorization

```text
userId = token.sub
resource = SELECT ... FROM table WHERE id = :id AND user_id = :userId
if no row: NOT_FOUND
```

Rules:

- List endpoints never accept a client-supplied user id
- Search SQL includes `memory_embeddings.user_id = $1`
- Media sign-download checks `media.user_id`
- Preview consume checks preview owner
- Job status is owner-readable only
- Magical reads and writes are owner-scoped
- Mentions of another user's UUID return `NOT_FOUND`

There is no shareable public diary URL in v1.

---

## 5. Transport and headers

- HTTPS only in staging and production
- HSTS at the edge once the host exists
- Standard security headers on API responses
- CORS restricted if a future web client appears; native apps are not a reason to leave a wildcard production CORS policy unreviewed
- Certificate pinning optional later; TLS required now

---

## 6. Input validation

- DTO validation for all writes
- UUID path params
- Content-type and size allowlist once media limits TBD are set; until then the server still rejects obviously invalid types and unbounded sizes using configured maxima
- AI JSON schema validation
- Prompt injection treated as untrusted user data
- Pagination `limit` bounded by configured maximum

---

## 7. API security

- Auth guard on private routes
- Request IDs for audit
- Rate limit auth, preview, search, mentor; values TBD
- Idempotent save via preview consume
- Idempotent billing verify via unique store transaction id
- Ready/health endpoints do not leak secrets or user data

---

## 8. File security

- Private R2 bucket; block public access
- Object keys: `users/{userId}/{purpose}/{uuid}`
- Keys are unguessable and owner-bound; unguessability is not a substitute for authz
- Signed upload bound to content type
- Confirm after upload by HEAD and owner check
- Signed download after owner check
- TTL TBD
- Voice preview requires `ready` media owned by the caller
- Account deletion removes the `users/{userId}/` prefix

---

## 9. Mobile security

- Tokens in platform secure storage
- Local drafts may contain diary text; they stay on device and are cleared after save
- Local Premium PDF exists only after successful authorised download
- Screenshots cannot be fully prevented; do not claim otherwise
- Jailbreak/root detection not required for v1
- Backup of app data by the OS is a residual risk; tokens should not be stored in plain backups if the platform allows exclusion
- Deep links for reminders must not include tokens or diary text

---

## 10. Billing security

```text
app purchase/restore
API verify receipt with Google or Apple
upsert subscription by store + original_transaction_id
export/print re-reads entitlement at request time
inactive => PREMIUM_REQUIRED
```

Client-reported `accountType=premium` is display-only. The server is authoritative.

---

## 11. Secrets

Stored in server environment or secret manager. Rotatable. Separate per environment. Never in git, Flutter, screenshots, or tickets.

Required production secrets: DB, JWT, R2, AI keys, mail, identity verify, billing verify, push when chosen.

---

## 12. Logging and audit

Audit without diary content:

- Login success/failure
- Logout
- Refresh reuse detection
- Export requested
- Entitlement change
- Account deletion
- Repeated authz failures
- Job failures by type and request/job id

Forbidden in logs: passwords, tokens, raw/refined text, audio, receipts, signed URLs.

---

## 13. Abuse controls

| Abuse | Control |
|---|---|
| Credential stuffing | Rate limit, generic login error |
| UUID enumeration | NOT_FOUND |
| Preview spam / AI cost | Rate limit TBD, auth required |
| Upload of huge objects | Configured max, TBD number |
| Export scraping | Auth + Premium + signed URL TTL |

---

## 14. Deletion and jobs

```text
mark deleted
revoke sessions
enqueue delete_account
worker skips generation writes for deleted users
worker deletes R2 prefix and owned rows according to privacy policy
```

A race where a job started before deletion must still re-check status before write.

---

## 15. Residual risks

- Third-party AI processing and vendor retention
- Unlocked stolen device
- User-initiated share
- OS screenshots
- Compromised store account

Mitigations: disclosure, OS lock, explicit share sheet, server entitlement, redacted logs.

---

## 16. Security test mapping

| Control | Tests |
|---|---|
| Owner read | TC-30, API-18, T2 |
| Search scope | TC-14, API-20, SE-T1, T10 |
| Private media | API-23, T3 |
| Premium | TC-20, API-27, T6 |
| Preview not saved | TC-05, API-09 |
| Deleted user | TC-23, API-31 |

T2, T3, T6, and T10 are release blockers.

Next: **Document 20 — Privacy and Retention**.
