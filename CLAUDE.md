# Beyond Diary: working memory

@AGENTS.md

Start here for every task. This file replaces re-reading the whole codebase and every document.

## How to use this file

**Before a task**
1. Read this file, then run `git status` and `git log --oneline -5`. If they disagree with this file, trust git and the code, and correct this file.
2. Open only the files the task touches, using the map below. For documents, search for the requirement ID (`US-`, `TC-`, `D-`, `OD-`) and read that section. This replaces reading all of "Read before coding" in AGENTS.md each time.
3. Always read the code you are about to change. This file says where things are, not exactly what they contain.

**After each completed implementation, in the same commit**
1. Update Status, Map, Decisions, Lessons and Waiting for the owner, wherever they changed.
2. Update `SPRINT_BACKLOG.md`, `PROJECT_TRACKER.md`, `TESTING_REPORT.md` and `CHANGELOG.md` in `docs/08-project-management/`.
3. Keep this file under 150 lines. Replace old facts instead of adding a diary; history belongs in the changelog.
4. Record only what was really done and tested. Never put secrets or personal data here.

## Status

Updated: 31 December 2026. Branch: `feature/sprint-5-onboarding-home`. Nothing has been pushed.

| Sprint | Done | State |
|---|---|---|
| 0 Planning | 6/6 | Completed |
| 1 Project setup | 5/9 | Waiting for Android SDK and a push to GitHub |
| 2 Design system | 7/8 | Waiting for artwork (S2-06) |
| 3 Server and database | 7/7 | Completed |
| 4 Accounts | 6/8 | Completed except real Google and Apple sign-in, kept for the end (D-41) |
| 5 Onboarding, Home, Settings | 5/5 | Completed |
| 6 to 16 | 0 | Sprint 6 is **next**, after approval. Screens 4 to 16 are already drawn as views; see the map |

Last test run (Sprint 5): Flutter 379 passed, some comparing images; API 35 unit, 14 endpoint and 46 database passed (PostgreSQL 16). Never run: PostgreSQL 17, Docker, Android build, iOS, GitHub checks.

## Waiting for the owner

- Original high-resolution artwork and font name (OD-04). Until then the app uses pictures cut from the boards, as the owner asked
- App ID `com.beyonddiary.app` is kept as recommended; confirm before the first store release (OD-29)
- Right to use the board artwork in a release (D-42)
- Production SMTP, Google and Apple details, at the end
- Deadline and release target (OD-30)
- Playbook PDF stays untracked because it may be copyrighted
- Drive C: is full (see Lessons). Install the Android SDK on S: (`SETUP_GUIDE.md`)
- Permission to push

## Working agreement

- One sprint at a time: explain, build, test, fix, update documents, report, then ask before starting the next.
- Never push, delete the owner's files, change the stack or redesign a board screen without permission.
- Commit locally on the sprint's own `feature/sprint-N-name` branch.

## Map

| Path | Contents |
|---|---|
| `apps/mobile/lib/main.dart` | Start-up: checked settings, preferences, licences |
| `apps/mobile/lib/app/` | `app.dart`; `router.dart` holds all routes |
| `apps/mobile/lib/core/config/` | `PublicConfig`, from `--dart-define` |
| `apps/mobile/lib/core/design/` | Colours, tokens, theme, icons, `theme_controller.dart` |
| `apps/mobile/lib/core/design/components/` | Shared widgets; list in `UI_IMPLEMENTATION_GUIDE.md` section 5 |
| `apps/mobile/lib/core/design/app_art.dart` | Pictures cut from the boards, in `assets/art/` |
| `apps/mobile/lib/core/network/`, `core/storage/` | API client with single token refresh; secure token store |
| `apps/mobile/lib/features/auth/` | Sign up, log in, email code, password reset |
| `apps/mobile/lib/features/home/`, `profile/` | Home and Profile, from `GET /v1/me` |
| `apps/mobile/lib/features/onboarding/`, `settings/` | First start; preferences, pickers, reminder, privacy, help, about |
| `apps/mobile/lib/features/{capture,journal,book,progress,insights}/*_views.dart` | Board screens 4 to 16, drawn only; data comes as parameters. Connect them in their sprint |
| `apps/mobile/lib/features/shell/` | Bottom bar; "not built yet" page |
| `apps/mobile/lib/features/gallery/` | Development-only gallery and sample data |
| `apps/mobile/lib/l10n/app_en.arb` | All interface text. The Dart files beside it are generated |
| `apps/mobile/test/support/harness.dart` | `pumpApp`, `pumpThemed`, `setScreen` |
| `apps/api/src/main.ts`, `worker.ts` | API and worker entry points; shared start-up in `run.ts` |
| `apps/api/src/config/env.ts` | Environment validation |
| `apps/api/migrations/` | Numbered SQL; never edit an applied file |
| `apps/api/src/database/` | Connection, migration runner, generated table types |
| `apps/api/src/common/` | `AppError`, error filter, request log, validation, `describeError` |
| `apps/api/src/modules/auth/`, `users/` | Accounts, sessions, email codes; `/v1/me` |
| `apps/api/src/modules/jobs/` | `JobQueue.enqueue(trx, job)`, runner, handler interface |
| `apps/api/src/modules/` | Also `health` (`/health`, `/ready`) and `heartbeat` |
| `apps/api/src/adapters/ports.ts` | Interfaces for outside services; fakes in `test/support/fake-adapters.ts` |
| `apps/api/test/support/` | `createTestApp`, `createTestDatabase`, `expectOwnerOnly` |
| `infra/start-app.cmd`, `stop-app.cmd` | Low-memory way to open the app in a browser; logs in `S:/dev/logs` |
| `infra/dev.ps1` | Database, Mailpit, API and worker for development |
| `infra/docker-compose.yml` | Docker version of the database and Mailpit; untested |
| `docs/`, folders 00 to 07 | Approved requirements and design |
| `docs/08-project-management/` | Plan, backlog, tracker, database and API design, UI guide, tests |
| `docs/09-source-materials/` | Boards and academic files |

