# Changelog

## Unreleased

### Website: 2 January 2027

**Added**
- `WEB_ORIGINS` names the websites that may call the API from a browser. All others are refused.
- `apps/mobile/web`, with the Vercel rule that sends every address to the app.

### One server for the trial: 1 January 2027

**Added**
- `FREE_PREMIUM=on` gives every account Premium while the trial runs, so testers can save the PDF (D-60).
- `WORKER_IN_API=on` runs the background jobs inside the API (D-59). Checked with the built server on a temporary local database: the code email reached a test inbox, and the chapter and the PDF were made. Not tried on Render yet.

**Found on the trial server**
- The first Android build runs on a phone. Emails and the biography waited because no worker was running. Recordings and photos never arrived: links were given out, but no upload reached the server, which points to a wrong `PUBLIC_API_BASE_URL`.

### Ready for the first Android build: 1 January 2027

**Fixed**
- The app waits up to 90 seconds for an answer, because a free server needs about a minute to wake up. It gave up after 30 seconds before.
- Android 11 and newer hide the phone's reading voice unless the app asks for it, so the podcast and the movie would have been silent. Not tried on a phone yet.

### Files in the database: 1 January 2027

**Added**
- A deployed server no longer needs Cloudflare R2. Without it, photos, recordings and PDFs are kept in the database and opened through signed links of the API (`STORAGE`, migration 0007, D-58).

**Changed**
- Saved photos are at most 1600 pixels long instead of 2048, so they take about half the space.

**Checked**
- The built server in production mode, without R2, on a temporary local database: a photo and a 5 MB recording were sent, opened and read in parts. 105 unit, 16 endpoint and 117 database tests passed. Not tried on Neon or Render yet.

### Mail through Brevo: 1 January 2027

**Added**
- `BREVO_API_KEY` sends mail over HTTPS, because Render's free plan blocks the SMTP ports. Mail stays in the local test inbox until `SMTP_FROM` is set.

**Checked**
- Groq with the owner's key: one English recording became text without a mistake in 1.4 seconds, and an English and a Hindi-English entry were refined. Real voices, Hindi and Marathi speech are not tested yet.

### Pebbles and depth: 1 January 2027

**Changed**
- Behind Home lie three smooth pebbles on a nearly white page, as in the owner's picture, in all three themes.
- The character looks round everywhere: light from the upper left, soft shadows on the face, neck, chest and arms, and a shadow below it on Home. It ends in a clean round line instead of fading away.


### One character everywhere and a new Home: 1 January 2027

**Added**
- Home follows the owner's picture: greeting, the large character beside the streak card, Your Progress, Today's Goal and View Journey.
- The character motivates the user. The server reads the whole diary (streak, moods, achievements, breaks) and chooses a reason, a face and a gesture; with an AI key the AI also writes the sentence. After a hard entry the character comforts and never cheers (`GET /v1/insights/motivation`, D-57).
- The character can wave, cheer, raise a fist, clap, comfort, think, point, read, hug and speak, and has a face for each of the nine feelings.

**Changed**
- The user's own avatar is the only character after signing in: Home, Journey, mood tracker, calendar, entries, book, PDF cover, time machine, letters, life movie, podcast and the Profile tab. The drawn boy of the Journey and the pictures of the boy are gone from these pages.
- The podcast is read by a woman's or a man's voice, as the avatar. Where the phone has no such voice, the pitch is changed.
- Pages in the Book tab are counted exactly as the reader shows them, and the reader says "3 of 22" for the whole book.
- Choosing Male or Female again also changes the hair and everything that was never changed; before, the character looked the same.


### Avatar, first-time setup and a living mentor: 1 January 2027

**Added**
- After signing up for the first time: choose Male or Female, dress the avatar, choose the reminder, its sound, the language of the book and the theme, and then add the first entry. Every step can be skipped (D-56).
- Avatar page with skin, hair, eyes, eyebrows, mouth, beard, tops, bottoms, shoes, glasses and hats, in many colours. It has undo, redo and a surprise button. The character breathes, blinks, looks at the finger or the mouse, and is happy about each change.
- Some hair styles, hair colours and clothes need Premium. Everyone can try them on; the server refuses to save them without Premium.
- The avatar is shown on Home, Profile and Edit profile. Without one, the standard character and the pictures from the board are shown.
- The mentor robot moves. Its eyes follow the finger or the mouse, it waves hello, and on request it waves, dances, jumps, spins or sends love. It reads along, thinks, talks, and looks kind when someone feels bad.
- Hindi and Marathi for the book. The menus stay in English.
- `GET /v1/me/avatar-catalogue`; `avatar` and `setupDone` in `/v1/me`.

**Changed**
- Much larger pictures and less empty space on Home, in all themes.
- New accounts are reminded at 8:30 PM unless they choose otherwise.

### The PDF book: 1 January 2027

**Added**
- The PDF has an illustrated front cover with the title, the name and the months it covers, and a matching back cover (D-55).
- Contents with a heading, dotted lines and links; decorated chapter openings; the day above each entry stands out.
- The photos of each chapter, which the Premium page promised but the PDF left out.
- On the Premium page the user's own book moves: it sways, opens and turns its pages while the PDF is made, and closes with its finished cover. It stays still when the phone reduces motion.

**Fixed**
- After a pause the app sent an ended access token first, so the browser console showed 401 errors. It now renews the token before it asks.
- The server waited only three seconds for a database connection, which was too short on a busy computer.

### Journey road: 31 December 2026

**Added**
- The Journal tab is now Journey: a road with a sign for each day. Scrolling brings earlier days closer, and a boy with a face for each of the nine moods points at the open one (D-54). Without an entry today there is a Today sign; the first day ends at a green Start sign.
- `GET /v1/mood` accepts `period=all_time`, for the overall mood. It never asks the AI.
- A moving fire on the streak page that flares up when touched.

**Changed**
- Larger pictures and icons on Home.
- "Save as PDF" is a golden Premium card that opens the Premium page.

### Sprints 6 to 16: 31 December 2026

**Added**
- Capture by voice or text, with photos, a draft that survives closing the app, and guided questions.
- AI preview that checks for invented facts. Nothing is saved before the user agrees, and the original words are never changed. Without AI the user can still save.
- Journal, entry pages, calendar, milestones, streaks, XP and badges. Entries can be edited, bookmarked and deleted.
- Search by meaning, with search by words as a fallback.
- Biography written month by month from the user's own entries. Book reader with turning pages, contents, bookmarks, text size, page colours and editing. Edited chapters are never overwritten.
- Daily reminder emails. The server can also send phone notifications once Firebase is set up.
- Insights, mood tracker and AI mentor with a safe reply for people in distress.
- Premium with test purchases, biography PDF, free data download and account deletion.
- Time machine, future letters, life movie, podcast and shared highlights.
- `npm run seed`: a separate development account with 64 invented entries.
- Container image, production example, `/health/jobs`, backup and restore scripts, store listing draft.

**Changed**
- Logging out on the website shows onboarding again (D-45).
- Cartoon is the default theme (D-47).
- API answers are never cached, download links stay the same for a while so photos load faster, and proxies must be named in `TRUSTED_PROXIES`.

**Not finished**
- Real store payments, notifications on phones, and everything that needs outside accounts. See [PROJECT_TRACKER.md](PROJECT_TRACKER.md).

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
