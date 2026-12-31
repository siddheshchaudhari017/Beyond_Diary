# Document 02 — Software Requirement Specification (SRS)

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary — A Personal Biography Generator |
| Document status | Approved for user-story drafting |
| Date | 30 December 2026 |
| Depends on | Approved PRD `docs/01-requirements/01-prd.md` |
| Clients | Flutter apps for Android and iOS |
| Backend | NestJS on Node.js |

This SRS translates the approved PRD into software requirements. Numeric limits that the team has not set are marked **TBD**. They are not invented.

---

## 1. Introduction

### 1.1 Purpose

This document specifies functional, non-functional, interface, security, performance, and environment requirements for Beyond Diary so that design, implementation, and testing share one contract.

### 1.2 Scope

The software comprises:

1. Flutter mobile applications for Android and iOS
2. NestJS REST API
3. PostgreSQL with pgvector
4. Cloudflare R2 private object storage
5. Background jobs for reminders, biography updates, and other asynchronous work
6. Integrations with Whisper and a language model on Groq (D-29, D-30), Cohere embeddings, email delivery, and mobile store billing

### 1.3 Definitions

| Term | Meaning |
|---|---|
| Entry | One user recording of a day or moment |
| Raw text | Original typed or transcribed user text |
| Refined text | AI-assisted, user-reviewed version of an entry |
| Memory | Structured, searchable record derived from a saved entry |
| Chapter | Biography section generated from memories |
| Preview | Mandatory review step before an entry is saved |
| Premium | Active subscription that unlocks local biography export |
| Owner | Authenticated user who created the data |

### 1.4 References

- PRD: `docs/01-requirements/01-prd.md`
- Decision log: `docs/00-inception/03-open-decisions.md`
- Stage-I synopsis, paper, PPT, and screen boards

---

## 2. Overall system description

### 2.1 Product perspective

```text
Flutter Android / iOS
        |
        | HTTPS + JWT
        v
NestJS API
   |        |         |          |
   v        v         v          v
PostgreSQL  R2     AI APIs    Jobs / Email / Store billing
+ pgvector       Whisper
                 Groq
                 Cohere
```

The mobile apps never hold Whisper, Groq, Cohere, or R2 secret keys.

### 2.2 User classes

| Class | Description |
|---|---|
| Guest | Can view onboarding, sign up, and log in |
| Authenticated user | Can use diary, search, biography, settings, and magical features |
| Premium user | Authenticated user with an active subscription for local biography export |

There is no admin user class in this release.

### 2.3 Operating environment

| Component | Requirement |
|---|---|
| Mobile OS | Current production Android and iOS versions supported by the chosen Flutter SDK. Exact minimum OS versions: **TBD** |
| Network | Internet required for auth, AI, sync, search, and export |
| Device | Microphone required for voice entry; camera/gallery required for photo memories; notification permission required for device reminders |
| Backend | Publicly reachable HTTPS API |
| Database | Managed or production PostgreSQL with pgvector |
| Files | Private Cloudflare R2 buckets |

### 2.4 Design constraints

- Mobile UI follows the approved screen boards, in light and dark presentation.
- Product name in UI and stores is Beyond Diary.
- React web is out of scope.
- Review before save is mandatory.
- Biography update after save is asynchronous.
- Local biography export is Premium-gated.
- Launch language list is **TBD**. The system must support multilingual high-accuracy processing.

### 2.5 Assumptions and dependencies

- Users can obtain microphone, notification, and media permissions.
- Third-party AI services are available over the internet.
- Store billing can report subscription state to the backend.
- Email delivery is available in production.

---

## 3. Functional requirements

Each requirement is testable. Priority matches the PRD: Must or Should.

### 3.1 Authentication and session

| ID | Requirement | Priority |
|---|---|---|
| FR-AUTH-01 | The system shall allow registration with name, email, and password. | Must |
| FR-AUTH-02 | The system shall allow login with email and password. | Must |
| FR-AUTH-03 | The system shall allow Google Sign-In on Android and iOS. | Must |
| FR-AUTH-04 | The system shall allow Sign in with Apple on iOS, and on Android where supported by the chosen implementation. | Must |
| FR-AUTH-05 | The API shall issue a short-lived access token and a refresh token after successful authentication. | Must |
| FR-AUTH-06 | The Flutter apps shall store tokens in platform secure storage. | Must |
| FR-AUTH-07 | The system shall reject invalid credentials and expired or revoked sessions. | Must |
| FR-AUTH-08 | The user shall be able to log out, which invalidates the local session. | Must |
| FR-AUTH-09 | Passwords shall be stored only as a salted hash. | Must |

