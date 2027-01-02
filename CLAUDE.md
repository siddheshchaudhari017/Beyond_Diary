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

Updated: 1 January 2027. Branch: `feature/sprint-9-search` (holds Sprints 9 to 16). Pushed to `main` of the owner's repository (remote `siddhesh`); `origin` is untouched.

81 of 105 tasks are done. The rest needs accounts, keys, phones, a host or approvals; see `PROJECT_TRACKER.md`.

| Sprint | Done | Open |
|---|---|---|
| 0, 3, 5, 8, 10, 14 | All | |
| 1 Setup, 2 Design | 5/9, 7/8 | Android SDK, push to GitHub, artwork |
| 4 Accounts | 6/8 | Real Google and Apple (D-41) |
| 6, 7, 9 Capture, AI, Search | 6/7, 7/8, 5/6 | Trying real Groq and Cohere |
| 11 Reminders | 2/4 | Firebase and the app side of push |
| 12 Insights, Mentor | 3/4 | Approved crisis wording |
| 13 Premium | 4/6 | Real store receipts, renewals, refunds: not built |
| 15 Quality, 16 Deployment | 1/5, 0/5 | Phones, targets, people, a host |

Last test run: Flutter 536 passed; API 111 unit, 18 endpoint and 118 database passed (PostgreSQL 16). Real Groq heard one English recording and refined two entries (1 January 2027). Never run: Cohere, R2, Brevo mail, push, stores; iOS. The first Android build runs on a phone. On GitHub the server checks pass; 4 app tests fail on Linux only, not yet explained.

## Waiting for the owner

- Original high-resolution artwork and font name (OD-04). Until then the app uses pictures cut from the boards, as the owner asked
- App ID `com.beyonddiary.app` is kept as recommended; confirm before the first store release (OD-29)
- Right to use the board artwork in a release (D-42)
- Cohere key, needed by a deployed server (set up on Render); R2 only when the trial outgrows the database
- Google, Apple and Firebase details, store accounts and product ID, a host
- Approval of the crisis wording (D-26) and of provisional values (D-46, D-48)
- Deadline and release target (OD-30)
- Playbook PDF stays untracked because it may be copyrighted
- Drive C: is full (see Lessons). Install the Android SDK on S: (`SETUP_GUIDE.md`)

## Working agreement

- Build, test, fix, update documents, report. The owner approved working through all sprints without asking in between.
- Never push, delete the owner's files, change the stack or redesign a board screen without permission.
- Commit locally on the sprint's own `feature/sprint-N-name` branch.

## Map

| Path | Contents |
|---|---|
| `apps/mobile/lib/main.dart` | Start-up: checked settings, preferences, licences |
| `apps/mobile/lib/app/` | `app.dart`; `router.dart` holds all routes |
| `apps/mobile/lib/core/design/` | Colours, tokens, theme, icons, `theme_controller.dart` |
| `apps/mobile/lib/core/design/components/` | Shared widgets; list in `UI_IMPLEMENTATION_GUIDE.md` section 5 |
| `apps/mobile/lib/core/design/app_art.dart` | Pictures cut from the boards, in `assets/art/` |
| `apps/mobile/lib/core/network/`, `core/storage/` | API client that renews an ended token once, before sending; secure token store |
| `apps/mobile/lib/features/auth/` | Sign up, log in, email code, password reset |
| `apps/mobile/lib/features/home/`, `profile/` | Home and Profile, from `GET /v1/me`; what the character does on Home: `motivation.dart`, server `insights/motivation*.ts` |
| `apps/mobile/lib/features/onboarding/`, `settings/` | First start; preferences, pickers, reminder, privacy, help, about |
| `apps/mobile/lib/features/{capture,journal,progress}/` | Recording, preview, saving; journal, calendar, milestones; streak and badges. `*_views.dart` only draw |
| `journal/journey_{view,road}.dart`, `progress/living_flame.dart`, `premium/{premium_card,story_book}.dart` | In `features/`: the Journey road (D-54), fire, golden Premium card, moving book (D-55) |
| `apps/mobile/lib/features/avatar/` | Avatar: `userAvatarProvider` is the only source, `UserAvatar` and `MoodFace` show it, `avatar_pose.dart` and `avatar_painter.dart` move and draw it (D-57); its page, first-time setup (D-56). The robot is `insights/living_robot.dart` |
| `apps/mobile/lib/features/book/` | Reader: `page_curl.dart`, `paginator.dart`, `reader.dart`; exact pages in `page_count.dart`; data in `book.dart` |
| `apps/mobile/lib/features/{search,insights,premium,magical}/` | Search; insights, mood, mentor; Premium, PDF, data export; time machine, letters, movie, podcast |
| `apps/mobile/lib/core/device/` | Microphone, photos, files, share sheet, reading voice; fakes in `test/support/fake_device.dart` |
| `apps/mobile/lib/features/gallery/` | Development-only gallery and sample data |
| `apps/mobile/lib/l10n/app_en.arb` | All interface text. The Dart files beside it are generated |
| `apps/api/src/main.ts`, `worker.ts` | API and worker entry points; shared start-up in `run.ts` |
| `apps/api/migrations/` | Numbered SQL; never edit an applied file |
| `apps/api/src/database/` | Connection, migration runner, generated table types |
| `apps/api/src/common/` | `AppError`, error filter, request log, validation, `describeError` |
| `apps/api/src/modules/auth/`, `users/` | Accounts, sessions, email codes; `/v1/me` |
| `apps/api/src/modules/jobs/` | `JobQueue.enqueue(trx, job)`, runner, handler interface |
| `apps/api/src/modules/` | One folder per feature. Also `health` (`/health`, `/health/jobs`, `/ready`) and `heartbeat` |
| `apps/api/src/adapters/ports.ts` | Interfaces for outside services; fakes in `test/support/fake-adapters.ts` |
| `test/support/` in both apps | `pumpApp`, `pumpThemed`, `setScreen`; `createTestApp`, `createTestDatabase`, `expectOwnerOnly` |
| `infra/start-app.cmd`, `stop-app.cmd` | Low-memory way to open the app in a browser; logs in `S:/dev/logs` |
| `infra/dev.ps1` | Database, Mailpit, API and worker for development |
| `apps/api/src/modules/exports/book-pdf.ts`, `apps/api/assets/cover/make-cover.mjs` | The PDF book; the script draws its covers and the app's `pdf_cover.jpg` |
| `apps/api/src/dev/` | Demo diary for `npm run seed` |
| `apps/api/Dockerfile`, `infra/docker-compose.production.yml`, `infra/backup.sh`, `restore.sh` | Deployment, untested; backup, tested locally |
| `docs/`, folders 00 to 07 | Approved requirements and design |
| `docs/08-project-management/` | Plan, backlog, tracker, database and API design, UI guide, tests |

