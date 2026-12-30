# Document 04 — Feature Breakdown Structure

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary — A Personal Biography Generator |
| Document status | Approved for design drafting |
| Date | 30 December 2026 |
| Depends on | Approved PRD, SRS, and user stories |
| Clients | Flutter Android and iOS |
| Backend | NestJS |

This document breaks the approved scope into modules, features, responsibilities, development tasks, and dependencies. It is the handoff from requirements to design.

---

## 1. Module map

```text
M1 Identity and Access
M2 Profile and Settings
M3 Capture
M4 AI Processing
M5 Memories and Timeline
M6 Search
M7 Insights and Mentor
M8 Biography
M9 Gamification
M10 Reminders
M11 Media
M12 Premium and Export
M13 Magical Features
M14 Platform and Operations
```

Flutter owns presentation and device integration. NestJS owns business rules, persistence, jobs, and third-party calls.

---

## 2. Module catalogue

### M1 — Identity and Access

| Item | Detail |
|---|---|
| Responsibility | Onboarding gate, registration, login, social auth, tokens, logout |
| Stories | US-01, US-02, US-21 |
| Priority | Must |
| Depends on | M14 |

**Submodules**

- M1.1 Onboarding
- M1.2 Email registration and login
- M1.3 Google Sign-In
- M1.4 Sign in with Apple
- M1.5 Session and secure token storage
- M1.6 Logout

**Development tasks**

1. Flutter onboarding and auth screens
2. NestJS auth module with password hashing
3. Google and Apple token verification
4. Access/refresh token issue, refresh, and revoke
5. Flutter secure storage and route guards

### M2 — Profile and Settings

| Item | Detail |
|---|---|
| Responsibility | Profile, preferences, theme, language, privacy, data export, account deletion |
| Stories | US-16, US-19, US-20, US-24 |
| Priority | Must |
| Depends on | M1, M11 |

**Submodules**

- M2.1 Home summary
- M2.2 Profile view and edit
- M2.3 Preferences: language, theme, reminder time/sound, backup/sync
- M2.4 Privacy, data export, account deletion

**Development tasks**

1. Home dashboard widgets
2. Profile and edit-profile screens
3. Settings screens from the boards
4. Preference APIs and persistence
5. Data-export job and account-deletion flow

### M3 — Capture

| Item | Detail |
|---|---|
| Responsibility | Daily prompt, text entry, voice recording, media attach |
| Stories | US-04, US-05, US-16, US-23 |
| Priority | Must; media attach is Should |
| Depends on | M1, M4, M11 |

**Submodules**

- M3.1 Add-entry prompt
- M3.2 Text capture
- M3.3 Voice capture
- M3.4 Media attach

**Development tasks**

1. Prompt and speak-or-type screens
2. Flutter microphone recording and upload
3. Backend audio intake
4. Permission handling
5. Optional photo attach

### M4 — AI Processing

| Item | Detail |
|---|---|
| Responsibility | Transcription, extraction, refinement, preview payload, failure fallback |
| Stories | US-04, US-06, US-07, US-22 |
| Priority | Must |
| Depends on | M3, M14 |

**Submodules**

- M4.1 Whisper transcription
- M4.2 Groq extraction and refinement
- M4.3 Preview assembly
- M4.4 Retry and manual fallback

**Development tasks**

1. Transcription adapter
2. Extraction/refinement prompts and response validation
3. Preview API
4. Raw-text retention
5. Failure and retry handling

### M5 — Memories and Timeline

| Item | Detail |
|---|---|
| Responsibility | Save reviewed entries, journal, calendar, bookmarks, milestones, edits |
| Stories | US-06, US-07, US-08, US-09 |
| Priority | Must |
| Depends on | M1, M4, M6, M8, M9 |

**Submodules**

- M5.1 Save memory
- M5.2 Journal
- M5.3 Calendar
- M5.4 Entry detail and edit
- M5.5 Bookmarks
- M5.6 Milestones

