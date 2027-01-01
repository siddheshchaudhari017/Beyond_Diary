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

## Sprints 6 to 16 results

Same computer, PostgreSQL 16.15. AI, storage, push and store services were replaced by stand-ins.

| Check | Result |
|---|---|
| Server: unit, API and database tests | 86, 16 and 107 passed |
| Server: types, lint, formatting, build | Passed |
| App tests, three themes, including reference images | 483 passed |
| App analyser and formatting | Passed |
| Real app in Edge with the real server and the demo diary: log in, Home, turning pages, search, insights, mood, time machine, movie, podcast page, test purchase, PDF, data download, future letter | Passed. Without an AI key, search says it compared words only and the mentor says it is not available |
| Sound of the podcast | **Not heard:** the test browser has no voice. Starting, switching, going on and pausing passed with a stand-in voice |
| Deliberate app faults | 6 of 8 caught at first. Tests were added for the other two, both about bookmarks staying private, and both are now caught |
| Backup and restore | Passed locally; see [Doc 30](../07-operations/30-backup-and-recovery.md) |
| Private text in the logs of a real run (TC-43) | None: 206 diary phrases, email, password, tokens and links checked. Writing an entry was not part of that run; automated tests cover its logs |
| Speed on this computer, demo diary of 64 entries | Typical request 9 to 12 ms, slowest 30 ms. 200 journal requests, 20 at a time: all answered, 95 % within 178 ms. This says nothing about a real host |
| Real Groq, Cohere, R2, Firebase, stores, mail | **Not run** |
| Android, iOS, real microphone and camera, real screen reader | **Not run** |
| First GitHub run, 31 December 2026 | Server: all passed, on PostgreSQL 17. Docker image: built, but the check after it looked for the wrong setting name; corrected, not run again. App on Linux: 406 passed, **4 failed**, names not known yet, so the Android build did not start |

Faults found by using the real app and fixed: tapping another moment while the podcast spoke left it silent; going back from a page opened by its address failed; such a page had no way out.

Running every app test at once needs more memory than this computer has. Use `flutter test -j 1`.

## Product test cases

A case counts as passed only on a phone with real services, so none is passed yet. Many are already covered by automated tests that carry the case number in their name.

| Suite | Source | Cases | Passed on a phone |
|---|---|---|---|
| Functional and security | [Doc 24](../06-testing/24-test-cases.md) | 43 | 0 |
| API | [Doc 25](../06-testing/25-api-testing.md) | 37 | 0 |
| Integration | [Doc 26](../06-testing/26-integration-testing.md) | 14 | 0 |
| User acceptance | [Doc 28](../06-testing/28-uat.md) | 17 | 0 |

## Rules

- Record a result only after running the test. If it cannot run, mark it Blocked and say why.
- Automated tests use fake AI services. Live AI quality is measured separately with synthetic diaries.
- Every private endpoint is tested with two users.
- Every fixed bug gets a test.

## Release blockers

All four pass in automated tests with two users. Repeat them on staging before release.

- [x] T2: a user cannot read another user's entry or chapter
- [x] T3: a user cannot reach another user's files
- [x] T6: Premium export cannot be bypassed
- [x] T10: search never returns another user's memory

Still to add: subscription renewal and refund, when the stores are connected.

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

## Pebbles and depth

| Check | Result |
|---|---|
| Flutter tests | 536 passed, in three parts |
| Time per frame in Edge with a graphics card | Home 12 ms (9 ms before), Journey 12 ms (13 ms before) |
| The same without any graphics card | Home 65 ms (52 before), Journey 113 ms (87 before): already slow, now a little slower |
| Phones | **Not run** |

## One character everywhere and the new Home

| Check | Result |
|---|---|
| Flutter tests | 536 passed, in two parts (192 and 344) because this computer runs out of memory |
| API unit, endpoint, database tests | 102, 16 and 114 passed |
| Analyser, formatting, lint, types, builds | Passed |
| Edge at phone size with the demo diary: Home, Journey, Book, mood, time machine, letters, movie, podcast | Passed, with a male and a female avatar |
| PDF made from the app shows the avatar on its cover | Passed |
| Voice of the podcast in Edge | Female avatar: Microsoft Zira; male avatar: Microsoft David |
| A sad entry changes the character on Home from cheering to comforting | Passed |
| The AI's own sentence | Tested with a stand-in only. **Not run** with a real AI, no key yet |
| A phone and its voices | **Not run** |

Faults found in the live check and fixed: the character cheered after a sad entry; changing Male or Female changed nothing that could be seen; the waist ended in a hard line.

## Avatar, first-time setup and the living robot

1 January 2027, Windows 11, Microsoft Edge, PostgreSQL 16, temporary database with a newly made account.

| Check | Result |
|---|---|
| Flutter tests | 522 passed |
| API unit, endpoint, database tests | 88, 16 and 110 passed |
| Every code in the server's catalogue has its own drawing in the app | Passed |
| Saving a Premium item without Premium | Refused by the server; the app offers Premium or takes it off |
| Live: sign up, avatar, reload in the middle, choices, ready page, Home | Works; the reload continues with the saved avatar |
| Live: robot follows the mouse, dances, jumps, sends love | Works. A frame takes 7 ms (median), 14 ms (95 %) without a graphics card |
| Small, large and wide screens, text at double size, three themes | No overflow |

Not run: phones, and the robot with a real AI answer (needs the AI key).

## PDF book and token renewal

1 January 2027, Windows 11, Microsoft Edge, PostgreSQL 16, temporary database with the 64-entry demo diary.

| Check | Result |
|---|---|
| Flutter tests | 503 passed |
| API unit, endpoint, database tests | 88, 16 and 108 passed |
| A free account asks for the PDF, or opens one after Premium ended | Refused by the server (TC-20, TC-21) |
| PDF with photos, one of them lost | Made with the photo that is left |
| PDF looked at in two different viewers | Covers, contents, chapters, Hindi and emoji are right |
| Live: reload after the access token ended (8-second token) | No 401; the token is renewed first |
| Live: buy test Premium, make the PDF, save it | Works. The book opens, turns pages and closes. While it moves a frame takes 21 ms (median), 35 ms (95 %) without a graphics card |

Not run: printing on paper, phones.

## Journey road, fire and Premium card

| Check | Result |
|---|---|
| All Flutter tests, one after another | 494 passed |
| API: unit, endpoint, database (PostgreSQL 16) | 86, 16 and 108 passed |
| Signs, one push per day, wheel, several entries in a day, paging, failed page, empty diary, Today and Start signs | Passed |
| Contrast, touch areas, small and wide screens, double text size, three themes | Passed |
| Edge at phone size with 64 invented entries: road, entry, fire, Premium page | Passed |
| Time between two pictures while the road moves in Edge | 14 ms in the middle, 21 ms for 95% |
| A real phone, a real finger, a screen reader | **Not run** |

Faults found and fixed: the card covered the signs, so they could not be touched; a mouse could not pull the road; thin text missed the contrast target.
