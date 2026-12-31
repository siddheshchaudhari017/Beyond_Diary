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

## Product test cases

None has been run on a device yet. TC-25 has an automated widget test and still needs a phone.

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
| Parallel requests with an expired token cause one refresh | 4 |
| Password reset and verification links work once and expire, if approved | 4 |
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
