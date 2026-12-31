# Document 00.1 — Consolidated Project Understanding Report

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Project | Beyond Diary — A Personal Biography Generator |
| Tagline | Don't Just Record Life. Relive It. |
| Institution | Guru Gobind Singh College of Engineering and Research Centre, Nashik |
| Department | Computer Engineering |
| Academic year | 2026–27 |
| Stage | Post Stage-I; pre-implementation documentation |
| Report date | 30 December 2026 |
| Updated | 30 December 2026, after team decisions on name, scope, platforms, and production bar |
| Status | For review and approval |

---

## 1. Purpose of this report

This report consolidates what the existing project materials actually say, what has been decided since Stage-I, and what remains undecided.

It is the baseline for the documentation package. Later documents must stay consistent with this report after it is approved.

This report does **not** invent missing requirements. Items that are implied, conflicting, or absent are listed in Section 10 and in `03-open-decisions.md`.

---

## 2. Source materials analysed

| # | Source | File / artefact | What it contributes |
|---|---|---|---|
| 1 | Project synopsis | `docs/09-source-materials/academic/synopsis.pdf` | Objectives, scope, methodology, architecture, flowchart, use cases, stack, algorithms, data needs, 20 references |
| 2 | Research paper | `docs/09-source-materials/academic/research-paper.pdf` | Literature review, gap, feasibility, requirements, 7-stage methodology, layered architecture, DFD, UML, security notes, limitations, planned evaluation |
| 3 | Stage-I PPT | `docs/09-source-materials/academic/stage-1-presentation.pptx` | Review narrative, 20-paper survey tables, UML, prototype URL, demo video, publication certificates |
| 4 | UI board — light | `docs/09-source-materials/ui-boards/board-1-cartoon.jpeg` | 18 mobile screens + 6 extra feature concepts |
| 5 | UI board — dark | `docs/09-source-materials/ui-boards/board-2-dark.jpeg` | Same screens in dark theme |
| 6 | Architecture / DFD / UML | Inside synopsis, paper, and PPT | System structure and interaction design |
| 7 | Prototype | PPT slide 29 URL and demo video | Hosted demo currently branded **LifeStory** |
| 8 | Team clarification (30 Dec 2026) | Conversation decision | **Flutter is the mobile frontend. Mobile is the priority. React web is a possible later phase.** |
| 9 | Team decisions (30 Dec 2026) | Conversation decision | Product name **Beyond Diary**. MVP follows the screen boards. Android and iOS. pgvector required. Production quality, not localhost. |
| 10 | Team decisions (30 Dec 2026, 15:29) | Conversation decision | NestJS, Google/Apple/email auth, multilingual high accuracy, both reminder channels, both export types, review before save, biography update after save, Premium gate for local biography export. Deployment vendor deferred. |

No application source code is present in the workspace. The current baseline is design, research, UI, and a hosted demo.

---

## 3. Project identity

### 3.1 Team

| Role | Name |
|---|---|
| Team member | Siddhesh Kishor Chaudhari |
| Team member | Ayush Vishnu Chavan |
| Team member | Aaditya Devidas Jadhav |
| Team member | Tanmay Santosh Jadhav |
| Internal guide | Ms. S. N. Jundre |
| Project coordinator | Mr. A. R. Jain |
| Project coordinator | Ms. S. N. Jundre |

Author order on the published paper differs from the synopsis team order. That is a publication detail, not a product requirement.

### 3.2 Product statement

The official product name is **Beyond Diary**.

Beyond Diary helps a person record daily experiences with low effort, organise those experiences as personal memories, retrieve them later, and turn the accumulated record into a continuously updated personal biography.

The system is intended to organise and narrate what the user provides. It is not intended to invent life events.

### 3.3 Publication status

The review/design paper **Beyond Diary: An AI-Powered Personal Biography Generator** is published in IJRASET, Volume 14, Issue XI, November 2026.

