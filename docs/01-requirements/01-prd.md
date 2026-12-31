# Document 01 — Product Requirement Document (PRD)

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary — A Personal Biography Generator |
| Tagline | Don't Just Record Life. Relive It. |
| Document status | Approved for SRS drafting |
| Date | 30 December 2026 |
| Clients | Flutter mobile apps for Android and iOS |
| Backend | NestJS on Node.js |
| Baseline | `docs/00-inception/` decision log and source materials |

This PRD defines what Beyond Diary must do for users. It does not replace the SRS, API contract, or schema. Those documents come after this PRD is approved.

---

## 1. Product overview and vision

### 1.1 Overview

Beyond Diary is a production mobile application that helps a person record daily life with low effort and gradually turn that record into a personal biography.

The user speaks or types an experience. The system transcribes speech when needed, extracts events, emotions, and milestones, stores a searchable memory, and updates biography chapters from the user's own record.

The product organises and narrates what the user provides. It must not invent life events.

### 1.2 Vision

A person should be able to keep a trustworthy life record without treating journaling as a writing project. Over time, Beyond Diary becomes the place where memories, milestones, reflections, and a readable life story live together.

### 1.3 Product principles

1. Capture must be faster than traditional diary writing.
2. The user's original words remain the source of truth.
3. AI output is reviewable and editable before it becomes a stored memory.
4. Generated biography text must stay faithful to stored memories.
5. Personal memories are private to the owning user.
6. Mobile is the primary experience. Android and iOS are both first-class.
7. The product is designed for production use: secure, reliable, and scalable.

### 1.4 What this release is not

- Not a React web app. Web is a later phase.
- Not the LifeStory prototype. Prototype demo controls are out of scope.
- Not a new language model. The product integrates existing AI services.
- Not a localhost-only college demo.

---

## 2. Objectives and goals

| ID | Objective | Success signal |
|---|---|---|
| OBJ-01 | Let users record a day by voice or text | A user can complete an entry in either mode |
| OBJ-02 | Support multilingual capture and retrieval with high accuracy | Non-English entries can be stored, processed, and found |
| OBJ-03 | Convert casual input into structured memories | Saved entries have events, mood/emotion, category, and source text |
| OBJ-04 | Keep a chronological life record | Timeline, calendar, and milestones reflect saved entries |
| OBJ-05 | Make memories retrievable | Natural-language search returns the user's relevant memories |
| OBJ-06 | Generate a readable biography | Chapters are created from stored memories and update after save |
| OBJ-07 | Help users keep the habit | Reminders, streaks, XP, and badges are available |
| OBJ-08 | Protect personal data | Only the authenticated owner can access their memories |
| OBJ-09 | Monetise local biography export | Local biography export requires an active subscription |

---

## 3. Target users

### 3.1 Primary users

Individuals who want a private record of everyday life and a biography that grows over time. The current screen designs use a student / early-career life story, but the product is not limited to students.

### 3.2 User characteristics

- Uses a smartphone daily
- May prefer speaking over typing
- May record in a language other than English
- Wants low effort, not a blank writing page
- Needs privacy for personal memories, voice, and photos

### 3.3 Non-users for v1

- Administrators managing other people's diaries
- Public social-network audiences as primary consumers
- Web-only users

Share Your Story is a user-initiated share action, not a public social feed.

---

## 4. Personas and journeys

Personas below are derived from the approved screens and project purpose. They are planning aids, not research findings.

### 4.1 Persona A — Consistent recorder

| Field | Detail |
|---|---|
| Name | Aanya |
| Goal | Record most days without writing long entries |
| Behaviour | Uses reminders, streaks, and voice input |
| Success | Opens the app, speaks the day, reviews the preview, saves |

### 4.2 Persona B — Reflective reader

| Field | Detail |
|---|---|
| Name | Kabir |
| Goal | Look back at growth, mood, and milestones |
| Behaviour | Uses timeline, calendar, insights, mood tracker, and AI Mentor |
| Success | Finds an old interview memory and reads the related chapter |

