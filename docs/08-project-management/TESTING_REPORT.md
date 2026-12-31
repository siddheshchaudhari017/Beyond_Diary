# Testing Report

Updated: 31 December 2026

## Sprint 1 results

Windows 11, Node 24.12.0, Flutter 3.50.3.

| Check | Result |
|---|---|
| API unit tests | 23 passed |
| API endpoint tests | 2 passed |
| API types, lint, formatting, build | Passed |
| Flutter tests | 10 passed |
| Flutter analyser and formatting | Passed |
| API and worker start; `/health` returns 200 | Passed |
| Missing settings stop both processes | Passed |
| API and worker watch modes run together | Passed |
| Deliberate faults make lint, tests and analyser fail | Passed |
| Database vector test | **Not run:** no Docker |
| Android build and run | **Not run:** no Android SDK |
| Checks on GitHub | **Not run:** not pushed |

## Sprint 2 results

Same computer. All 154 Flutter tests pass, 10 of which compare reference images.

| Check | Result |
|---|---|
| Text contrast 4.5:1, control outlines 3:1, both themes | Passed |
| Theme changes and survives a restart of the app widget (TC-25) | Passed in a widget test; **not run** on a phone |
| Components, retry, duplicate taps, failed work, both themes | Passed |
| 320-wide phone, double text size, tablet landscape, long names | Passed |
| Simulated keyboard, portrait and landscape | Passed; **not run** with a real keyboard |
| Touch target size and labels | Passed |
| Right-to-left order, reduced motion | Passed for the entry card and choice chips |
| Tabs, Add, Back | Passed |
| Analyser, formatting, locked packages | Passed |
| Android or iOS app, TalkBack, VoiceOver | **Not run:** no Android SDK, no Mac |

Fault found and fixed: the Add button stretched the bottom bar over the whole screen. A test now checks the bar's height.

## Sprint 3 results

PostgreSQL 16.15 with pgvector 0.8.6 on this computer. The project's target is PostgreSQL 17, which GitHub's checks use once the code is pushed.

| Check | Result |
|---|---|
| Unit tests | 30 passed |
| API tests | 14 passed |
| Database and job tests | 20 passed |
| Types, lint, formatting, build, package audit | Passed |
| Real API and worker, database stopped and restarted | Both stay up; `/ready` gives 503, then 200 (API-37) |
| Deliberate faults: owner filter removed, message logged, `raw_text` trigger disabled, job sent outside its transaction | Each was caught by a test |
| Crash recovery | Passed by simulating a silent worker; **not run** by killing a worker in mid-job |
| PostgreSQL 17, Docker, GitHub checks | **Not run** |

## Sprint 4 results

Same computer, PostgreSQL 16.15.

| Check | Result |
|---|---|
| Server: unit, API and database tests | 35, 14 and 42 passed |
| Server: types, lint, formatting, package audit, table types | Passed |
| App tests, both themes, 14 of them comparing reference images | 190 passed |
| App analyser and formatting | Passed |
| Real app client with the real API, worker and test inbox: sign up, email code, one refresh for parallel requests, reset, log in, mock Google | Passed once by a temporary test, before the visual redesign |
| Emails, passwords, codes and tokens in the logs of a real run | None found |
| Deliberate faults | 6 of 6 server faults caught. 5 of 6 app faults caught at first; a test was then added for the sixth, a second sign-in started during the first. That fault was not planted again |
| Sign Up screen in Chrome | Checked by screenshot |
| Start after the database was stopped | Passed: ready in 32 seconds |
| Real Google and Apple sign-in (TC-03, TC-32) | **Not run:** mock only |
| Android, iOS, real keyboard, secure storage on a phone | **Not run** |
| Production mail, Neon, PostgreSQL 17, Docker, GitHub checks | **Not run** |

Faults found and fixed: submitting with the keyboard showed no progress; failures inside the phone showed no message; the start script waited for ever when the database was off.

During one run the computer ran out of memory and the database restarted by itself. The affected checks were repeated alone and passed.

## Sprint 5 results

Same computer, PostgreSQL 16.15.

| Check | Result |
|---|---|
| Server: unit, API and database tests | 35, 14 and 46 passed |
| Server: types, lint and formatting | Passed |
| App tests, three themes, including reference images | 379 passed |
| App analyser and formatting | Passed |
| Real API: register, save choices, refuse wrong values, new log in keeps the choices, no access without a session | Passed |
| Deliberate app faults | 8 of 8 caught |
| All 18 screens beside board 2, in three themes | Compared by eye from the reference images |
| Rebuilt web app: onboarding pressed through in Edge, no console errors | Passed. Headless Chrome did not start on this computer |
| Sending reminders | **Not built:** Sprint 11. The page says so |
| Android, iOS, real screen reader | **Not run** |
| PostgreSQL 17, Docker, GitHub checks | **Not run** |

Flutter's contrast check misread a few thin or one-digit texts on the sample screens. Their colours pass the exact palette test. Those texts now use a bolder style, and the chart's axis numbers are hidden from screen readers because the chart has its own description.

## Product test cases

None has been run on a device yet. TC-01, TC-24 and TC-25 have automated widget tests and still need a phone.

| Suite | Source | Cases | Pass | Fail | Blocked | Not run |
|---|---|---|---|---|---|---|
| Functional and security | [Doc 24](../06-testing/24-test-cases.md) | 43 | 0 | 0 | 0 | 43 |
| API | [Doc 25](../06-testing/25-api-testing.md) | 37 | 0 | 0 | 0 | 37 |
| Integration | [Doc 26](../06-testing/26-integration-testing.md) | 14 | 0 | 0 | 0 | 14 |
| User acceptance | [Doc 28](../06-testing/28-uat.md) | 17 | 0 | 0 | 0 | 17 |

## Rules

- Record a result only after running the test. If it cannot run, mark it Blocked and say why.
- Automated tests use fake AI services. Live AI quality is measured separately with synthetic diaries.
- Every private endpoint is tested with two users.
- Every fixed bug gets a test.

## Release blockers

- [ ] T2: a user cannot read another user's entry or chapter
- [ ] T3: a user cannot reach another user's files
- [ ] T6: Premium export cannot be bypassed
- [ ] T10: search never returns another user's memory

## Cases to add

| Case | Sprint |
|---|---|
| Two simultaneous saves of one preview create one entry | 7 |
| Streak across midnight, timezone change and month end | 7 |
| Small diary still gets search results beside a very large one | 9 |
| Chapter edited while generation is running is not overwritten | 10 |
| Subscription renewal, refund and expiry | 13 |

## Sprint result template

```text
Sprint / build / date:
Environment and devices:
Commands run:
Passed / failed / blocked / not run:
Defects:
Known issues accepted by owner:
Evidence:
```

## Known issues

None recorded for the application. Design gaps are in [OPEN_DECISIONS.md](OPEN_DECISIONS.md).
