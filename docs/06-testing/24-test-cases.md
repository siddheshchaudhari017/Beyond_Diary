# Document 24 — Test Case Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Execution | Not executed — no application build yet |
| Status | Deepened cases |

All Actual Result cells remain blank until execution. Status remains `Not executed` until then.

---

## 1. Conventions

- Users: Aanya (A) and another owner (B), synthetic
- Platforms: record Android and iOS separately when the flow is platform-sensitive
- Evidence: screenshot or API log with request ID; no diary dumps in public tickets

---

## 2. Account

### TC-01 — Email sign-up (US-01)

| Field | Detail |
|---|---|
| Preconditions | Fresh install |
| Steps | Complete onboarding; register with name, email, password |
| Expected | Home opens; session stored; password not shown in API responses |
| Actual | |
| Status | Not executed |

### TC-02 — Invalid login (US-02)

| Field | Detail |
|---|---|
| Preconditions | Existing user |
| Steps | Login with wrong password |
| Expected | Error; no session; private screens closed |
| Actual | |
| Status | Not executed |

### TC-03 — Google login (US-02)

| Field | Detail |
|---|---|
| Preconditions | Google account |
| Steps | Continue with Google on Android and iOS |
| Expected | Session created; Home opens |
| Actual | |
| Status | Not executed |

### TC-04 — Logout (US-21)

| Field | Detail |
|---|---|
| Preconditions | Signed in |
| Steps | Logout; try to open journal |
| Expected | Login required; tokens cleared from secure storage |
| Actual | |
| Status | Not executed |

### TC-31 — Duplicate email (US-01)

| Field | Detail |
|---|---|
| Steps | Register with an email that already exists |
| Expected | `CONFLICT`; no second account |
| Actual | |
| Status | Not executed |

### TC-32 — Apple login (US-02)

| Field | Detail |
|---|---|
| Platform | iOS required |
| Steps | Sign in with Apple |
| Expected | Session created |
| Actual | |
| Status | Not executed |

### TC-33 — Refresh rotation (FR-AUTH-05)

| Field | Detail |
|---|---|
| Steps | Use refresh token; retry the old refresh token |
| Expected | New tokens issued; old token fails; reuse revokes family |
| Actual | |
| Status | Not executed |

---

## 3. Capture, preview, save

### TC-05 — Voice preview (US-04)

| Field | Detail |
|---|---|
| Preconditions | Mic allowed |
| Steps | Record; stop; wait for preview |
| Expected | Preview shown; journal count unchanged; app did not call Whisper directly |
| Actual | |
| Status | Not executed |

### TC-06 — Empty text (US-05)

| Field | Detail |
|---|---|
| Steps | Submit blank text |
| Expected | Validation error; no preview session required |
| Actual | |
| Status | Not executed |

### TC-07 — Discard preview (US-06)

| Field | Detail |
|---|---|
| Steps | Open preview; leave without Save |
| Expected | Journal unchanged |
| Actual | |
| Status | Not executed |

### TC-08 — Save edited preview (US-06)

| Field | Detail |
|---|---|
| Steps | Change mood and text; Save |
| Expected | Journal shows edited mood and refined text |
| Actual | |
| Status | Not executed |

### TC-09 — Raw text retained (US-07)

| Field | Detail |
|---|---|
| Steps | Save voice or text entry; open detail; edit refined text |
| Expected | rawText equals original typed/transcribed words and does not change |
| Actual | |
| Status | Not executed |

### TC-10 — Groq failure (US-22)

| Field | Detail |
|---|---|
| Preconditions | Provider fail or fake throw |
| Steps | Submit text; retry; use manual preview; save |
| Expected | Failure shown; retry available; manual save works; no partial journal row before save |
| Actual | |
| Status | Not executed |

### TC-34 — Mic denied (US-04)

| Field | Detail |
|---|---|
| Steps | Deny microphone; open add entry |
| Expected | Voice unavailable message; text entry still possible |
| Actual | |
| Status | Not executed |

### TC-35 — Reused preview (API)

| Field | Detail |
|---|---|
| Steps | Save a previewId; save the same previewId again |
| Expected | Second save `CONFLICT` or not found; no duplicate entry |
| Actual | |
| Status | Not executed |

---

## 4. Browse, search, reflect

### TC-11 — Calendar day (US-08)

| Field | Detail |
|---|---|
| Preconditions | Entry exists |
| Steps | Open calendar; tap the date |
| Expected | Entry shown; mood marker present |
| Actual | |
| Status | Not executed |

### TC-12 — Milestone list (US-09)

| Field | Detail |
|---|---|
| Preconditions | Milestone saved |
| Steps | Open milestones |
| Expected | Title and date shown; open related memory |
| Actual | |
| Status | Not executed |

### TC-13 — Semantic search (US-10)

| Field | Detail |
|---|---|
| Preconditions | Memories exist and are embedded |
| Steps | Query with different wording, e.g. placement interview |
| Expected | Relevant owner hits; selecting opens entry |
| Actual | |
| Status | Not executed |

### TC-14 — Search isolation (US-10)

| Field | Detail |
|---|---|
| Preconditions | User B has a unique phrase |
| Steps | User A searches that phrase |
| Expected | No user B entries |
| Actual | |
| Status | Not executed |

### TC-15 — Insights empty (US-11)

| Field | Detail |
|---|---|
| Preconditions | New user |
| Steps | Open insights and mood |
| Expected | Empty state; no sample portfolio from another user |
| Actual | |
| Status | Not executed |

### TC-28 — Mentor scope (US-12)

| Field | Detail |
|---|---|
| Preconditions | Two users with different diaries |
| Steps | User A asks mentor about the week |
| Expected | Reply uses only A memories; sourceEntryIds belong to A |
| Actual | |
| Status | Not executed |