### 4.3 Persona C — Biography keeper

| Field | Detail |
|---|---|
| Name | Meera |
| Goal | Keep a finished life story on the phone |
| Behaviour | Reads chapters in the app; wants PDF/local export |
| Success | Subscribes, exports the biography, and keeps the file locally |

### 4.4 Primary journey — first week

```text
Install app
  -> Onboarding
  -> Sign up / log in
  -> Home dashboard
  -> Daily prompt
  -> Speak or type
  -> Preview and correct AI entry
  -> Save
  -> See streak, timeline, and updated biography
```

### 4.5 Journey — find a past memory

```text
Home or Journal
  -> Search
  -> Enter a natural-language query
  -> Open a matching memory
  -> Optionally jump to the related chapter or milestone
```

### 4.6 Journey — export biography

```text
Biography Book
  -> Request local export / print
  -> If no active subscription: show Premium gate
  -> If subscribed: generate PDF and save to local storage
```

---

## 5. Scope

### 5.1 In scope for this product release

The approved UI target is the shared screen boards:

| Screen | Name |
|---|---|
| 1 | Onboarding |
| 2 | Sign Up |
| 3 | Home Dashboard |
| 4 | Daily Prompt / Add Entry |
| 5 | Voice Recording |
| 6 | Entry Preview |
| 7 | Journal / Timeline |
| 8 | Calendar View |
| 9 | Milestones |
| 10 | Analytics / Insights |
| 11 | Biography Book |
| 12 | Chapter View |
| 13 | Streaks & Rewards |
| 14 | Achievements |
| 15 | Mood Tracker |
| 16 | AI Mentor / Coach |
| 17 | Settings |
| 18 | Profile |

Extra features on the same boards:

- AI Biography Movie
- Voice Podcast
- Memory Time Machine
- Future Letter
- Print Your Book
- Share Your Story

Supporting capabilities required by the source documents and later decisions:

- Login as well as sign up
- Multilingual processing
- Semantic memory search
- Photo / media attachment, as shown by profile and memory features and stated in the synopsis
- Light and dark presentation, matching the two screen boards
- Theme choice shown in Settings: Cartoon Theme
- Account deletion and privacy controls shown in Settings
- Premium subscription for local biography export

### 5.2 Out of scope for this release

- React web application
- LifeStory branding and prototype demo tools
- Public multi-user social network
- Training a custom LLM
- Final cloud vendor selection

### 5.3 Open product detail

The launch language list is not yet specified. The product must be multilingual with high accuracy. English is the language used on the current screens. Additional launch languages will be added to this PRD when the team names them.

---

## 6. Functional features

### 6.1 Onboarding and account

The app introduces the product, then lets a user create an account or log in with email/password, Google, or Apple.

**Acceptance criteria**

- A new user can complete onboarding and reach sign up.
- A user can register with name, email, and password.
- A user can continue with Google or Apple.
- Invalid credentials do not grant access.
- A returning user with a valid session reaches Home without signing up again.

### 6.2 Home dashboard

Home shows greeting, streak, level/XP, today's progress, entry shortcut, and shortcuts to magical features.

**Acceptance criteria**

- Home shows the signed-in user's name and current streak.
- Home shows whether today's entry is logged.
- Start Entry opens the daily prompt flow.
- Magical feature shortcuts open the corresponding experiences.

### 6.3 Daily capture

The user can answer guided prompts and then speak or type.

Guided prompts shown on the screens:

- What made you smile today?
- What was the toughest part?
- Did you learn something new?

**Acceptance criteria**

- The user can start an entry from Home or the centre add button.
- The user can speak or type.
- Voice recording shows listening state and elapsed time.
- The user can stop recording and continue to processing.

### 6.4 AI preview and save

After capture, the app shows a preview with generated text, mood, category, and bookmark. The user can correct the entry before save.

**Acceptance criteria**

- No entry becomes a stored memory until the user saves from preview.
- The user can change mood, category, text, and bookmark before save.
- The original captured text is retained with the saved memory.
- Save updates streak and makes the entry visible on the timeline.