## Decisions

Approved decisions: `docs/00-inception/03-open-decisions.md`. Open ones: `docs/08-project-management/OPEN_DECISIONS.md`. Those most often needed:

- Riverpod, go_router and dio in Flutter; Kysely with numbered SQL migrations; pg-boss; Argon2id
- Android first; iOS needs a Mac
- Jobs are added inside the transaction that needs them; exact vector search, no HNSW yet
- Figtree font and Material icons, with no extra icon package
- Codes are sent by email. Mailpit (http://localhost:8025) receives them until production SMTP exists
- Google and Apple use mock accounts until the end of the project
- In a wide browser the app is shown in a phone frame (`phone_frame.dart`)
- Board 2 is the main design. Themes are `light` (default), `dark` and `cartoon`; `NightScope` marks the parts that stay navy in Light (D-43). Raw colours only in `app_colors.dart`, enforced by a test
- Preferences are saved on the server; a choice shows only after it is saved (D-44)
- Onboarding shows once per phone installation, but at every website visit until signed in (D-45)
- New screens reuse the shared components and meet the ten Playbook points (UI guide section 7)

## Commands

```bash
# apps/mobile
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test                                # CI adds --exclude-tags golden
flutter test --update-goldens --tags golden # only after checking the new look
flutter gen-l10n                            # after editing app_en.arb

# apps/api
npm run format:check && npm run lint && npm run typecheck
npm test && npm run test:api && npm run build
npm run db:migrate
npm run db:types                            # after a new migration
npm run test:db                             # needs DATABASE_URL

# database on this computer (port 5433)
S:/dev/pg/Library/bin/pg_ctl -D S:/dev/pg-data -l S:/dev/pg-data/server.log start
```

## Lessons

- Drive C: has almost no free space. Before npm, Flutter or tests, set `TMP`, `TEMP`, `npm_config_cache` and `npm_config_logs_dir` to folders in `S:/dev`.
- Never log `error.message`: it can quote diary text. Use `describeError`. Text in an `AppError` is shown to users.
- Validate with `@Body({ schema })` and a Zod schema; no DTO classes are needed.
- Every method that reads private rows takes `userId` first and gets an `expectOwnerOnly` test.
- Job handlers write through `writeForActiveUser`, and must be safe to run twice.
- `date` columns are `YYYY-MM-DD` text, not `Date` objects.

- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`. Material is a separate package in this Flutter version.
- The API uses ES modules: local imports end in `.js`.
- `nest-cli.json` keeps `deleteOutDir` off, because the API and worker watch modes share `dist`.
- In a bottom bar, `Center` and `Column` fill the screen unless given `heightFactor: 1` or `MainAxisSize.min`.
- Flutter's contrast check can misread thin small text. Use `titleSmall` or `titleMedium`; the palette test has the exact values.
- Memory is short: never run a Flutter build and the database tests together. PostgreSQL crashed once from this.
- The preview at `S:/dev/beyond-diary-web-preview` is a copy. After app changes, copy `lib`, `assets`, `pubspec.*` and `l10n.yaml` there and run `flutter build web --profile --no-wasm-dry-run --dart-define=API_BASE_URL=http://localhost:3000`.
- In PowerShell 5, `Start-Process -Wait` also waits for child processes, so never use it to start a server.
- Do not pipe the output of `dev.ps1 -Light`; the hidden servers keep the pipe open.
- Headless Chrome may not start here; Edge does. Drive it from Node through `--remote-debugging-port`.
- Android builds fail on this computer until the Android SDK is installed.