### TC-36 — Bookmark persist (US-08)

| Field | Detail |
|---|---|
| Steps | Bookmark entry; reopen |
| Expected | Bookmark remains |
| Actual | |
| Status | Not executed |

### TC-37 — Search before embed (SE)

| Field | Detail |
|---|---|
| Steps | Save entry; search unique words immediately |
| Expected | Own entry findable via keyword fallback or later semantic; save already succeeded |
| Actual | |
| Status | Not executed |

---

## 5. Biography, gamification, reminders

### TC-16 — Read book free (US-13)

| Field | Detail |
|---|---|
| Preconditions | Free user with chapters |
| Steps | Open book; open chapter |
| Expected | Allowed without Premium |
| Actual | |
| Status | Not executed |

### TC-17 — Async biography (US-14)

| Field | Detail |
|---|---|
| Steps | Save entry; observe save confirmation and later book |
| Expected | Save returns first; chapter eventually reflects memory; job failure does not delete entry |
| Actual | |
| Status | Not executed |

### TC-18 — Streak increment (US-15)

| Field | Detail |
|---|---|
| Preconditions | Saved yesterday in user timezone |
| Steps | Save today |
| Expected | Streak +1; second save same local day does not increment again |
| Actual | |
| Status | Not executed |

### TC-19 — Dual reminders (US-03)

| Field | Detail |
|---|---|
| Preconditions | Reminder time set; email available; push permission granted if provider exists |
| Steps | Wait for scheduled time |
| Expected | Email sent; device notification sent when push is configured and permitted; if push denied, email still sent |
| Actual | |
| Status | Not executed |

### TC-29 — Home stats (US-24)

| Field | Detail |
|---|---|
| Steps | Open Home after saves |
| Expected | Streak, level/XP, today's progress match server |
| Actual | |
| Status | Not executed |

### TC-38 — Edited chapter protected (US-13)

| Field | Detail |
|---|---|
| Steps | Edit chapter; save a later entry |
| Expected | Edited chapter not silently overwritten |
| Actual | |
| Status | Not executed |

### TC-39 — XP configurable (US-15)

| Field | Detail |
|---|---|
| Steps | Save entry |
| Expected | XP/level update using configured values; no hard-coded guessed award treated as approved if config unset |
| Actual | |
| Status | Not executed |

---

## 6. Premium, export, settings

### TC-20 — Free export blocked (US-18)

| Field | Detail |
|---|---|
| Preconditions | Free user |
| Steps | Request PDF export or print |
| Expected | Premium path; no local biography file; API `PREMIUM_REQUIRED` |
| Actual | |
| Status | Not executed |

### TC-21 — Premium export (US-18)

| Field | Detail |
|---|---|
| Preconditions | Active sandbox subscription |
| Steps | Export PDF |
| Expected | File saved locally after authorised download |
| Actual | |
| Status | Not executed |

### TC-22 — Free data export (US-19)

| Field | Detail |
|---|---|
| Preconditions | Free user |
| Steps | Settings export data |
| Expected | Export allowed |
| Actual | |
| Status | Not executed |

### TC-23 — Delete account (US-19)

| Field | Detail |
|---|---|
| Steps | Confirm delete; attempt login |
| Expected | Login fails; old token rejected |
| Actual | |
| Status | Not executed |

### TC-24 — Language setting (US-16)

| Field | Detail |
|---|---|
| Steps | Change language preference |
| Expected | Preference persisted; launch pack TBD so only confirmed languages are offered |
| Actual | |
| Status | Not executed |

### TC-25 — Theme persist (US-20)

| Field | Detail |
|---|---|
| Steps | Change theme; restart app |
| Expected | Theme kept; light/dark presentations available |
| Actual | |
| Status | Not executed |

### TC-26 — Photo attach (US-23)

| Field | Detail |
|---|---|
| Preconditions | Media limits TBD; use a valid image within configured test limits |
| Steps | Attach photo; save; try download as user B |
| Expected | Media linked privately; B cannot download |
| Actual | |
| Status | Not executed |

### TC-27 — Time machine (US-17)

| Field | Detail |
|---|---|
| Preconditions | Past-year entry on same month-day |
| Steps | Open time machine |
| Expected | Owner past entry shown; B data absent |
| Actual | |
| Status | Not executed |

### TC-40 — Restore purchases (US-18)

| Field | Detail |
|---|---|
| Preconditions | Previously purchased sandbox sub |
| Steps | Restore; export |
| Expected | Entitlement restored; export succeeds |
| Actual | |
| Status | Not executed |

### TC-41 — Future letter (US-17)

| Field | Detail |
|---|---|
| Steps | Create letter; reopen as owner; try as user B |
| Expected | Owner can read; B cannot |
| Actual | |
| Status | Not executed |

---

## 7. Security cases

### TC-30 — UUIDOR entry

| Field | Detail |
|---|---|
| Steps | User A GET user B entry id |
| Expected | 404 |
| Actual | |
| Status | Not executed |

### TC-42 — Chapter isolation

| Field | Detail |
|---|---|
| Steps | User A GET user B chapter id |
| Expected | 404 |
| Actual | |
| Status | Not executed |

### TC-43 — Logs redacted

| Field | Detail |
|---|---|
| Steps | Run capture and login in staging; inspect logs |
| Expected | Request IDs present; no password, token, or diary text |
| Actual | |
| Status | Not executed |

---

## 8. Execution log

| Build | Date | Tester | Android result | iOS result |
|---|---|---|---|---|
| | | | Not executed | Not executed |

Next: **Document 25 — API Testing**.