### 6.5 Journal, calendar, and milestones

**Acceptance criteria**

- Journal lists the user's entries in reverse chronological order.
- Calendar shows days with entries and mood indicators.
- Selecting a day shows that day's entry.
- Milestones lists important events detected or marked from the user's record.
- Bookmarked entries are visually distinct.

### 6.6 Search

**Acceptance criteria**

- The user can search memories with keywords or a natural-language question.
- Results contain only that user's memories.
- A result opens the corresponding entry.

### 6.7 Insights, mood, and AI Mentor

**Acceptance criteria**

- Insights shows mood summary, productive-day count, learnings, and achievements for a selected period.
- Mood Tracker shows mood over time and a period summary.
- AI Mentor can summarise recent progress using the user's stored memories.
- Insights and mentor output do not include another user's data.

### 6.8 Biography book and chapters

**Acceptance criteria**

- The user can open My Biography and see chapter, page, and completion indicators.
- The user can read a chapter.
- After a saved entry, biography content is updated asynchronously.
- Chapter text remains editable by the user.
- Chapter text must be grounded in stored memories.

### 6.9 Gamification

**Acceptance criteria**

- Saving entries on consecutive days increases streak.
- XP and level are visible on Home.
- Achievements can be locked or unlocked.
- Rewards progress is visible on the streaks screen.

### 6.10 Reminders and settings

**Acceptance criteria**

- The user can set a daily reminder time.
- The user can choose a reminder sound.
- The system can deliver the reminder as a device notification and by email.
- The user can change language, theme, backup/sync, privacy, and account settings shown on the screens.
- The user can request data export.
- The user can log out.

### 6.11 Magical features

These are in scope because they appear on the approved screen boards.

| Feature | Product behaviour |
|---|---|
| AI Biography Movie | Creates a cinematic recap of the user's journey from stored memories |
| Voice Podcast | Lets the user listen to the life story as a podcast |
| Memory Time Machine | Shows what the user was doing on this day in previous years |
| Future Letter | Lets the user write a letter to a future self |
| Print Your Book | Produces a printable biography book; Premium applies to local export |
| Share Your Story | Lets the user share journey highlights through the device share flow |

**Acceptance criteria**

- Each feature is reachable from Home or the documented entry point.
- Generated movie, podcast, and time-machine content uses only that user's memories.
- Future Letter can be saved and later retrieved by the same user.
- Share uses the operating system share sheet and does not publish a public profile by default.

### 6.12 Premium export

**Acceptance criteria**

- Reading the biography in the app does not require payment.
- Saving or exporting the biography to local storage requires an active subscription.
- A non-subscribed user who requests local export is shown the Premium path.
- After successful subscription, local export is allowed.
- User data export remains available as a privacy/settings action, separate from Premium biography export.

### 6.13 Multilingual behaviour

**Acceptance criteria**

- The user can set a preferred language.
- The user can submit an entry in a supported language.
- Speech in a supported language can be transcribed.
- Search can retrieve memories across supported languages with high accuracy.
- Biography generation respects the user's language preference.

---

## 7. User stories

These are product-level stories. Document 03 will expand them with full preconditions and test-ready criteria.

