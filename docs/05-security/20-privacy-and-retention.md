# Document 20 — Data Privacy and Retention Policy

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened privacy baseline |
| Legal copy | Final user-facing legal text TBD with guide/counsel review |

---

## 1. Purpose

Beyond Diary stores a person's life record. Privacy is a product requirement. This policy tells engineering what may be collected, why, where it lives, who processes it, and how users export or delete it.

---

## 2. Data classification

| Class | Examples | Handling |
|---|---|---|
| Public | Store listing, product name | May be public |
| Account | Email, display name, photo | Owner + necessary processors |
| Secret | Password hash, refresh hash, API keys | Never returned to clients except one-time tokens |
| Life record | Raw/refined text, audio, photos, chapters, mentor context | Owner only |
| Derived private | Embeddings, insights, jobs | Owner only |
| Billing | Store transaction ids, entitlement | Owner + store verification |
| Operational | Request id, error codes, latencies | Restricted logs, no diary text |

---

## 3. Data inventory

| Category | Examples | Store |
|---|---|---|
| Account | email, name, timezone, photo key | Postgres + R2 |
| Auth | password hash, identities, sessions | Postgres |
| Preferences | language, theme, reminder settings | Postgres |
| Preview | temporary raw/refined/extraction | Postgres `preview_sessions` |
| Diary | raw/refined text, mood, audio, photos | Postgres + R2 |
| Derived | memories, embeddings, chapters, insights | Postgres |
| Engagement | streak, badges, reminders, device tokens | Postgres |
| Letters | future letter body | Postgres |
| Billing | store, product, status, expiry, transaction id | Postgres |
| Exports | PDF and data-export object keys | Postgres + R2 |
| Support logs | request id, route, status, latency | Log system |

The database stores object keys, not public permanent URLs.

---

## 4. Purposes

Provide the diary, search, biography, reminders, Premium export, security, and abuse prevention.

Data is not sold. Data is not used to build a public social graph. Share Your Story uses the OS share sheet with user-selected highlights.

---

## 5. Minimum necessary processing

| Processor | Payload | Must not receive |
|---|---|---|
| Whisper | Current audio + language hint | Other memories, tokens |
| Groq extraction | Current raw entry | Email, unrelated memories |
| Groq generation/mentor | Retrieved owner snippets + task | Other users' data, secrets |
| Cohere | Document or query text | Tokens, email |
| R2 | Object bytes | n/a |
| Email | Reminder or account message | Full diary dump |
| Push | Reminder notification | Full diary dump |
| Google/Apple identity | ID token verify | Diary |
| Stores | Receipt verify | Diary |

Vendor retention terms must be reviewed before production launch. Disclosure to users is required because voice and text may leave Beyond Diary infrastructure.

---

## 6. User rights

| Right | Product path |
|---|---|
| Access | In-app journal, book, search, settings |
| Correct | Edit refined entry fields and chapters |
| Export personal data | Settings data export, not Premium-gated |
| Delete | Settings, confirmation required |
| Reminder control | Channel flags, time, notification permission |
| Local biography file | Premium only |

Raw text remains available to the owner for faithfulness. Editing refined text does not erase raw text.

---

## 7. Consent and disclosure

Onboarding, privacy settings, and store listings must state that:

- Voice and text may be processed by AI providers
- Media is stored privately in cloud object storage
- Reminders may be sent by notification and email
- Local biography export requires Premium

Final legal copy TBD with guide/counsel review. Engineering must not ship a production store listing that omits AI processing.

---

## 8. Retention

| Data | Retention |
|---|---|
| Active account life records | While the account is active |
| Preview sessions | Until consumed or expiry; TTL TBD |
| Deleted account access | Immediate revocation |
| Deleted account physical deletion | Schedule TBD |
| Backups | TBD |
| Logs | TBD |
| Billing records | Retain as required for store disputes; exact period TBD |
| Device tokens | Until logout, deletion, or token invalidation |

Do not invent retention days in code comments as if approved.

---

## 9. Deletion behaviour

1. Require `{ "confirm": true }`
2. Mark `status=deleted`, set `deleted_at`
3. Revoke all sessions
4. Enqueue `delete_account`
5. Delete device tokens
6. Delete or schedule deletion of DB rows
7. Delete R2 prefix `users/{userId}/`
8. Subsequent tokens and logins fail closed

Backups may retain residual copies until backup expiry. Backup retention TBD. Deletion must still remove live data.

---

## 10. Export distinction

| Export | Gate | Contents |
|---|---|---|
| Personal data export | Free, authenticated | Account, preferences, entries, memories, chapters, letters, and other owner records needed for portability |
| Biography PDF local save / print | Premium | Rendered book |

Data export files are private R2 objects with signed download for the owner.

---

## 11. International transfer

AI, R2, email, and store processors may operate outside India. Vendor regions TBD with deployment. This must be disclosed in final legal copy.

---

## 12. Children

The product is not designed as a children's service. Age gating, if required by stores, TBD. Do not market the app as a children's diary.

---

## 13. Employee / team access

There is no admin console in this release. Team access to production data, if ever required for an incident, must be restricted, logged, and approved. Do not copy production diaries into local machines for debugging.

---

## 14. Development data

Development and staging use synthetic diaries. Production dumps are forbidden in student laptops and shared drives.

---

## 15. Privacy tests

- Data export works for a Free user
- Another user cannot download the export object
- After deletion, login fails
- Logs from a capture flow contain no diary text
- Preview rows are not returned by journal APIs

Next: **Document 21 — Threat Model**.