### 3.2 Onboarding and profile

| ID | Requirement | Priority |
|---|---|---|
| FR-ONB-01 | A first-time install shall show onboarding before account creation. | Must |
| FR-PRF-01 | The user shall be able to view profile details, streak, entry count, and milestone count. | Must |
| FR-PRF-02 | The user shall be able to edit profile information. | Must |
| FR-PRF-03 | The profile shall show account type Free or Premium. | Must |
| FR-PRF-04 | The user shall be able to attach or change a profile photo. | Should |

### 3.3 Preferences and settings

| ID | Requirement | Priority |
|---|---|---|
| FR-SET-01 | The user shall be able to set daily reminder time. | Must |
| FR-SET-02 | The user shall be able to set reminder sound. | Must |
| FR-SET-03 | The user shall be able to set preferred language. | Must |
| FR-SET-04 | The user shall be able to set theme, including Cartoon Theme. | Must |
| FR-SET-05 | The user shall be able to enable or disable backup and sync. | Must |
| FR-SET-06 | The user shall be able to open privacy and security settings. | Must |
| FR-SET-07 | The user shall be able to request export of personal data. | Must |
| FR-SET-08 | The user shall be able to delete the account. | Must |

### 3.4 Capture

| ID | Requirement | Priority |
|---|---|---|
| FR-CAP-01 | The user shall be able to start an entry from Home and from the centre add action. | Must |
| FR-CAP-02 | The add-entry flow shall present the guided prompts shown on the screens. | Must |
| FR-CAP-03 | The user shall be able to submit a text entry. | Must |
| FR-CAP-04 | The user shall be able to record a voice entry. | Must |
| FR-CAP-05 | The recording screen shall show listening state and elapsed time. | Must |
| FR-CAP-06 | Voice audio shall be sent to the backend for transcription. The app shall not call Whisper directly. | Must |
| FR-CAP-07 | The system shall accept entries in supported languages. | Must |
| FR-CAP-08 | The user shall be able to attach photos or other allowed media to an entry. | Should |

### 3.5 AI processing and preview

| ID | Requirement | Priority |
|---|---|---|
| FR-AI-01 | The backend shall transcribe voice input to text. | Must |
| FR-AI-02 | The backend shall extract events, emotions, achievements, challenges, learnings, people, and milestone indicators from the entry. | Must |
| FR-AI-03 | The backend shall produce refined text while retaining raw text. | Must |
| FR-AI-04 | The app shall show a preview with text, mood, category, and bookmark controls. | Must |
| FR-AI-05 | The user shall be able to edit preview fields before save. | Must |
| FR-AI-06 | The system shall not persist the entry as a memory until the user confirms save. | Must |
| FR-AI-07 | If AI processing fails, the user shall be able to retry or save/edit manually. Exact fallback UX is specified in LLD. | Must |
| FR-AI-08 | AI output shall not introduce events absent from the user's input. | Must |

### 3.6 Memory storage and timeline

| ID | Requirement | Priority |
|---|---|---|
| FR-MEM-01 | A saved entry shall store raw text, refined text, input type, date/time, mood, category, bookmark, and milestone flag. | Must |
| FR-MEM-02 | The system shall generate and store a Cohere embedding for each saved memory. | Must |
| FR-MEM-03 | Journal shall list the owner's entries in reverse chronological order. | Must |
| FR-MEM-04 | Calendar shall show days that contain entries and mood indicators. | Must |
| FR-MEM-05 | The user shall be able to open an entry from journal or calendar. | Must |
| FR-MEM-06 | The user shall be able to bookmark or unbookmark an entry. | Must |
| FR-MEM-07 | The user shall be able to edit a saved entry. Re-embedding is required after text changes. | Must |
| FR-MEM-08 | Milestones shall be listable with title and date. | Must |

### 3.7 Search

| ID | Requirement | Priority |
|---|---|---|
| FR-SEA-01 | The user shall be able to search by keyword. | Must |
| FR-SEA-02 | The user shall be able to search with a natural-language query. | Must |
| FR-SEA-03 | Semantic search shall use pgvector similarity over the owner's embeddings. | Must |
| FR-SEA-04 | Search results shall never include another user's memories. | Must |
| FR-SEA-05 | Selecting a result shall open the corresponding entry. | Must |

