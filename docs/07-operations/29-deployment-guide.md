# Document 29 — Deployment Guide

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Cloud vendor | TBD |
| Status | Deepened vendor-neutral production procedure |

Localhost is a development environment. Production is a public HTTPS deployment serving store-installed Android and iOS apps.

---

## 1. What gets deployed

| Artefact | Destination |
|---|---|
| Flutter Android build | Google Play |
| Flutter iOS build | App Store |
| API container | Cloud host TBD |
| Worker container | Cloud host TBD |
| Migrations | Production Postgres |
| Config/secrets | Host secret manager |
| R2 bucket | Cloudflare, private. Not needed for the trial: files are then kept in the database (D-58) |
| DNS + TLS | Public API hostname TBD |

---

## 2. Required production topology

```text
Play / App Store
    -> Flutter apps
        -> HTTPS API replicas
            -> PostgreSQL primary + backups
            -> R2
        -> Worker replicas
            -> same DB, R2, mail, push, AI
```

Constraints:

- API and worker scale independently. A trial may run both in one process with `WORKER_IN_API=on` (D-59)
- No sticky sessions
- Migrations run before the new API version receives traffic
- Secrets injected at runtime
- Separate development, staging, production

---

## 3. Prerequisites

- Production Postgres with `pgcrypto`, `citext`, `vector`
- Private R2 bucket and keys, or no R2 settings at all to keep files in the database (D-58)
- AI keys for Whisper, Groq, Cohere
- Domain + TLS
- Store listings, Sign in with Apple, Google Sign-In, billing products
- Email domain and SMTP
- Push provider TBD
- Privacy disclosure copy
- Backup enabled
- Monitoring enabled

---

## 3a. Files

| File | Use |
|---|---|
| `apps/api/Dockerfile` | One image for API, worker and migrations; the command decides |
| `infra/docker-compose.production.yml` | Host-neutral example: migrations first, then API and worker |
| `.env.example` | Every setting, explained |
| `infra/backup.sh`, `infra/restore.sh` | Doc 30 |

GitHub's checks will build the image. It has **not** been built yet: Docker is not installed on the project computer and nothing has been pushed.

- Set `TRUSTED_PROXIES` to the number of proxies before the API, usually 1.
- Moving from the database to R2 later: copy every row of `stored_files` to the bucket under the same key, then set the R2 settings. There is no script for this yet.
- For a website build, the R2 bucket needs CORS rules that allow GET and PUT from the site's address.
- Staging and production refuse to start with test sign-in, test purchases or missing secrets.

---

## 4. Environment promotion

```text
development -> staging -> production
```

Staging must use HTTPS and production-like topology. UAT runs on staging builds, not on a developer laptop pretending to be production.

---

## 5. Database release

1. Create database
2. Enable extensions
3. Run numbered migrations
4. No HNSW index is needed (D-37)
5. Badges arrive with migration 0005
6. Enable automated backups
7. Verify restore drill has been done at least once before launch

Do not edit applied migrations.

---

## 6. API and worker release

1. Build containers from `apps/api`
2. Inject secrets; confirm startup checks
3. Run migrations as a release step
4. Deploy API
5. Check `GET /health` and `GET /ready`
6. Deploy worker
7. Check that `GET /health/jobs` stays 200
8. Run smoke tests

If migrations are not backward compatible, use a documented expand/contract plan. Rollback keeps the previous API/worker image.

---

## 7. Mobile release

1. Set production API URL
2. Configure Google/Apple sign-in
3. Configure billing products
4. Upload internal testing builds
5. Run UAT on Android and iOS
6. Submit to stores with staged rollout if available
7. Halt rollout if S1 appears

Production mobile builds must not point at localhost.

---

## 8. Secrets and config at deploy

Required: DB, JWT, R2, AI keys, mail, identity, billing. Push when chosen. TBD TTLs and limits must be set by the team before production traffic. Do not ship guessed values silently.

---

## 9. Smoke tests

| Check | Expect |
|---|---|
| Health/ready | 200 |
| Register/login | Session |
| Text preview | Preview, no journal row |
| Save | 201, journal visible |
| Search | Owner hit |
| Book open | Free read |
| Free export | `PREMIUM_REQUIRED` |
| Logs | No diary text |

---

## 10. Rollback

| Layer | Action |
|---|---|
| API/worker | Redeploy previous image |
| Migration | Down plan or compatible expand; never ad-hoc production SQL without record |
| Mobile | Halt staged rollout; previous store build remains |
| Config | Restore previous secret/config version |

---

## 11. Store-specific notes

- Android: Play Billing, notification permission, signing keys in a secret store
- iOS: Sign in with Apple, StoreKit, microphone and notification usage strings
- Both: privacy nutrition labels / data safety forms must mention AI processing and account deletion

Product IDs TBD at store setup.

---

## 12. Launch checklist

- [ ] Vendor and region chosen
- [ ] TLS valid
- [ ] Backups on
- [ ] Monitoring on
- [ ] UAT signed
- [ ] Security blockers passed
- [ ] Push provider configured or launch explicitly delayed for device reminders
- [ ] Legal/privacy copy reviewed
- [ ] Incident owner named

Next: **Document 30 — Backup and Recovery**.