DOI: [https://doi.org/10.22214/ijraset.2026.85620](https://doi.org/10.22214/ijraset.2026.85620)

The paper reports design, not empirical results.

---

## 4. Problem, motivation, and intended outcome

### 4.1 Problem

People forget ordinary days that later prove important. Diary keeping fails mainly because writing, organising, and rereading take sustained effort. Existing diary applications store entries. They do not convert a growing life record into a coherent biography.

### 4.2 Research gap used by the project

The paper reviews 20 studies from 2020–2026 across:

- automatic story generation
- personalised / autobiographical narrative generation
- lifelog retrieval
- autobiographical memory analysis
- long-term memory for AI systems

The stated gap is that these capabilities are studied separately. The project contribution is an integrated pipeline, not a new language model.

### 4.3 Intended outcome

A user can:

1. Record a day by voice or text.
2. Receive an AI-assisted structured memory.
3. Review and keep that memory.
4. Search, revisit, and reflect on past experiences.
5. Read a biography that grows as new entries arrive.

---

## 5. Approved and documented objectives

The following objectives are taken from the synopsis, paper, and PPT. Wording differs slightly across documents; the substance is the same.

| ID | Objective | Source basis |
|---|---|---|
| OBJ-01 | Capture daily experiences by voice or text | Synopsis Obj 1; Paper Obj 1–3 |
| OBJ-02 | Support multilingual input and speech-to-text | Synopsis Obj 1; Paper Obj 2 |
| OBJ-03 | Extract events, achievements, emotions, challenges, learnings, people, and memorable moments | Synopsis Obj 2; Paper Obj 5 |
| OBJ-04 | Store memories chronologically and track milestones | Synopsis Obj 3 |
| OBJ-05 | Generate biography chapters, insights, reflections, and natural-language search | Synopsis Obj 4 |
| OBJ-06 | Provide authentication, customisation, gamification, and export | Synopsis Obj 5; Paper Obj 6 |
| OBJ-07 | Keep recording sustainable through reminders, streaks, and badges | Paper scope; PPT scope |

---

## 6. Documented scope

### 6.1 In documented academic scope

| Area | Documented capability |
|---|---|
| Daily recording | Voice and text; multilingual support claimed |
| AI processing | Convert, organise, and interpret personal experiences |
| Memory management | Store events, emotions, achievements, challenges, learnings |
| Timeline | Chronological memories and milestone tracking |
| Biography | Personalised chapters from accumulated experiences |
| Search | Keyword and natural-language retrieval |
| Engagement | Reminders, streaks, XP/levels, badges, achievements |
| Multimedia | Photos, voice recordings, and related media (synopsis scope) |
| Privacy and security | Authentication, access control, user-controlled data |
| Export | Digital export, including PDF |

### 6.2 Present in UI / prototype, not fully specified in academic requirements

These appear on the screen boards and/or live demo. They are **observed product concepts**, not yet approved implementation scope.

| Observed feature | Where seen |
|---|---|
| Google / Apple sign-up | Sign-up screen |
| Calendar view with mood dots | Journal / calendar screens |
| Mood tracker | Screen 15 |
| AI Mentor / Coach | Screen 16 |
| Cartoon vs Simple & Natural themes | Settings |
| Premium account type | Profile screen |
| AI Biography Movie | Extra features + demo |
| Voice Podcast | Extra features + demo |
| Memory Time Machine | Extra features + demo |
| Future Letter | Extra features |
| Print Your Book | Extra features + demo print dialog |
| Share Your Story | Extra features |
| PWA install, sample portfolio, JSON export, reset demo data | Prototype settings in demo video |
| Guided daily prompts: smile / toughest part / learned something | Add-entry screen |

On 30 December 2026 the team decided that MVP scope follows the **screen boards**, not the prototype. The boards include screens 1–18 and the extra feature row. Prototype-only demo controls are excluded.

Confirmed product rules now include multilingual high accuracy, both reminder channels, both export types, mandatory entry review, biography update after save, and a Premium subscription for saving the biography to local storage.

Embeddings are Cohere `embed-v4.0` at 1536 dimensions. Production file storage is Cloudflare R2. The exact v1 launch language list is still open. See `03-open-decisions.md`.

---

## 7. System behaviour as currently designed

### 7.1 Core pipeline

The paper’s 7-stage model is the clearest academic pipeline:

```text
Experience Capture
    -> Experience Understanding
    -> Memory Organization
    -> Memory Retrieval
    -> Biography Generation
    -> Reflection and Tracking
    -> Biography Preservation
```

The synopsis adds two operational details that the later documents must keep:

1. The user can review, edit, bookmark, or reject the AI-generated entry before save.
2. A daily reminder can start the recording flow.

### 7.2 End-to-end flow

```text
User
  -> Flutter mobile app
    -> Backend API
      -> Whisper (speech-to-text, if voice)
      -> Groq / LLaMA 3 (extraction, refinement, generation)
      -> Embedding generation (model not specified)
      -> PostgreSQL (+ pgvector in paper/PPT)
      -> MinIO (media files)
    -> App shows entry, timeline, search, insights, biography
```

### 7.3 Actors and main use cases

Primary actor: registered user.

Documented use cases:

- Register / login
- Configure profile and preferences
- Set daily reminder
- Record voice or text entry
- Attach photos / media
- Review and edit generated entry
- View timeline / daily entries
- Search memories
- View milestones and achievements
- View analytics / insights
- Customise, read, edit, and export biography
- Track streaks and rewards

### 7.4 Illustrative demo narrative

The UI and demo use a student story: placement interview, walking, learning System Design, family dinner, 12-day streak, Level 5 Story Explorer, biography chapter about cracking the interview.

The paper uses a separate illustrative instance: user Riya, first interview milestone, 7-day streak, chapter “Starting my career.”

These are examples, not requirements.

---

## 8. Technology baseline for implementation

### 8.1 Approved change: frontend

| Item | Stage-I documents | Decision for development |
|---|---|---|
| Mobile client | React.js mentioned as mobile or web interface | **Flutter** |
| Platforms | Smartphone testing mentioned | **Android and iOS** |
| Priority | Mixed mobile/web wording | **Mobile app first** |
| Web client | Implied by React.js | **Later phase, likely React, only if approved** |
| Quality bar | Academic prototype language | **Production-level: scalable, reliable, secure, operable** |
| UI target | Mixed prototype and screens | **Screen boards, not the LifeStory prototype** |

All implementation-oriented documents will specify Flutter for the mobile application: UI, navigation, local session handling, device microphone/camera access, and API consumption.

React.js remains historical documentation in the synopsis, paper, and PPT. It is not the current mobile implementation choice.

### 8.2 Backend and services documented at Stage-I

These remain the documented backend baseline unless the team changes them.

| Layer | Documented technology |
|---|---|
| API | NestJS on Node.js. Stage-I Express wording is historical. |
| Database | PostgreSQL |
| Vector search | **pgvector confirmed** |
| Auth | JWT; password stored as hash |
| Speech-to-text | OpenAI Whisper API |
| LLM | Groq API with LLaMA 3 |
| File storage | Cloudflare R2, private buckets, signed URLs. Stage-I MinIO wording is historical for production. |
| Embeddings | Cohere `embed-v4.0` at 1536 dimensions |
| Jobs / reminders | pg-boss |
| Email (dev) | Mailpit |
| Email (prod) | Nodemailer + Gmail SMTP |
| Deployment | Render in academic docs; hosted demo is on Google Cloud Run |

### 8.3 Hardware documented for development and use

| Component | Documented requirement |
|---|---|
| Processor | Intel Core i5 or equivalent |
| RAM | 8 GB minimum |
| Storage | 256 GB minimum |
| Microphone | Required for voice entries |
| Camera | Optional, for multimedia |
| Client device | Smartphone for application testing |
| Internet | Required for AI APIs and cloud services |
| GPU | Not required; AI runs on external APIs |

### 8.4 Flutter implications that must be designed, not assumed as already specified

Because the client is now Flutter, later design documents must cover items the React-oriented Stage-I docs did not specify:

- Flutter project structure and state management
- Android and/or iOS targets
- Microphone capture and audio upload
- Secure storage of JWT on device
- Push or local notifications versus email reminders
- Offline draft handling, if required
- App theming to match the provided mobile screens

These are design tasks. Library choices are open decisions.

---

## 9. Data the system is expected to handle

No external training dataset is required. The system works on user-generated data:

- voice recordings
- converted / typed text
- dates and timestamps
- events, emotions, achievements, challenges, learnings
- milestones and reflections
- biography chapters
- photos and other media
- profile, preferences, streak, XP, badges

Documented storage split:

- structured records in PostgreSQL
- media files in MinIO, with paths stored in the database
- original user text retained alongside refined text

---

## 10. Inconsistencies found in the source materials

These must be resolved or explicitly accepted before later documents freeze requirements.

| ID | Topic | What the sources say | Why it matters |
|---|---|---|---|
| INC-01 | Frontend stack | Synopsis/paper/PPT: React.js | **Resolved:** Flutter for mobile |
| INC-02 | Client type | Synopsis flow text: “Mobile Application”; diagrams: React.js web app | **Resolved:** Flutter Android and iOS |
| INC-03 | Product name | Academic docs: Beyond Diary; prototype: LifeStory | **Resolved:** Beyond Diary |
| INC-04 | Vector search | Paper/PPT: PostgreSQL + pgvector; synopsis: PostgreSQL only | **Resolved:** pgvector required |
| INC-05 | Embedding model | Paper says embeddings are generated; no model/API named | Cannot write LLD or API contracts without this |
| INC-06 | Deployment | Academic docs: Render; demo: Cloud Run | Deployment guide cannot be written as fact yet |
| INC-07 | Reminder channel | Paper: email via pg-boss; mobile UX implies device reminders | Flutter app may need local/push notifications |
| INC-08 | Export | Paper/synopsis: PDF; prototype settings: JSON | User manual and API differ by choice |
| INC-09 | Auth methods | Docs: email + password + JWT; UI: Google and Apple | Security design and SRS depend on this |
| INC-10 | Feature breadth | Paper FR list is narrow; UI includes mentor, movie, podcast, premium, share | Scope must be phased |
| INC-11 | Methodology | Synopsis: 10 steps with user approval; paper: 7 stages with retrieval; PPT activity: no review step | Workflow docs need one canonical flow |
| INC-12 | Literature numbering | Paper reference numbers differ from synopsis/PPT order | Citation docs should follow the paper |
| INC-13 | UML completeness | PPT conclusion mentions a component diagram that is not in the deck | Architecture docs should not claim a missing artefact |
| INC-14 | Class field name | Experience identifier appears as `experienced` | Schema must use a correct field name |
| INC-15 | Demo vs paper examples | UI: Tanmay / 12-day streak; paper: Riya / 7-day streak | Examples only; not a product conflict if labelled as such |
| INC-16 | Guide title | Synopsis: Ms. S. N. Jundre; paper/PPT: Mrs. S. N. Jundre | Administrative, not technical |

---

## 11. Missing information

The sources do not specify the following. Documentation must not invent them.

### 11.1 Product decisions

- Official product name for the app
- MVP versus later-phase feature list
- Target users beyond the implied general individual / student demo persona
- Supported languages, and whether mixed-language entries are allowed
- Whether the first release is Android only, or Android and iOS
- Whether account deletion and data export are mandatory in v1

### 11.2 Technical decisions

- Flutter state management approach
- Embedding model / API
- Exact Groq model identifier and fallback behaviour
- Whether pgvector is confirmed
- Media size limits and allowed file types
- Biography regeneration policy: after every entry, daily, or on demand
- Search ranking rules and result limits
- Session lifetime and refresh-token policy
- Password policy
- Whether the backend remains Node.js + Express

### 11.3 Operational decisions

- Final deployment platform
- Who holds API keys
- Backup frequency
- Log retention
- Whether third-party AI providers may store prompts

### 11.4 Quality decisions

- Target response times
- Acceptable speech-to-text quality
- Faithfulness rule for generated chapters
- Minimum test coverage for Stage-II

---

## 12. Current project maturity

| Area | Status |
|---|---|
| Problem and research | Complete enough for Stage-I |
| Academic design | Architecture, DFD, UML exist, with inconsistencies |
| UI design | Mobile screens exist in light and dark themes |
| Prototype | Hosted demo exists; branding and some settings differ from academic docs |
| Source code in this workspace | Not present |
| Approved implementation SRS | Not yet created |
| Evaluation results | Not available; paper lists them as future work |

The project is ready for requirements freeze and technical documentation. It is not yet ready for uncontrolled implementation.

---

## 13. Documentation principles for the next documents

1. Flutter mobile is the current client, for Android and iOS.
2. React web is future scope unless later approved.
3. The official name is Beyond Diary.
4. MVP follows the screen boards, at production quality.
5. Academic claims remain source material, not automatic implementation truth.
6. One canonical workflow, one schema, one API contract.
7. User original text remains the source of truth.
8. Missing decisions stay marked as open until answered.
9. Each document is reviewed before the next dependent document is written.

---

## 14. Recommended next action

Review this report and `03-open-decisions.md`.

Product decisions needed for the PRD are recorded in `03-open-decisions.md`. Document 01 (PRD) is the next deliverable. The exact launch language list remains open and must not be invented.
