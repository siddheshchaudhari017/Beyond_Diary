# Document 14 — Repository and Folder Structure

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened target structure for the monorepo |

The repository currently contains documentation and source materials. Application code is added in this structure. Do not invent a second architecture.

---

## 1. Repository root

```text
beyonddiary/
  AGENTS.md
  README.md
  .env.example
  .gitignore
  docs/
  apps/
    mobile/
    api/
  infra/
    docker-compose.yml
    docker/
  .github/ or equivalent CI config
```

`.env` is gitignored. Real secrets never enter git.

---

## 2. Flutter app

```text
apps/mobile/
  pubspec.yaml
  analysis_options.yaml
  lib/
    main.dart
    app/
      app.dart
      router.dart
      theme.dart
      bootstrap.dart
    core/
      network/
        api_client.dart
        auth_interceptor.dart
      errors/
      storage/
        secure_token_store.dart
      config/
        public_config.dart
    features/
      onboarding/
      auth/
      home/
      capture/
      journal/
      search/
      insights/
      biography/
      gamification/
      settings/
      profile/
      premium/
      magical/
    platform/
      audio/
      notifications/
      billing/
      share/
      files/
      permissions/
  test/
  integration_test/
  android/
  ios/
```

Each feature:

```text
features/<name>/
  presentation/     screens, widgets
  application/      controllers / notifiers
  domain/           models, use-case types
  data/             DTOs, repository implementations
```

State-management library remains TBD. Layering is mandatory regardless of library.

---

## 3. NestJS API and worker

```text
apps/api/
  package.json
  nest-cli.json
  tsconfig.json
  src/
    main.ts                 API process
    worker.ts               worker process
    app.module.ts
    worker.module.ts
    config/
    common/
      guards/
      filters/
      interceptors/         request ID, logging
      dto/
      errors/
    modules/
      auth/
      users/
      media/
      entries/
      memories/
      search/
      ai/
      insights/
      biography/
      gamification/
      reminders/
      billing/
      export/
      magical/
      jobs/
      health/
    adapters/
      whisper/
      groq/
      cohere/
      r2/
      mail/
      push/
      billing/
      identity/             Google/Apple token verify
  test/
  migrations/
```

Each module:

```text
modules/<name>/
  <name>.module.ts
  <name>.controller.ts      API only; worker may omit HTTP
  <name>.service.ts
  <name>.repository.ts
  dto/
```

`main.ts` and `worker.ts` share modules and adapters. They do not share an in-memory session store.

---

## 4. Infra

```text
infra/
  docker-compose.yml        local Postgres + pgvector, optional Mailpit, optional S3-compatible stub
  docker/
    api.Dockerfile
    worker.Dockerfile
```

Local S3-compatible stubs are development aids. Production files use Cloudflare R2.

---

## 5. Ownership rules

| Path | Allowed contents | Forbidden |
|---|---|---|
| `apps/mobile` | Flutter UI, public config, platform SDKs for mic/push/billing/share | AI keys, R2 secrets, JWT signing secrets |
| `apps/api/src/modules` | Domain use cases | Provider SDK calls, except through adapters |
| `apps/api/src/adapters` | Provider-specific code | Product rules such as streak or Premium |
| `apps/api/migrations` | Numbered SQL | Edited applied migrations |
| `docs` | Markdown contracts | Secrets |
| `infra` | Local and container definitions | Production credentials |

---

## 6. Navigation mapping

Flutter routes follow the approved boards:

| Route intent | Screen |
|---|---|
| Onboarding | 1 |
| Sign up / login | 2 and login |
| Home | 3 |
| Add entry / prompts | 4 |
| Voice recording | 5 |
| Preview | 6 |
| Journal | 7 |
| Calendar | 8 |
| Milestones | 9 |
| Insights | 10 |
| Book | 11 |
| Chapter | 12 |
| Streaks | 13 |
| Achievements | 14 |
| Mood | 15 |
| Mentor | 16 |
| Settings | 17 |
| Profile | 18 |

Bottom navigation: Home, Journal, Add, Book, Profile. Extra features open from Home or Book.

---

## 7. Test layout

| Path | Purpose |
|---|---|
| `apps/mobile/test` | Unit and widget tests |
| `apps/mobile/integration_test` | Device/integration journeys |
| `apps/api/test` | Unit, API, and DB tests with fakes |
| `apps/api/migrations` | Schema under test |

CI must be able to run API tests with fake AI adapters and a test Postgres.

---

## 8. Forbidden structures

- Secrets in `apps/mobile`
- SQL in controllers
- Provider SDKs imported from Flutter
- A shared `utils` dumping ground for domain rules
- A second mobile client in this release
- LifeStory branding or prototype demo tools

---

## 9. Build order

Platform skeleton -> auth -> settings -> media -> capture/preview -> save/memories -> gamification -> search -> biography -> reminders -> insights -> premium/export -> magical features.

This matches Document 04 and `AGENTS.md`.

Next: **Document 15 — Coding Standards**.
