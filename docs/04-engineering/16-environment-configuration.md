# Document 16 — Environment Configuration Guide

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened configuration contract |

---

## 1. Environments

| Environment | Purpose | API URL | Data | AI |
|---|---|---|---|---|
| development | Local coding | local | local Postgres + pgvector | real keys or fakes |
| staging | Integration and UAT | staging host TBD | staging DB, synthetic users | live providers |
| production | Store users | production host TBD | production DB | live providers |

Localhost is a development convenience. Production must be a public HTTPS deployment. Cloud vendor TBD.

Separate credentials per environment. Never point a development app at the production database.

---

## 2. Configuration ownership

| Config | Flutter | API | Worker |
|---|---|---|---|
| Public API base URL | yes | n/a | n/a |
| Store product IDs | yes | yes | no |
| Google/Apple client IDs that are public | yes | yes | no |
| Database URL | no | yes | yes |
| JWT secrets and TTLs | no | yes | no |
| AI keys, model names, timeouts | no | yes | yes |
| R2 keys, bucket, endpoint, signed URL TTL | no | yes | yes |
| SMTP / email credentials | no | yes | yes |
| Push provider credentials | no | yes | yes |
| Preview TTL, job attempts, search limits | no | yes | yes |
| XP / level curve | no | yes | no |

Flutter `--dart-define` or equivalent may carry only public values.

---

## 3. Flutter public config

```text
API_BASE_URL
GOOGLE_CLIENT_ID
APPLE client identifiers required by the chosen SDK
BILLING_PRODUCT_ID_PREMIUM   # actual store SKU TBD at store setup
```

No other secrets.

---

## 4. Server configuration catalogue

Values marked TBD stay unset or explicitly TBD in committed examples. Code reads them from config. Code must not invent production numbers.

### 4.1 Process

| Variable | Notes |
|---|---|
| `NODE_ENV` | development / staging / production |
| `PORT` | API listen port |
| `PUBLIC_API_BASE_URL` | Used in emails and callbacks |

### 4.2 Database

| Variable | Notes |
|---|---|
| `DATABASE_URL` | Postgres with pgvector |

### 4.3 Auth

| Variable | Notes |
|---|---|
| `JWT_ACCESS_SECRET` | Required |
| `JWT_REFRESH_SECRET` | Not used: refresh tokens are random and stored hashed |
| `JWT_ACCESS_TTL` | Seconds; 900 in development, production TBD |
| `JWT_REFRESH_TTL` | Seconds; 30 days in development, production TBD |
| `EMAIL_CODE_TTL` | Seconds; 600 in development |
| `SOCIAL_LOGIN` | `mock` or `off`. `mock` is refused in staging and production |
| `AUTH_RATE_LIMIT_PER_MINUTE` | 10 in development |
| `PASSWORD_HASHER` | Argon2id (D-14a) |

### 4.4 Preview, media, search, jobs

| Variable | Notes |
|---|---|
| `PREVIEW_TTL` | Seconds; 24 hours in development, production TBD |
| `SIGNED_URL_TTL` | Seconds; 10 minutes in development, production TBD |
| `AUDIO_MAX_BYTES`, `PHOTO_MAX_BYTES`, `PHOTOS_PER_ENTRY` | 25 MB, 10 MB and 5 in development |
| `DATA_EXPORT_MEDIA_BYTES` | Largest total of photos and recordings in one data export; 200 MB in development |
| `STORAGE` | `local`, `database` or `r2` (D-58). Blank: `r2` when its settings are given, otherwise `local` in development and `database` when deployed. `local` is refused when deployed |
| `STORAGE_DIR` | Folder for `local` files in development |
| `SEARCH_MIN_SCORE` | Provisional 0.15 until measured on real samples |
| `AI_TIMEOUT_MS` | 30 000 in development |
| `TRUSTED_PROXIES` | How many proxies stand before the API; 0 when unset. Without it, everyone behind a proxy shares one request limit |
| `JOB_MAX_ATTEMPTS` | TBD. Development uses 3; required when deployed |
| `WEB_ORIGINS` | Website addresses that may call the API from a browser, separated by commas. Blank allows none, except localhost in development |
| `WORKER_IN_API` | `on` runs the background jobs inside the API, for a trial on one small server (D-59). Blank is `off`. Never together with a separate worker |
| `FREE_PREMIUM` | `on` gives every account Premium during a trial (D-60). Blank is `off`. Must be off before launch |
| `RATE_LIMIT_PER_MINUTE` | TBD. Per address. Development uses 300; required when deployed |
| `BOOK_WORDS_PER_PAGE`, `BIOGRAPHY_COMPLETE_DAYS` | Provisional 250 and 365 (D-48) |
| `XP_PER_ENTRY`, `XP_PER_LEVEL` | Provisional 20 and 100 (D-46) |

### 4.5 AI

| Variable | Notes |
|---|---|
| `GROQ_API_KEY` | Required; used for speech and text |
| `GROQ_SPEECH_MODEL` | `whisper-large-v3` (D-30) |
| `GROQ_LLM_MODEL` | `openai/gpt-oss-120b` (D-29) |
| `COHERE_API_KEY` | Required |
| `COHERE_EMBED_MODEL` | `embed-v4.0` |
| `COHERE_EMBED_DIMENSIONS` | `1536` |

