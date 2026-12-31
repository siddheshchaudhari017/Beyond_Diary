# Sprint Backlog

Updated: 31 December 2026

**How to read this:** a task is ticked only after its checks have been run and passed. Unless a line says otherwise, status is **Pending** and testing is **Not run**. Status values: Pending, In Progress, Blocked, Testing, Completed, Needs Review.

Priority: **M** = Must, **S** = Should. "Depends" lists tasks or decisions. Module codes M1 to M14 come from the [feature breakdown](../01-requirements/04-feature-breakdown-structure.md). `TC`, `API` and `INT` codes are existing [test cases](../06-testing/24-test-cases.md).

**Every task that adds a private endpoint must also pass:** no token gives 401, another user's ID gives 404, and logs contain no diary text.

## Sprint 0: Analysis and planning

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria | Status / testing |
|---|---|---|---|---|---|---|---|
| [x] | S0-01 | Inspect repository and history | M | - | M14 | Structure and state recorded | Completed / checked |
| [x] | S0-02 | Read documents, synopsis, paper, slides | M | - | All | Requirements and conflicts listed | Completed / checked. Demo video not watched |
| [x] | S0-03 | Study both screen boards | M | - | All | Screens and gaps listed | Completed / checked |
| [x] | S0-04 | Study the Design Playbook | M | OD-05 | All | Guidelines added to UI guide | Completed / PDF received 31 Dec |
| [x] | S0-05 | Check AI models and package versions | M | - | M4 | Official sources recorded | Completed / checked |
| [x] | S0-06 | Prepare planning documents | M | S0-01 to 05 | All | Owner approves the plan | Completed / owner started Sprint 1 |

## Sprint 1: Project setup

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria | Status / testing |
|---|---|---|---|---|---|---|---|
| [x] | S1-01 | Record approved decisions and correct affected docs | M | Owner | All | Documents no longer contradict the decisions | Completed / searched for old model names |
| [x] | S1-02 | Add `.gitignore`, `.env.example`, README, folders | M | S1-01 | M14 | Matches doc 14; no secrets in Git | Completed / checked |
| [ ] | S1-03 | Install Android SDK on S: | M | - | M14 | `flutter doctor` passes for Android | **Blocked:** owner must accept the Android SDK licences |
| [ ] | S1-04 | Create Flutter app | M | S1-02, 03 | M14 | Runs on an Android device; analyser clean | **Blocked by S1-03.** Analyser clean, 10 tests pass; not yet built or run on Android |
| [x] | S1-05 | Create NestJS API and worker | M | S1-02 | M14 | Both start; `GET /health` returns 200 | Completed / both processes run; 25 tests pass |
| [x] | S1-06 | Local database with pgvector | M | OD-06 | M14 | A vector query succeeds | Completed / runs without Docker from `S:\dev\pg`, PostgreSQL 16. The Docker version is untested |
| [x] | S1-07 | Checked configuration | M | S1-05 | M14 | A missing or invalid setting stops startup with a clear message | Completed / tests and real start-up check |
| [ ] | S1-08 | Formatting, linting and CI | M | S1-04, 05 | M14 | Both projects pass; a deliberate fault fails | **Testing:** checks pass locally and fail on deliberate faults; the GitHub run needs a push |
| [ ] | S1-09 | Lock compatible versions | M | S1-04, 05 | M14 | Clean install and build from lock files | **In Progress:** server installs and builds; Android build waits for S1-03 |

