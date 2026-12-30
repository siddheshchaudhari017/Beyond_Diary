# Document 28 — User Acceptance Testing

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened; Not executed |
| UI baseline | Screen boards 1–18, light and dark, plus extra features |

---

## 1. Goal

Confirm the app matches the approved screen boards and product rules on Android and iOS, at production quality.

UAT is not a substitute for isolation tests. Testers still report any sign that another user's data appeared.

---

## 2. Participants

Team and guide. Optional external users later. Use synthetic accounts.

---

## 3. Devices

At least one Android device and one iOS device. Record OS version and build number. Emulators may supplement but voice, push, billing, and local save need real devices.

---

## 4. Journeys

### UAT-01 Onboard and sign up (screens 1–3)

1. Install; complete onboarding; tap Let's Begin.
2. Sign up with email.
3. Pass: Home shows the user's name.

### UAT-02 Login variants

1. Logout; login with email.
2. Login with Google.
3. On iOS, login with Apple.
4. Pass: Home opens; wrong password stays out.

### UAT-03 Voice record, preview, edit, save (screens 4–6)

1. Answer guided prompts or skip to Speak or Type.
2. Record; confirm listening state and timer.
3. Review preview; edit text/mood/bookmark; Save.
4. Pass: entry appears; raw words preserved; nothing saved before Save.

### UAT-04 Text entry and discard

1. Type an entry; open preview; leave without save.
2. Pass: journal unchanged.

### UAT-05 Find memory (screens 7–9)

1. Find the entry in journal, calendar, and search.
2. Open milestone if one was saved.
3. Pass: same owner entry found; bookmark works.

### UAT-06 Biography (screens 11–12)

1. Open Book; read a chapter as Free user.
2. Save a new entry; observe updating then updated chapter.
3. Edit a chapter.
4. Pass: reading is free; save is not blocked; edit persists.

### UAT-07 Reminders (screen 17)

1. Set reminder time.
2. Pass: email received; push received when configured and permitted.

### UAT-08 Free export / print

1. As Free user, request local export or Print Your Book.
2. Pass: paywall; no local biography file.

### UAT-09 Premium export

1. Sandbox subscribe or restore.
2. Export.
3. Pass: file saved locally.

### UAT-10 Theme and settings

1. Switch theme and Cartoon Theme; restart.
2. Change reminder sound if offered.
3. Pass: preferences persist.

### UAT-11 Magical feature smoke

1. Open Time Machine or Future Letter.
2. Pass: feature works on owner data only.

### UAT-12 Insights and mood (screens 10, 15)

1. Open Insights and Mood Tracker.
2. Pass: owner summaries or empty state.

### UAT-13 Streaks and achievements (screens 13–14)

1. Open streaks and achievements after saves.
2. Pass: progress visible; exact XP amounts follow configured TBD values.

### UAT-14 Profile (screen 18)

1. View stats and Free/Premium.
2. Edit profile.
3. Pass: changes persist.

### UAT-15 Data export and deletion

1. Export personal data as Free user.
2. Delete account.
3. Pass: export allowed; later login fails.

### UAT-16 AI failure

1. With staging fault injection, submit an entry.
2. Pass: retry or manual path; no silent save.

### UAT-17 Permissions

1. Deny mic; deny notifications.
2. Pass: text entry still works; email reminder still possible.

---

## 5. Screen checklist

| Screen | Checked Android | Checked iOS | Notes |
|---|---|---|---|
| 1 Onboarding | | | |
| 2 Sign Up / Login | | | |
| 3 Home | | | |
| 4 Add Entry | | | |
| 5 Voice | | | |
| 6 Preview | | | |
| 7 Journal | | | |
| 8 Calendar | | | |
| 9 Milestones | | | |
| 10 Insights | | | |
| 11 Book | | | |
| 12 Chapter | | | |
| 13 Streaks | | | |
| 14 Achievements | | | |
| 15 Mood | | | |
| 16 Mentor | | | |
| 17 Settings | | | |
| 18 Profile | | | |
| Movie / Podcast / Time Machine / Letter / Print / Share | | | |

Light and dark presentations both need a pass.

---

## 6. Acceptance

- All Must journeys pass on both platforms
- No S1 defects
- Guide signs off
- Should journeys pass or are deferred in writing
- Push-dependent checks may be Blocked only while push provider is TBD; email reminders cannot be Blocked

---

## 7. Recording

Record device, OS version, build number, pass/fail/blocked, notes. Do not attach real personal diaries.

## 8. Sign-off

| Role | Name | Date | Result |
|---|---|---|---|
| Team | | | |
| Guide | | | |

Next: operations documents.