| ID | Story | Priority |
|---|---|---|
| US-01 | As a new user, I want onboarding and sign-up so that I can start a private life record. | Must |
| US-02 | As a user, I want to log in with email, Google, or Apple so that I can use either phone platform. | Must |
| US-03 | As a user, I want a daily reminder so that I remember to record my day. | Must |
| US-04 | As a user, I want to speak my day so that recording takes little effort. | Must |
| US-05 | As a user, I want to type my day so that I can record in a quiet place. | Must |
| US-06 | As a user, I want to preview and edit the AI entry so that I stay in control of my memory. | Must |
| US-07 | As a user, I want my original words kept so that I can check what I actually said. | Must |
| US-08 | As a user, I want a timeline and calendar so that I can browse my life by date. | Must |
| US-09 | As a user, I want milestones so that important events are easy to find. | Must |
| US-10 | As a user, I want natural-language search so that I can find memories without exact keywords. | Must |
| US-11 | As a user, I want insights and mood history so that I can reflect on patterns. | Must |
| US-12 | As a user, I want an AI Mentor so that I can review recent progress. | Should |
| US-13 | As a user, I want biography chapters so that my entries become a readable life story. | Must |
| US-14 | As a user, I want chapters to update after I save so that the book stays current. | Must |
| US-15 | As a user, I want streaks, XP, and badges so that consistency feels rewarding. | Must |
| US-16 | As a user, I want to use the app in my language so that I can record naturally. | Must |
| US-17 | As a user, I want movie, podcast, time machine, future letter, and share features so that I can relive my story. | Should |
| US-18 | As a user, I want to export my biography to my phone only if I subscribe. | Must |
| US-19 | As a user, I want to export my personal data and delete my account so that I control my information. | Must |
| US-20 | As a user, I want light/dark or theme settings so that the app matches the approved designs. | Must |

Priority meanings:

- **Must:** required for this release
- **Should:** on the approved screens; required unless a later review defers it
- **Could:** not used in this PRD

---

## 8. Non-functional expectations

Detailed measures belong in the SRS. The product bar is:

| Area | Expectation |
|---|---|
| Platforms | Native-quality Flutter apps on Android and iOS |
| Availability | Production backend, not a developer laptop |
| Security | Authenticated access, private media, secrets kept off the device |
| Privacy | User data isolated by account; AI providers receive only what processing requires |
| Reliability | Saved memories are not lost after a successful save confirmation |
| Performance | Capture, preview, search, and chapter reading feel responsive on a normal mobile network |
| Scalability | Design must support growth in users and memories without changing the product model |
| Accessibility | Core flows usable with readable type, contrast, and screen-reader labels |
| Localisation | UI and processing support multilingual use |
| Observability | Failures in auth, AI, storage, billing, and export can be diagnosed |
| Recoverability | Production data can be backed up and restored |

Exact latency, retention, and password rules will be specified in the SRS and security documents. They are not invented here.

---

## 9. Constraints and dependencies

| Constraint | Implication |
|---|---|
| Flutter is the mobile client | All user-facing flows are designed as mobile screens |
| NestJS is the backend | Business rules, AI keys, billing checks, and storage signing live on the server |
| Whisper | Voice entries depend on speech-to-text |
| Groq language model (D-29) | Extraction, refinement, insights, and generation depend on the LLM service |
| Cohere `embed-v4.0` | Semantic search depends on multilingual embeddings |
| PostgreSQL + pgvector | Memories and vectors live together |
| Cloudflare R2 | Audio, photos, and export files are stored privately |
| App Store / Play billing | Premium export must use store subscription rules |
| Third-party AI | Cost, latency, and provider availability affect the product |

---

## 10. Assumptions that are approved decisions, not guesses

- Product name is Beyond Diary.
- Screen boards define the UI, not the prototype.
- Review before save is mandatory.
- Biography updates after save.
- Local biography export is the Premium gate.
- Deployment vendor will be chosen later; production hosting is still required.

---

## 11. Risks

| Risk | Product impact |
|---|---|
| AI invents or embellishes facts | Biography trust is lost |
| Speech errors in noise or less common languages | Wrong memories are stored unless preview catches them |
| Multilingual quality varies by language | Search and chapters degrade until the launch language list is tested |
| Provider outage | Capture or generation fails |
| Export paywall implemented incorrectly | Users lose access they paid for, or unpaid users export locally |
| Over-broad magical features | Core diary reliability slips if movie/podcast work is unbounded |

---

## 12. PRD approval checklist

Approve this PRD only if the following are accepted:

1. Screen-board scope, including magical features
2. Android and iOS Flutter apps
3. Auth methods and NestJS backend
4. Multilingual high-accuracy requirement, with language list still open
5. Premium gate limited to local biography export
6. Review-before-save and biography update after save
7. Out-of-scope items, especially React web and prototype demo tools

After approval, the next document is **Document 02 — Software Requirement Specification (SRS)**.