**Development tasks**

1. Persist entry + memory records
2. Journal and calendar APIs
3. Flutter journal, calendar, detail screens
4. Edit and re-embed trigger
5. Milestone listing

### M6 — Search

| Item | Detail |
|---|---|
| Responsibility | Keyword and semantic search over the owner's memories |
| Stories | US-10, US-16 |
| Priority | Must |
| Depends on | M5, M14 |

**Submodules**

- M6.1 Embedding write path
- M6.2 Keyword search
- M6.3 Semantic search
- M6.4 Result opening

**Development tasks**

1. Cohere document/query embedding
2. pgvector storage and user-scoped query
3. Search API
4. Flutter search UI

### M7 — Insights and Mentor

| Item | Detail |
|---|---|
| Responsibility | Insights, mood tracker, AI Mentor |
| Stories | US-11, US-12 |
| Priority | Insights Must; Mentor Should |
| Depends on | M5, M4 |

**Submodules**

- M7.1 Insights
- M7.2 Mood tracker
- M7.3 AI Mentor

**Development tasks**

1. Insight aggregation and generation
2. Mood series API and chart screen
3. Mentor prompt and user-scoped context
4. Empty and error states

### M8 — Biography

| Item | Detail |
|---|---|
| Responsibility | Book, chapters, edit, asynchronous update after save |
| Stories | US-13, US-14 |
| Priority | Must |
| Depends on | M5, M6, M4 |

**Submodules**

- M8.1 Book overview
- M8.2 Chapter read/edit
- M8.3 Context selection
- M8.4 Chapter generation job

**Development tasks**

1. Biography and chapter persistence
2. Book and chapter Flutter screens
3. Post-save job enqueue
4. Faithful generation from retrieved memories
5. Chapter edit API

### M9 — Gamification

| Item | Detail |
|---|---|
| Responsibility | Streak, XP, level, achievements, rewards |
| Stories | US-15, US-24 |
| Priority | Must |
| Depends on | M5 |

**Submodules**

- M9.1 Streak
- M9.2 XP and level
- M9.3 Achievements
- M9.4 Rewards progress

**Development tasks**

1. Streak rules. Timezone and XP values TBD
2. Achievement conditions
3. Home, streaks, and achievements screens

### M10 — Reminders

| Item | Detail |
|---|---|
| Responsibility | Schedule and deliver device and email reminders |
| Stories | US-03 |
| Priority | Must |
| Depends on | M2, M14 |

**Submodules**

- M10.1 Reminder preferences
- M10.2 Scheduler
- M10.3 Push delivery
- M10.4 Email delivery

**Development tasks**

1. Preference APIs
2. Job scheduler
3. Push provider integration. Provider TBD
4. Email templates and sending
5. Flutter notification permission and handling

### M11 — Media

| Item | Detail |
|---|---|
| Responsibility | Private R2 storage and signed URLs |
| Stories | US-23, US-19 |
| Priority | Must for storage platform; attach UI is Should |
| Depends on | M1, M14 |

**Submodules**

- M11.1 Signed upload
- M11.2 Signed download
- M11.3 Object metadata
- M11.4 Deletion with account/entry

**Development tasks**

1. R2 bucket and credentials
2. Sign URL API
3. Flutter upload/download
4. Ownership checks

### M12 — Premium and Export

| Item | Detail |
|---|---|
| Responsibility | Subscription entitlement, local biography PDF/print gate, free data export |
| Stories | US-18, US-19 |
| Priority | Must |
| Depends on | M1, M8, M11, M14 |

**Submodules**

- M12.1 Store purchase and restore
- M12.2 Entitlement verification
- M12.3 PDF generation
- M12.4 Print
- M12.5 Personal data export

**Development tasks**

1. Play Billing and StoreKit integration
2. Backend receipt/entitlement check
3. Premium gate UI
4. PDF generation and local save
5. Separate privacy data-export path