## Sprint 2: Design system

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [x] | S2-01 | Colour, type and spacing tokens for each theme | M | OD-03, OD-04 | M14 | No raw colours in widgets; contrast tests pass |
| [x] | S2-02 | Theme switching and saving | M | S2-01 | M2 | Survives restart (TC-25) |
| [x] | S2-03 | Buttons, fields, cards, rows, chips | M | S2-01 | M14 | Widget tests in every theme |
| [x] | S2-04 | Loading, empty and error views | M | S2-03 | M14 | Retry works |
| [x] | S2-05 | Navigation and bottom bar | M | S2-03 | M14 | Five destinations; back button behaves correctly |
| [ ] | S2-06 | Artwork and icon set | M | OD-04 | M14 | Licences recorded; no placeholders unlisted |
| [x] | S2-07 | Component gallery with reference images | M | S2-03 | M14 | Owner approves both themes |
| [x] | S2-08 | Text prepared for translation | M | S1-04 | M2 | No fixed interface text in widgets |

## Sprint 3: Server and database foundation

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [x] | S3-01 | First migration with approved corrections | M | S1-06 | M14 | Runs on an empty database; constraints tested |
| [x] | S3-02 | Protect `raw_text` in the database | M | S3-01 | M5 | A direct SQL update is refused |
| [x] | S3-03 | Errors, validation, request IDs, safe logs | M | S1-05 | M14 | Error shape matches the contract; secret test values never appear in logs |
| [x] | S3-04 | Job queue and worker | M | S3-01 | M14 | Retry, duplicate protection and restart recovery pass |
| [x] | S3-05 | External service interfaces and fakes | M | S1-05 | M4 | Tests run with no keys |
| [x] | S3-06 | Two-user ownership test kit | M | S3-01 | M14 | Fails when an owner filter is removed |
| [x] | S3-07 | `/ready`, rate limits, API reference page | M | S3-03 | M14 | Not ready when the database is down (API-37) |

## Sprint 4: Accounts

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [x] | S4-01 | Register and log in with email | M | S3-01, OD-08 | M1 | API-01 to 03, TC-02, TC-31 pass; login error does not reveal whether an email exists |
| [x] | S4-02 | Token refresh, reuse detection, logout | M | S4-01 | M1 | API-04 to 06, TC-33 pass |
| [ ] | S4-03 | Google sign-in | M | OD-12 | M1 | TC-03 passes; false tokens rejected. **Mock only so far (D-41)** |
| [ ] | S4-04 | Apple sign-in | M | OD-07 | M1 | TC-32 passes on iPhone. **Mock only so far (D-41)** |
| [x] | S4-05 | Sign Up and Login screens | M | S2-03, S4-01 | M1 | Match board 2; keyboard does not cover fields |
| [x] | S4-06 | Secure token storage and route guards | M | S4-02 | M1 | TC-04, INT-12 pass; parallel requests cause one refresh |
| [x] | S4-07 | `GET` and `PATCH /me` | M | S4-02 | M2 | API-08 passes |
| [x] | S4-08 | Password reset and email verification | M | OD-10, OD-11 | M1 | Single-use expiring codes (D-38) |

## Sprint 5: Onboarding, Home, Settings, Profile

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S5-01 | Onboarding, with AI processing notice | M | S2-05 | M1 | Shown on first install only (TC-01) |
| [ ] | S5-02 | Home | M | S4-07, OD-20, OD-28 | M2 | Matches board; new user sees true zero values (TC-29). **Partly built in Sprint 4** |
| [ ] | S5-03 | Preferences API | M | S4-07 | M2 | Values validated and saved |
| [ ] | S5-04 | Settings and pickers | M | S5-03, OD-13, OD-19 | M2 | Every visible row works (TC-24, TC-25) |
| [ ] | S5-05 | Profile and Edit Profile | M | S4-07, OD-17, OD-18 | M2 | Changes remain after restart. **Profile partly built in Sprint 4** |

## Sprint 6: Capture

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S6-01 | Private file upload and download | M | S3-05 | M11 | API-22, 23 pass; public access refused |
| [ ] | S6-02 | Daily Prompt and text entry | M | S5-02 | M3 | Blank text refused (TC-06) |
| [ ] | S6-03 | Voice recording | M | S6-02 | M3 | Timer and stop work; calls and app switching do not lose audio |
| [ ] | S6-04 | Microphone permission | M | S6-03 | M3 | TC-34 passes |
| [ ] | S6-05 | Speech to text | M | S6-01, OD-02, OD-27 | M4 | INT-01 passes; empty result is a failure; language samples recorded |
| [ ] | S6-06 | Local draft | M | S6-02 | M3 | Text and audio survive app closure and network loss |
| [ ] | S6-07 | Profile and entry photos | S | S6-01 | M11 | TC-26 and INT-13 pass; photo location data removed |