### 4.6 R2

Needed only with `STORAGE=r2`. As soon as one is set, all of them except `R2_ACCOUNT_ID` are required.

| Variable | Notes |
|---|---|
| `R2_ACCOUNT_ID` | |
| `R2_ACCESS_KEY_ID` | |
| `R2_SECRET_ACCESS_KEY` | |
| `R2_BUCKET` | Private bucket |
| `R2_ENDPOINT` | |

### 4.7 Identity, mail, push, billing

| Variable | Notes |
|---|---|
| `GOOGLE_CLIENT_ID` | Server-side verify |
| `APPLE_CLIENT_ID` | |
| `APPLE_TEAM_ID` | |
| `APPLE_KEY_ID` | |
| `APPLE_PRIVATE_KEY` | Secret |
| `SMTP_HOST` `SMTP_PORT` `SMTP_USER` `SMTP_PASS` `SMTP_FROM` | Blank in development, which sends to the local test inbox |
| `BREVO_API_KEY` | Sends mail over HTTPS instead of SMTP, for hosts that block SMTP. Used once `SMTP_FROM` holds a verified sender; the other SMTP settings then stay blank |
| `FCM_SERVICE_ACCOUNT` | Secret. Firebase service account; without it no push is sent |
| `BILLING` | `mock` or `off`. `mock` is refused in staging and production |
| `PREMIUM_PRODUCT_ID` | The product name in both stores |
| `GOOGLE_PLAY_PACKAGE` / service credentials | Store verify |
| `APPLE_BILLING` credentials | Store verify |

### 4.8 Gamification

| Variable | Notes |
|---|---|
| `XP_SAVE_AWARD` | TBD |
| `LEVEL_CURVE` | TBD |

---

## 5. Example `.env.example`

```env
NODE_ENV=development
PORT=3000
PUBLIC_API_BASE_URL=http://localhost:3000

DATABASE_URL=postgres://beyond:beyond@localhost:5432/beyonddiary

JWT_ACCESS_SECRET=change-me
JWT_REFRESH_SECRET=change-me
JWT_ACCESS_TTL=TBD
EMAIL_CODE_TTL=600
SOCIAL_LOGIN=off
JWT_REFRESH_TTL=TBD
PREVIEW_TTL=TBD
SIGNED_URL_TTL=TBD

GROQ_API_KEY=
GROQ_MODEL=openai/gpt-oss-120b
GROQ_STT_MODEL=whisper-large-v3
COHERE_API_KEY=
COHERE_EMBED_MODEL=embed-v4.0
COHERE_EMBED_DIMENSIONS=1536

R2_ACCOUNT_ID=
R2_ACCESS_KEY_ID=
R2_SECRET_ACCESS_KEY=
R2_BUCKET=beyonddiary-media
R2_ENDPOINT=

SMTP_HOST=localhost
SMTP_PORT=1025
SMTP_USER=
SMTP_PASS=
SMTP_FROM=Beyond Diary <noreply@localhost>

GOOGLE_CLIENT_ID=
APPLE_CLIENT_ID=
APPLE_TEAM_ID=
APPLE_KEY_ID=

PUSH_PROVIDER=TBD
PUSH_CREDENTIALS=

SEARCH_DEFAULT_LIMIT=TBD
SEARCH_MAX_LIMIT=TBD
AI_TIMEOUT_MS=TBD
JOB_MAX_ATTEMPTS=TBD
RATE_LIMIT_PER_MINUTE=TBD
MEDIA_MAX_BYTES=TBD
XP_SAVE_AWARD=TBD
```

TBD values must remain clearly marked. Do not replace them with guessed production numbers.

---

## 6. Secret handling

- `.env` is gitignored
- Production secrets come from the host secret manager
- Rotate immediately on leak
- Separate keys per environment
- Docs and tickets must not contain live secrets
- CI uses secret stores, not committed files

---

## 7. Startup checks

In staging and production, API and worker refuse to start if required secrets are missing:

- `DATABASE_URL`
- JWT secrets
- R2 credentials
- Groq and Cohere keys
- Email credentials

Push may start degraded only if email reminders still send; device reminders cannot silently pretend to be configured when `PUSH_PROVIDER` is TBD. Until the provider is chosen, staging documents that push is unavailable.

Development may start with fake AI adapters.

---

## 8. Feature flags and TBD behaviour

If a TBD limit is not yet configured, the server must still enforce a conservative configured maximum rather than accepting unbounded input. The actual numbers remain TBD; unbounded production input is not allowed.

Launch languages: until the pack is named, English is the language shown on current screens. Do not ship invented language lists.

---

## 9. Mobile build flavours

| Flavour | API URL | Billing | Notes |
|---|---|---|---|
| dev | local or LAN | sandbox / none | developers |
| staging | staging HTTPS | store sandbox | UAT |
| production | production HTTPS | live stores | release |

Production mobile builds must not point at localhost.

Next: **Document 13 — Developer Handbook**.