## Decisions

Approved decisions: `docs/00-inception/03-open-decisions.md`. Open ones: `docs/08-project-management/OPEN_DECISIONS.md`. Those most often needed:

- Riverpod, go_router and dio in Flutter; Kysely with numbered SQL migrations; pg-boss; Argon2id
- Jobs are added inside the transaction that needs them; exact vector search, no HNSW yet
- Codes are sent by email. Mailpit (http://localhost:8025) receives them until `SMTP_FROM` is set; then Brevo sends over HTTPS (`BREVO_API_KEY`)
- Trial server: https://beyond-diary.onrender.com with Neon. It needs `WORKER_IN_API=on` (D-59), `FREE_PREMIUM=on` for the PDF (D-60, off before launch) and the exact `PUBLIC_API_BASE_URL`, or uploads fail. The website is on Vercel (`apps/mobile/web`); its address must be in `WEB_ORIGINS` on Render
- Files: `STORAGE` is `local` here, `database` on a deployed server without R2, `r2` when its settings are given. `ServerStorage` signs the links of the first two (D-58)
- Google and Apple use mock accounts until the end of the project. In a wide browser the app is shown in a phone frame (`phone_frame.dart`)
- Themes: `cartoon` (default, D-47), `light` (board 2) and `dark`. `NightScope` marks the parts that stay navy in Light. Raw colours only in `app_colors.dart`, enforced by a test
- Preferences are saved on the server; a choice shows only after it is saved (D-44)
- The Journal tab is called Journey and is a road; `TimelineView` is its fallback list (D-54)
- A new account goes through avatar and preferences first; `AppShell` sends it there until `setupDone`. Avatar items and what is Premium: `users/avatar-catalogue.ts` on the server; each new code needs a drawing (D-56)
- Onboarding shows once per phone installation, but on the website at every visit until signed in and after logging out (D-45)
- New screens reuse the shared components and meet the ten Playbook points (UI guide section 7)

## Commands

```bash
# apps/mobile
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test -j 1                           # more at once runs out of memory; CI adds --exclude-tags golden
flutter test --update-goldens --tags golden # only after checking the new look
flutter gen-l10n                            # after editing app_en.arb

# apps/api
npm run format:check && npm run lint && npm run typecheck
npm test && npm run test:api && npm run build
npm run db:migrate
npm run build && npm run seed               # demo account, prints a password
npm run db:types                            # after a new migration; `date` columns are YYYY-MM-DD text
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
- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`. Material is a separate package in this Flutter version.
- The API uses ES modules: local imports end in `.js`. Environment validation is in `src/config/env.ts`.
- `nest-cli.json` keeps `deleteOutDir` off, because the API and worker watch modes share `dist`.
- Flutter's contrast check can misread thin small text. Use `titleSmall` or `titleMedium`; the palette test has the exact values.
- Movement that never ends must ask `AppMotion.alive`; tests turn it off, or `pumpAndSettle` never returns.
- A `CustomPaint` with a painter catches touches unless its `hitTest` returns false.
- On the website the speech plugin ignores new words until the old ones have ended; `speaker.dart` waits.
- Memory is short: never run two Flutter compilers together, and never run a Flutter build and the database tests together. PostgreSQL crashed once from this.
- The preview at `S:/dev/beyond-diary-web-preview` is a copy. After app changes, copy `lib`, `assets`, `pubspec.*` and `l10n.yaml` there and run `flutter build web --profile --no-wasm-dry-run --dart-define=API_BASE_URL=http://localhost:3000`.
- Do not pipe the output of `dev.ps1 -Light`; the hidden servers keep the pipe open.