## Sprint 7: AI preview and save

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S7-01 | Extraction prompt and structure check | M | OD-01, OD-21, OD-22 | M4 | Valid, invalid and repaired replies tested |
| [ ] | S7-02 | Unsupported-fact check | M | S7-01 | M4 | Invented names and events in the test set are not shown as facts |
| [ ] | S7-03 | Preview endpoint | M | S7-01 | M4 | API-09 to 11 and TC-05 pass; no entry is created |
| [ ] | S7-04 | Manual path when AI fails | M | S7-03 | M4 | TC-10 and INT-07 pass |
| [ ] | S7-05 | Preview screen | M | S7-03 | M4 | Edit, save and discard work (TC-07, TC-08) |
| [ ] | S7-06 | Save transaction | M | S7-03 | M5 | API-12 to 16, API-19 and TC-35 pass; two simultaneous saves make one entry |
| [ ] | S7-07 | Streak, XP and badges on save | M | S7-06, D-19 | M9 | TC-18 and TC-39 pass, including midnight and timezones |
| [ ] | S7-08 | AI quality sample | M | S7-02 | M4 | Hand-checked results reported for each launch language |

## Sprint 8: Journal and progress screens

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S8-01 | Journal list | M | S7-06 | M5 | API-17 passes; no repeats or gaps while paging |
| [ ] | S8-02 | Entry detail, original text, edit, bookmark | M | S8-01 | M5 | API-15, API-18, TC-09, TC-30, TC-36 pass |
| [ ] | S8-03 | Calendar | M | S8-01, OD-21 | M5 | TC-11 passes; month edges and leap years tested |
| [ ] | S8-04 | Milestones | M | S7-06, OD-16 | M5 | TC-12 passes |
| [ ] | S8-05 | Streaks and Achievements | M | S7-07 | M9 | Progress matches the server |
| [ ] | S8-06 | Delete an entry | S | OD-24 | M5 | Files, vector and milestone also removed; only if approved |

## Sprint 9: Search

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S9-01 | Embedding job | M | S7-06 | M6 | INT-02 passes; unchanged text is not sent again |
| [ ] | S9-02 | Semantic search | M | S9-01 | M6 | TC-13, TC-14, API-20 pass; small diary beside large data still gets results |
| [ ] | S9-03 | Keyword fallback | M | S9-02 | M6 | TC-37, API-21 pass; `%` is treated as text |
| [ ] | S9-04 | Search screen | M | S9-02 | M6 | Result opens the entry |
| [ ] | S9-05 | Missing-embedding sweeper | M | S9-01 | M6 | INT-08 passes |
| [ ] | S9-06 | Search quality sample | M | S9-02 | M6 | Results reported on a labelled synthetic diary |

## Sprint 10: Biography

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S10-01 | Memory selection and chapter planning | M | S9-02, D-23 | M8 | Same input gives the same plan |
| [ ] | S10-02 | Chapter generation job | M | S10-01 | M8 | INT-03, TC-17 pass; sources stored |
| [ ] | S10-03 | Chapter support check | M | S10-02 | M8 | Unsupported chapter rejected; previous one kept |
| [ ] | S10-04 | Protect edited chapters | M | S10-02 | M8 | TC-38, INT-09 pass, including edits made while the job runs |
| [ ] | S10-05 | Book, Chapter and editor screens | M | S10-02, OD-15, OD-23 | M8 | TC-16, API-24 to 26, TC-42 pass; match boards |
| [ ] | S10-06 | Regenerate | M | S10-04 | M8 | Overwriting an edit needs confirmation |