### M13 — Magical Features

| Item | Detail |
|---|---|
| Responsibility | Movie, podcast, time machine, future letter, share |
| Stories | US-17 |
| Priority | Should |
| Depends on | M5, M8, M4, M11 |

**Submodules**

- M13.1 AI Biography Movie
- M13.2 Voice Podcast
- M13.3 Memory Time Machine
- M13.4 Future Letter
- M13.5 Share Your Story

**Development tasks**

1. Feature entry points on Home/Book
2. User-scoped generation jobs
3. Future Letter CRUD
4. OS share integration

Print Your Book is owned by M12 because it is Premium-gated export.

### M14 — Platform and Operations

| Item | Detail |
|---|---|
| Responsibility | API foundation, config, jobs, logging, health, security baseline |
| Stories | Cross-cutting |
| Priority | Must |
| Depends on | None |

**Submodules**

- M14.1 NestJS application skeleton
- M14.2 PostgreSQL and pgvector
- M14.3 Job worker
- M14.4 Config and secrets
- M14.5 Logging, health, rate limits
- M14.6 Flutter app shell, navigation, theming

**Development tasks**

1. Repo, environments, CI skeleton
2. Database connection and migrations baseline
3. Worker process
4. HTTPS API, auth guard, validation
5. Flutter navigation matching the boards

---

## 3. Dependency matrix

| Module | Depends on | Why |
|---|---|---|
| M1 | M14 | Needs API, DB, secrets |
| M2 | M1, M11 | Profile is authenticated; photo uses media |
| M3 | M1, M4, M11 | Capture needs auth, AI, optional media |
| M4 | M3, M14 | Processing needs captured input and AI providers |
| M5 | M1, M4, M6, M8, M9 | Save triggers embedding, biography, gamification |
| M6 | M5, M14 | Search needs stored memories and embeddings |
| M7 | M4, M5 | Insights need memories and optional LLM |
| M8 | M4, M5, M6 | Chapters need retrieval and generation |
| M9 | M5 | Streak updates on save |
| M10 | M2, M14 | Reminders need preferences and jobs |
| M11 | M1, M14 | Signed URLs need auth and R2 config |
| M12 | M1, M8, M11, M14 | Export needs book, files, billing |
| M13 | M4, M5, M8, M11 | Magical features reuse memories and generation |

Recommended build order:

```text
M14 -> M1 -> M2 -> M11 -> M3 -> M4 -> M5 -> M9
     -> M6 -> M8 -> M10 -> M7 -> M12 -> M13
```

---

## 4. Screen-to-module mapping

| Screen / feature | Primary module | Supporting modules |
|---|---|---|
| Onboarding, Sign Up, Login | M1 | M14 |
| Home Dashboard | M2 | M9, M13 |
| Daily Prompt, Voice, Preview | M3, M4 | M5 |
| Journal, Calendar, Milestones | M5 | M6 |
| Search | M6 | M5 |
| Insights, Mood, Mentor | M7 | M5 |
| Biography Book, Chapter | M8 | M12 |
| Streaks, Achievements | M9 | M2 |
| Settings, Profile | M2 | M10, M12 |
| Media | M11 | M3 |
| Premium export / Print | M12 | M8 |
| Movie, Podcast, Time Machine, Future Letter, Share | M13 | M5, M8 |

---

## 5. Cross-cutting rules for every module

1. Every private read and write is scoped to the authenticated owner.
2. AI keys and R2 secrets stay on the backend.
3. Preview is mandatory before a memory is saved.
4. Raw text is retained.
5. Save confirmation does not wait for biography regeneration.
6. Local biography export is checked on the backend for Premium.
7. TBD values stay configurable and are not hard-coded as guessed constants.

---

## 6. Approval checklist

Approve this FBS if the modules cover the approved scope, dependencies are usable for planning, and Flutter/NestJS ownership is clear.

After approval, the next document is **Document 05 — High-Level Design (HLD)**.
