# Project Tracker

Updated: 31 December 2026

**Current stage:** every sprint is built as far as this computer allows. What is left needs the owner: accounts, keys, phones, a host and approvals

Task details and acceptance criteria are in [SPRINT_BACKLOG.md](SPRINT_BACKLOG.md). Update both files together.

## Progress

| Sprint | Completed | Total | Status |
|---|---|---|---|
| 0 Analysis and planning | 6 | 6 | Completed |
| 1 Project setup | 5 | 9 | In Progress |
| 2 Design system | 7 | 8 | Artwork missing |
| 3 Server and database | 7 | 7 | Completed |
| 4 Accounts | 6 | 8 | Real Google and Apple sign-in left for the end |
| 5 Onboarding, Home, Settings | 5 | 5 | Completed |
| 6 Capture | 6 | 7 | Real speech to text needs a Groq key |
| 7 AI preview and save | 7 | 8 | AI quality sample needs a Groq key |
| 8 Journal and progress | 6 | 6 | Completed |
| 9 Search | 5 | 6 | Search quality sample needs a Cohere key |
| 10 Biography | 6 | 6 | Completed |
| 11 Reminders | 2 | 4 | Email done; phone notifications need Firebase |
| 12 Insights, Mood, Mentor | 3 | 4 | Crisis wording needs approval |
| 13 Premium and privacy | 4 | 6 | Real store payments need store accounts |
| 14 Magical features | 5 | 5 | Completed |
| 15 Quality | 1 | 5 | Needs phones, targets and people |
| 16 Deployment | 0 | 5 | Files ready; no host chosen |
| **Total** | **81** | **105** | |

## Sprint 1

- [x] S1-01 Decisions recorded and documents corrected
- [x] S1-02 Repository files and folders
- [ ] S1-03 Android SDK: **Blocked**, owner must accept the licences
- [ ] S1-04 Flutter app: tests pass; **Blocked** from running on Android by S1-03
- [x] S1-05 API and worker
- [x] S1-06 Local database: portable PostgreSQL 16 on S:, no Docker
- [x] S1-07 Checked configuration
- [ ] S1-08 Automated checks: **Testing**, pass locally; GitHub run needs a push
- [ ] S1-09 Locked versions: **In Progress**, Android build remains

## Sprint 2

- [x] S2-01 Tokens: dark palette uses the recommended option (D-35)
- [x] S2-02 Theme switching and saving
- [x] S2-03 Buttons, fields, cards, rows, chips
- [x] S2-04 Loading, empty and error views
- [x] S2-05 Navigation and bottom bar
- [ ] S2-06 Artwork and icons: icons and font done; **Blocked** on original artwork (OD-04)
- [x] S2-07 Gallery with reference images
- [x] S2-08 Text prepared for translation

## Sprint 3

- [x] S3-01 First migration, with approved corrections
- [x] S3-02 `raw_text` protected in the database
- [x] S3-03 Errors, validation, request IDs, safe logs
- [x] S3-04 Job queue and worker
- [x] S3-05 Interfaces and fakes for outside services
- [x] S3-06 Two-user ownership test kit
- [x] S3-07 `/ready`, rate limit, API reference page

## Sprint 4

- [x] S4-01 Register and log in
- [x] S4-02 Token refresh, reuse detection, logout
- [ ] S4-03 Google sign-in: mock only (D-41)
- [ ] S4-04 Apple sign-in: mock only (D-41); also needs iOS
- [x] S4-05 Sign Up and Login screens
- [x] S4-06 Secure token storage and route guards
- [x] S4-07 `GET` and `PATCH /me`
- [x] S4-08 Password reset and email verification

## Sprint 5

- [x] S5-01 Onboarding, with the AI and privacy notice
- [x] S5-02 Home, using board 2's design
- [x] S5-03 Preferences API
- [x] S5-04 Settings and pickers
- [x] S5-05 Profile and Edit Profile

## Sprints 6 to 16: what is still open

A tick means that the automated tests pass here, with stand-ins for outside services. Nothing has run on a phone.

| Task | State | Needed |
|---|---|---|
| S6-05 Speech to text | Built; tested with a stand-in | Groq key, real recordings |
| S7-08 AI quality sample | Not run | Groq key, someone to judge the results |
| S9-06 Search quality sample | Not run. Without a key, search compares words only and says so | Cohere key |
| S11-03 Push | The server part is built and tested | Firebase project, then the app part |
| S11-04 Notification opens capture | Not built | Firebase project, a phone |
| S12-04 AI mentor | Built and tested | Approval of the crisis wording; a Groq key for real answers |
| S13-01, 02 Store payments | Only test purchases work. Checking real receipts, renewals and refunds is not built | Play and Apple accounts, product ID |
| S15-01 Full regression | All automated suites pass; many cases also need a phone | Android SDK, phones |
| S15-03 Speed | Measured on this computer only | Approved targets, a host |
| S15-04 Accessibility and devices | Automated checks pass in three themes | Phones with TalkBack and VoiceOver |
| S15-05 User acceptance | Not started | Team and guide |
| S16-01 Hosting | Image, example and CI job are written; Docker is not installed here, so **not run** | Host, domain |
| S16-02 Backup drill | Scripts work, and a local restore succeeded | Repeat on the host |
| S16-03 Alerts | Addresses to watch exist (Doc 31) | Host, someone to alert |
| S16-04, 05 Stores and release | Drafts in [STORE_LISTING_DRAFT.md](STORE_LISTING_DRAFT.md) | Store accounts, legal review |

## Blocked in later sprints

| Item | Waiting for |
|---|---|
| All iOS checks | Mac or cloud Mac, Apple account, iPhone (D-32) |