### 3.8 Insights, mood, and mentor

| ID | Requirement | Priority |
|---|---|---|
| FR-INS-01 | The system shall provide period insights for mood, activity, learnings, and achievements. | Must |
| FR-INS-02 | The mood tracker shall show mood over a selected period and a summary. | Must |
| FR-INS-03 | AI Mentor shall answer or summarise using only the owner's memories. | Should |
| FR-INS-04 | Insight generation may be asynchronous and shall remain user-scoped. | Must |

### 3.9 Biography

| ID | Requirement | Priority |
|---|---|---|
| FR-BIO-01 | The user shall be able to open the biography book and see chapter, page, and completion indicators. | Must |
| FR-BIO-02 | The user shall be able to read a chapter. | Must |
| FR-BIO-03 | The user shall be able to edit chapter content. | Must |
| FR-BIO-04 | After a successful entry save, the backend shall enqueue a biography update job. | Must |
| FR-BIO-05 | Chapter generation shall use retrieved memories belonging to the owner. | Must |
| FR-BIO-06 | Generated chapters shall remain faithful to stored memories. | Must |
| FR-BIO-07 | Biography style and language preferences shall influence generation. | Must |

### 3.10 Gamification

| ID | Requirement | Priority |
|---|---|---|
| FR-GAM-01 | Saving an entry shall update streak according to consecutive-day rules. | Must |
| FR-GAM-02 | Saving an entry shall award XP and update level. Exact XP values: **TBD**. | Must |
| FR-GAM-03 | The system shall unlock achievements when their conditions are met. | Must |
| FR-GAM-04 | Home, streaks, and achievements screens shall display current progress. | Must |

### 3.11 Reminders

| ID | Requirement | Priority |
|---|---|---|
| FR-REM-01 | The backend shall schedule reminders from the user's configured time. | Must |
| FR-REM-02 | The system shall send a device notification for the reminder. | Must |
| FR-REM-03 | The system shall send an email reminder. | Must |
| FR-REM-04 | A reminder shall deep-link or otherwise lead the user into the entry flow. | Should |

### 3.12 Export, print, and Premium

| ID | Requirement | Priority |
|---|---|---|
| FR-EXP-01 | The user shall be able to read the biography in the app without a subscription. | Must |
| FR-EXP-02 | Local PDF biography export shall require an active Premium subscription. | Must |
| FR-EXP-03 | Print Your Book shall require an active Premium subscription. | Must |
| FR-EXP-04 | If the user is not Premium, the app shall present the subscription path and shall not write the biography file to local storage. | Must |
| FR-EXP-05 | The backend shall verify subscription status before generating a local-export artefact. | Must |
| FR-EXP-06 | Personal data export from Settings shall remain available without using the Premium biography-export gate. | Must |
| FR-EXP-07 | Subscription purchase and restore shall use Google Play and Apple App Store billing. | Must |

### 3.13 Magical features

| ID | Requirement | Priority |
|---|---|---|
| FR-MAG-01 | AI Biography Movie shall generate a cinematic recap from the owner's memories. | Should |
| FR-MAG-02 | Voice Podcast shall provide audio playback of the owner's story. | Should |
| FR-MAG-03 | Memory Time Machine shall retrieve the owner's entries for the same calendar day in previous years. | Should |
| FR-MAG-04 | Future Letter shall allow the owner to create, store, and later read a letter. | Should |
| FR-MAG-05 | Share Your Story shall invoke the OS share flow with user-selected highlights. | Should |
| FR-MAG-06 | Magical-feature generation shall be user-scoped and shall not invent unsupported life events. | Must |

### 3.14 Media

| ID | Requirement | Priority |
|---|---|---|
| FR-MED-01 | The backend shall issue short-lived signed upload and download URLs for R2 objects. | Must |
| FR-MED-02 | Media objects shall be private by default. | Must |
| FR-MED-03 | The database shall store object keys and metadata, not public permanent URLs. | Must |
| FR-MED-04 | Allowed media types and size limits: **TBD**. | Must |

---

## 4. Non-functional requirements

### 4.1 Performance

Stage-I required processing "within a reasonable time." Exact budgets are **TBD**. Until numbers are set, the system shall:

