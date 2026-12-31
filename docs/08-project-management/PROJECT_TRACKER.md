# Project Tracker

Updated: 31 December 2026

**Current stage:** Sprint 5 completed. Sprint 6 waits for approval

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
| 6 Capture | 0 | 7 | Pending |
| 7 AI preview and save | 0 | 8 | Pending |
| 8 Journal and progress | 0 | 6 | Pending |
| 9 Search | 0 | 6 | Pending |
| 10 Biography | 0 | 6 | Pending |
| 11 Reminders | 0 | 4 | Pending |
| 12 Insights, Mood, Mentor | 0 | 4 | Pending |
| 13 Premium and privacy | 0 | 6 | Pending |
| 14 Magical features | 0 | 5 | Pending |
| 15 Quality | 0 | 5 | Pending |
| 16 Deployment | 0 | 5 | Pending |
| **Total** | **36** | **105** | |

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

The other 13 board screens are drawn as reusable views with sample data. They are visible only in the development gallery. Their tasks in Sprints 6 to 12 stay open until the features work.

## Blocked in later sprints

| Item | Waiting for |
|---|---|
| All iOS checks | Mac or cloud Mac, Apple account, iPhone (D-32) |