## Sprint 11: Reminders

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S11-01 | Scheduler | M | S5-03 | M10 | One reminder per channel per local day, including clock changes |
| [ ] | S11-02 | Email | M | OD-11 | M10 | Contains no diary text; can be turned off |
| [ ] | S11-03 | Push and device tokens | M | D-18 | M10 | TC-19, INT-04 pass; token removed on logout |
| [ ] | S11-04 | Notification opens capture | S | S11-03 | M10 | Works from closed, background and signed-out states |

## Sprint 12: Insights, Mood, Mentor

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S12-01 | Insight figures and screen | M | S8-01, OD-23 | M7 | Figures come from the database; TC-15 passes |
| [ ] | S12-02 | Mood Tracker | M | OD-21 | M7 | Days without entries are gaps, not guesses |
| [ ] | S12-03 | AI insight text | M | S12-01 | M7 | Cannot change figures; failure keeps the last text |
| [ ] | S12-04 | AI Mentor | S | S9-02, D-26 | M7 | TC-28, API-36 pass; approved crisis response shown |

## Sprint 13: Premium and privacy

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S13-01 | Purchase, verify, restore | M | D-28 | M12 | TC-40, API-32 pass in store test mode |
| [ ] | S13-02 | Renewal, refund and expiry updates | M | S13-01 | M12 | Each changes access correctly |
| [ ] | S13-03 | Biography PDF | M | S10-02 | M12 | Emoji and launch languages display correctly |
| [ ] | S13-04 | Premium gate, export and print | M | S13-01, 03, OD-14 | M12 | TC-20, TC-21, API-27, 28, INT-05 pass |
| [ ] | S13-05 | Free data export | M | S6-01 | M2 | TC-22, API-29, INT-10 pass |
| [ ] | S13-06 | Account deletion | M | S6-01, D-24 | M2 | TC-23, API-30, 31, INT-06 pass; running jobs stop |

## Sprint 14: Magical features

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S14-01 | Memory Time Machine | S | S8-01 | M13 | TC-27, API-34 pass; 29 February handled |
| [ ] | S14-02 | Future Letter | S | S4-02 | M13 | TC-41, API-35 pass |
| [ ] | S14-03 | Share Your Story | S | S10-05 | M13 | Shares only what the user selected |
| [ ] | S14-04 | Voice Podcast | S | OD-26 | M13 | Uses only the owner's memories; failure is shown |
| [ ] | S14-05 | Biography Movie | S | OD-26 | M13 | As above; or deferred in writing |

## Sprint 15: Integration and quality

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S15-01 | Full regression, API and integration run | M | All | All | Every case has a real result |
| [ ] | S15-02 | Security review | M | All | All | T2, T3, T6 and T10 pass; logs clean (TC-43) |
| [ ] | S15-03 | Speed and load measurement | M | D-20 | M14 | Results compared with approved targets |
| [ ] | S15-04 | Accessibility and device check | M | All | All | Both themes, large text, screen reader |
| [ ] | S15-05 | User acceptance testing | M | S15-01 | All | UAT-01 to 17 signed by team and guide |

## Sprint 16: Deployment

| Done | ID | Task | Pri | Depends | Module | Acceptance criteria |
|---|---|---|---|---|---|---|
| [ ] | S16-01 | Containers, staging and production | M | D-12 | M14 | HTTPS; secrets outside Git |
| [ ] | S16-02 | Backup and restore drill | M | S16-01 | M14 | A real restore succeeds |
| [ ] | S16-03 | Monitoring and alerts | M | S16-01 | M14 | A test failure raises an alert |
| [ ] | S16-04 | Store listings and privacy forms | M | D-27 | M14 | AI processing and deletion disclosed |
| [ ] | S16-05 | Release and smoke test | M | S16-01 to 04 | M14 | Doc 29 checks pass; rollback rehearsed |