| ID | Requirement |
|---|---|
| NFR-PERF-01 | Non-AI reads such as Home, Journal, and Chapter view shall not wait on biography regeneration. |
| NFR-PERF-02 | Voice transcription, AI preview, search, and export shall run asynchronously where needed and show progress in the app. |
| NFR-PERF-03 | Search shall query pgvector with user scoping and shall not scan other users' memories. |
| NFR-PERF-04 | Biography update after save shall not block the save confirmation. |

### 4.2 Reliability

| ID | Requirement |
|---|---|
| NFR-REL-01 | A confirmed save shall be durable in PostgreSQL before the app treats the entry as stored. |
| NFR-REL-02 | Failed AI jobs shall be retryable and shall not corrupt the saved entry. |
| NFR-REL-03 | Embedding or biography job failure shall leave the saved entry intact. |
| NFR-REL-04 | The API shall be deployable to more than one instance without depending on in-memory session state. |

### 4.3 Scalability

| ID | Requirement |
|---|---|
| NFR-SCA-01 | API, database, object storage, and workers shall be separable so each can scale independently. |
| NFR-SCA-02 | Vector search shall use pgvector indexes suitable for growth in memories. |
| NFR-SCA-03 | Large media upload and download shall use signed URLs rather than proxying all bytes through the API where practical. |

### 4.4 Usability and accessibility

| ID | Requirement |
|---|---|
| NFR-UX-01 | Core flows shall match the approved screen boards. |
| NFR-UX-02 | The app shall support the light and dark presentations shown on the boards. |
| NFR-UX-03 | Interactive controls shall have accessible names. |
| NFR-UX-04 | Error states shall tell the user what failed and whether retry is possible. |

### 4.5 Availability and operability

| ID | Requirement |
|---|---|
| NFR-OPS-01 | Production shall not depend on a developer machine. |
| NFR-OPS-02 | Health checks shall exist for API, database, and job processing. |
| NFR-OPS-03 | Failures in auth, AI, storage, billing, and export shall be logged without writing raw diary text or tokens to logs. |

### 4.6 Localisation

| ID | Requirement |
|---|---|
| NFR-L10N-01 | The architecture shall support multiple languages for UI preference, capture, transcription, extraction, search, and generation. |
| NFR-L10N-02 | High-accuracy multilingual retrieval shall use Cohere `embed-v4.0`. |
| NFR-L10N-03 | The v1 language pack is **TBD**. |

---

## 5. External interface requirements

### 5.1 User interfaces

- Flutter screens corresponding to PRD screens 1–18 and the extra features
- OS permission dialogs for microphone, notifications, photos, and billing
- OS share sheet for Share Your Story
- Local file save flow for Premium biography export

### 5.2 Hardware interfaces

| Device capability | Use |
|---|---|
| Microphone | Voice entry and any podcast recording if later required |
| Speaker | Voice playback, podcast, reminder sound |
| Camera / gallery | Profile photo and entry media |
| Secure storage | Tokens |
| Local storage | Premium biography files after entitlement check |

### 5.3 Software interfaces

| Interface | Direction | Purpose |
|---|---|---|
| NestJS HTTPS API | App ↔ backend | All product operations |
| PostgreSQL + pgvector | Backend ↔ database | Records, jobs metadata, embeddings |
| Cloudflare R2 | App ↔ R2 via signed URL; backend signs | Private media and export files |
| Whisper on Groq (D-30) | Backend → Groq | Speech-to-text |
| Groq language model (D-29) | Backend → Groq | Extraction, refinement, generation, insights, mentor |
| Cohere embed-v4.0 | Backend → Cohere | Memory and query embeddings |
| Email provider | Backend → email | Reminder and account email |
| Google / Apple identity | App ↔ identity provider; backend verifies | Social login |
| Google Play / App Store billing | App ↔ store; backend verifies | Premium subscription |
| Push notification service | Backend → device | Reminder notifications. Exact push provider: **TBD** |

### 5.4 Communication

- All app-to-backend traffic shall use HTTPS.
- Authenticated endpoints shall require a valid access token.
- API payloads shall be JSON except for direct signed uploads to R2.

---

## 6. System constraints

