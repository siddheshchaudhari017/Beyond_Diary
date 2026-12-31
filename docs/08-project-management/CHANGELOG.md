# Changelog

## Unreleased

### Sprint 5: 31 December 2026

**Added**
- Onboarding on the first start, and at every website visit until signed in (D-45), with the notice about AI, storage, reminders and Premium.
- Settings: reminder, sound, language, theme, privacy, help, about and log out. Choices are saved on the server and follow the user to a new phone.
- Edit Profile, with name and tagline. Home shows today's entries.
- `GET` and `PATCH /v1/me/preferences`.
- Light theme from board 2, now the default. Dark and Cartoon remain.
- Views for the other 13 board screens, in the development gallery with sample data only.

**Changed**
- Log out and the theme moved from Profile to Settings.
- The preferences contract has no backup switch.

### Sprint 4: 31 December 2026

**Added**
- Accounts: sign up, log in, log out, email verification and password reset with emailed codes.
- Sessions that renew themselves, end on logout or password reset, and close if a stolen token is reused.
- `GET` and `PATCH /v1/me`.
- App screens for all of these. The session is kept in the phone's secure storage.
- Home and Profile with the user's real numbers, and a theme switch on Profile.
- Pictures cut from the approved boards.
- Mock Google and Apple sign-in, for development only.
- `infra/start-app.cmd` and `stop-app.cmd` for viewing the app; `infra/dev.ps1` for development. Emails arrive in Mailpit.
- Packages: `jose`, `nodemailer` in the server; `dio`, `flutter_secure_storage`, `flutter_timezone` in the app.

**Changed**
- Field labels sit inside the field, as on the boards.
- In a wide browser the app is shown at phone size.
- Android no longer backs up the app's data, so sessions do not leave the phone.
- Mailpit replaces MailHog.

### Sprint 3: 31 December 2026

**Added**
- Database tables, and a migration command that refuses edited files.
- `raw_text` cannot be changed, and links between two users' data are refused, by the database itself.
- One error format, request IDs, and logs that leave out messages, addresses and bodies.
- Job queue with retries, duplicate protection and recovery after a crash.
- `GET /ready`, a request limit per address, and an API reference at `/docs` outside production.
- Interfaces and test fakes for speech, language model, embeddings, files, mail, push and billing.
- Packages: `kysely`, `pg-boss`, `@nestjs/swagger`, `@nestjs/throttler`; `kysely-codegen` for development.

**Changed**
- The worker now needs the database to start.
- Jobs are added inside the transaction that needs them, not after it.

### Sprint 2: 31 December 2026

**Added**
- Cartoon and Dark themes, switchable and saved on the phone.
- Shared components, loading / empty / error views, and a design gallery in development builds.
- Bottom bar with Home, Journal, Add, Book and Profile. Unbuilt sections say so.
- Interface text in a translation file.
- Figtree font (SIL Open Font License), shown on the licences page when that is built.
- Packages: `go_router`, `shared_preferences`, `intl`, `flutter_localizations`.

**Technical choices**
- Some board colours were darkened for readable contrast.
- Material icons, which ship with Flutter, instead of adding an icon package.
- Reference images are checked on Windows only, because Linux draws text differently.

### Sprint 1: 31 December 2026 (in progress)

**Added**
- Flutter app foundation, with checked public settings.
- NestJS API with `GET /health`, and a separate worker with a heartbeat.
- Configuration check that stops start-up on bad settings and never prints their values.
- Local database definition, automated checks for GitHub, `.gitignore` and `.env.example`.

**Changed**
- Original project files moved to `docs/09-source-materials/`. Code is in `apps/`.
- Decisions D-13, D-14a and D-29 to D-34 recorded; retired AI models replaced in the affected documents.

**Technical choices**
- Left out NestJS's bundled `@nestjs/observe`, because it sends telemetry to an outside service.
- TypeScript 6.0, the version NestJS 12 generates.
- Pinned `minimatch` to a patched version, because the one used by the Nest build tool had known vulnerabilities.

### Sprint 0: 31 December 2026

**Added**
- Eleven planning and tracking documents in `docs/08-project-management/`.
- Local branches `backup/pre-planning-2026-12-31` (untouched copy of `main`) and `docs/sprint-0-planning`.

**Found**
- LLaMA 3 is no longer available on Groq's free and developer plans.
- OpenAI's `whisper-1` closes on 26 February 2027.
- Most screens on the "dark" board are white.
- Password reset, email verification and several API and database details are missing from the design.

**Decided**
- Nothing yet. All recommendations await owner approval.

**Unchanged**
- Existing documents and files.