| ID | Constraint |
|---|---|
| CON-01 | AI provider keys remain on the backend. |
| CON-02 | One user's data shall not be used to answer another user's request. |
| CON-03 | Original user text is retained and is the factual source. |
| CON-04 | The system shall follow Google Play and Apple App Store rules for subscriptions and Sign in with Apple. |
| CON-05 | Third-party API licences and terms of use shall be followed. |
| CON-06 | Deployment vendor is undecided; the architecture shall remain cloud-portable. |

---

## 7. Security requirements

Detailed controls belong in the security design document. The SRS requires at least:

| ID | Requirement |
|---|---|
| SR-01 | Every diary, search, biography, media, and export API shall authorize the owner. |
| SR-02 | Access tokens shall expire. Refresh tokens shall be revocable. Exact lifetimes: **TBD**. |
| SR-03 | Passwords shall be hashed with a modern adaptive algorithm. Algorithm choice: **TBD** in security design. |
| SR-04 | R2 buckets shall not be publicly readable. |
| SR-05 | Signed URLs shall expire. Exact TTL: **TBD**. |
| SR-06 | Input shall be validated on the backend. |
| SR-07 | The API shall rate-limit authentication and AI-triggering endpoints. Limits: **TBD**. |
| SR-08 | Account deletion shall remove or irreversibly schedule removal of the user's memories, media, and biography. |
| SR-09 | Logs shall not contain passwords, tokens, raw audio, or full diary text. |
| SR-10 | Premium export shall be enforced on the backend, not only in the UI. |

---

## 8. Performance requirements

Numeric SLOs were not defined in the source materials or later decisions. The following are therefore **TBD** and must be set before performance testing:

| Metric | Target |
|---|---|
| API read latency for Home / Journal | TBD |
| Preview generation time after capture | TBD |
| Search latency | TBD |
| Biography job completion time | TBD |
| Concurrent users at launch | TBD |

Until those numbers exist, NFR-PERF-01 to NFR-PERF-04 remain the binding performance requirements.

---

## 9. Hardware and software requirements

### 9.1 Development

| Item | Requirement |
|---|---|
| Workstation | Stage-I minimum: Intel Core i5 or equivalent, 8 GB RAM, 256 GB storage |
| Mobile test devices | Android phone and iOS phone |
| Microphone | Required |
| Flutter SDK | Current stable version selected at project setup |
| Node.js | Current LTS selected at project setup |
| PostgreSQL | Version that supports the chosen pgvector release |
| Local email testing | MailHog remains acceptable for development only |

### 9.2 Production

| Item | Requirement |
|---|---|
| API hosting | Public cloud, vendor **TBD** |
| Database | Production PostgreSQL with pgvector |
| Files | Cloudflare R2 |
| Secrets | Environment or secret manager, never committed |
| Mobile distribution | Google Play and Apple App Store |

### 9.3 End-user device

| Item | Requirement |
|---|---|
| Phone | Android or iOS smartphone |
| Internet | Required |
| Microphone | Required for voice entry |
| Free storage | Required for Premium local biography export |

---

## 10. Data requirements

The system stores user-generated data only. No training dataset is required.

Major data groups:

- Account and identity links
- Preferences and reminder settings
- Entries and memories, including raw and refined text
- Embeddings and model metadata
- Milestones, insights, chapters
- Gamification state
- Media object keys
- Subscription entitlement
- Future letters and other magical-feature artefacts

Backup frequency and retention period remain **TBD**.

---

## 11. Requirements still open

| ID | Item | Impact |
|---|---|---|
| TBD-01 | Launch language list | Localisation test scope |
| TBD-02 | Minimum Android / iOS versions | Device support matrix |
| TBD-03 | Password policy and token lifetimes | Auth implementation |
| TBD-04 | Media type and size limits | Upload validation |
| TBD-05 | XP values and streak timezone rules | Gamification |
| TBD-06 | Performance SLOs | Performance testing |
| TBD-07 | Push notification provider | Reminder implementation |
| TBD-08 | Cloud host | Deployment guide |
| TBD-09 | Backup and retention periods | Privacy and operations |

---

## 12. SRS approval checklist

Approve this SRS if:

1. Functional requirements cover the approved PRD scope
2. TBD items are acceptable to leave for later design documents
3. Security and Premium enforcement are correctly placed on the backend
4. Flutter, NestJS, pgvector, Cohere, Whisper, Groq, and R2 are the accepted interfaces

After approval, the next document is **Document 03 — User Stories and Acceptance Criteria**.
