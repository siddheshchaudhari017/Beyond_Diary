# Document 03 — User Stories and Acceptance Criteria

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary — A Personal Biography Generator |
| Document status | Approved for feature-breakdown drafting |
| Date | 30 December 2026 |
| Depends on | Approved PRD and SRS |
| Priority scale | Must / Should |

Each story lists feature requirements, preconditions, expected result, and acceptance criteria. Numeric values marked TBD in the SRS remain TBD here.

---

## 1. Priority rules

| Priority | Meaning |
|---|---|
| Must | Required for this release |
| Should | Present on the approved screens; implement unless a later review defers it |

---

## 2. Account and onboarding

### US-01 — Onboarding and sign-up

**Story:** As a new user, I want onboarding and sign-up so that I can start a private life record.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-ONB-01, FR-AUTH-01, FR-AUTH-05, FR-AUTH-06, FR-AUTH-09 |
| Preconditions | App is installed. User has no account. |

**Expected result:** The user completes onboarding, creates an account, and reaches Home.

**Acceptance criteria**

1. First launch shows onboarding before sign-up.
2. Sign-up accepts name, email, and password.
3. Successful sign-up creates a session and opens Home.
4. The password is not stored in plain text.
5. Duplicate email registration is rejected with a clear error.

### US-02 — Login

**Story:** As a user, I want to log in with email, Google, or Apple so that I can use either phone platform.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-AUTH-02, FR-AUTH-03, FR-AUTH-04, FR-AUTH-05, FR-AUTH-07 |
| Preconditions | Account exists, or the user is completing first social login. |

**Expected result:** A valid login opens Home. An invalid login does not.

**Acceptance criteria**

1. Email/password login succeeds with correct credentials.
2. Google login succeeds on Android and iOS.
3. Apple login succeeds on iOS.
4. Wrong credentials keep the user unauthenticated.
5. An expired session requires login or token refresh before private screens load.

### US-21 — Logout

**Story:** As a user, I want to log out so that another person using the phone cannot open my diary.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-AUTH-08 |
| Preconditions | User is signed in. |

**Expected result:** Local session is cleared and private screens are no longer available.

**Acceptance criteria**

1. Logout is available from Profile or Settings.
2. After logout, Home and journal cannot be opened without authentication.
3. Tokens are removed from secure storage.

---

## 3. Capture, preview, and save

### US-04 — Voice entry

**Story:** As a user, I want to speak my day so that recording takes little effort.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-CAP-01, FR-CAP-04, FR-CAP-05, FR-CAP-06, FR-AI-01 |
| Preconditions | User is signed in. Microphone permission can be requested. |

**Expected result:** Voice is recorded, transcribed by the backend, and shown on preview.

**Acceptance criteria**

1. User can start voice recording from the add-entry flow.
2. Recording screen shows listening state and elapsed time.
3. Stopping recording sends audio to the backend, not to Whisper from the app.
4. Transcript is used for preview generation.
5. If microphone permission is denied, the app explains that voice entry is unavailable and text entry remains possible.

### US-05 — Text entry

**Story:** As a user, I want to type my day so that I can record in a quiet place.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-CAP-01, FR-CAP-02, FR-CAP-03 |
| Preconditions | User is signed in. |

**Expected result:** Typed input proceeds to AI preview.

**Acceptance criteria**

1. Add-entry shows the guided prompts from the screens.
2. User can submit typed text.
3. Empty submission is rejected.
4. Successful submit opens preview after processing.

### US-06 — Preview and edit before save

**Story:** As a user, I want to preview and edit the AI entry so that I stay in control of my memory.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-AI-02, FR-AI-03, FR-AI-04, FR-AI-05, FR-AI-06, FR-AI-08 |
| Preconditions | Capture has completed and preview data is available. |

**Expected result:** Nothing is stored as a memory until the user taps Save.

**Acceptance criteria**

1. Preview shows refined text, mood, category, and bookmark.
2. User can edit those fields.
3. Leaving preview without Save does not create a journal entry.
4. Save creates the memory and returns the user to a post-save screen.
5. Preview text does not add events the user did not provide.

### US-07 — Keep original words

**Story:** As a user, I want my original words kept so that I can check what I actually said.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-AI-03, FR-MEM-01 |
| Preconditions | Entry has been saved. |

**Expected result:** Raw text remains stored with the refined text.

**Acceptance criteria**

1. Saved record contains raw text and refined text.
2. Editing refined text does not overwrite raw text.
3. Raw text is available for later faithfulness checks.

### US-22 — AI failure fallback

**Story:** As a user, I want to retry or continue manually if AI processing fails so that I do not lose my entry.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-AI-07 |
| Preconditions | Capture succeeded. Transcription or analysis failed. |

**Expected result:** The user can retry or edit/save manually.

**Acceptance criteria**

1. Failure is shown clearly.
2. Retry is available.
3. Manual edit/save path is available.
4. Failure does not create a partial journal entry unless the user explicitly saves.

### US-16 — Multilingual capture

**Story:** As a user, I want to use the app in my language so that I can record naturally.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-SET-03, FR-CAP-07, NFR-L10N-01, NFR-L10N-02 |
| Preconditions | User is signed in. Language is in the supported pack. Launch pack is TBD. |

**Expected result:** Capture, preview, and later search work for the selected supported language.

**Acceptance criteria**

1. User can set preferred language in Settings.
2. Text entry in a supported language is accepted.
3. Voice entry in a supported language can be transcribed.
4. Search uses multilingual embeddings.
5. Unsupported language handling is defined after the launch language list is confirmed.

### US-23 — Attach media

**Story:** As a user, I want to attach photos to an entry so that the memory includes visual context.

| Field | Detail |
|---|---|
| Priority | Should |
| Features | FR-CAP-08, FR-MED-01, FR-MED-02, FR-MED-03 |
| Preconditions | User is signed in. Media limits are TBD. |

**Expected result:** Media is uploaded privately and linked to the entry.

**Acceptance criteria**

1. User can pick a photo for an entry or profile where the UI allows it.
2. Upload uses a backend-issued signed URL.
3. The stored reference is an object key, not a public permanent URL.
4. Another user cannot download the object.

---

## 4. Browse, search, and reflect

### US-08 — Timeline and calendar

**Story:** As a user, I want a timeline and calendar so that I can browse my life by date.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-MEM-03, FR-MEM-04, FR-MEM-05, FR-MEM-06, FR-MEM-07 |
| Preconditions | User is signed in. At least zero entries exist. |

**Expected result:** User can browse, open, bookmark, and edit own entries.

**Acceptance criteria**

1. Journal lists only the owner's entries, newest first.
2. Calendar marks days with entries and mood.
3. Opening a day or row shows the entry.
4. Bookmark state can be changed and is persisted.
5. Editing entry text saves the change and schedules re-embedding.

### US-09 — Milestones

**Story:** As a user, I want milestones so that important events are easy to find.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-MEM-08, FR-AI-02 |
| Preconditions | User has saved entries. |

**Expected result:** Milestone list shows important events with title and date.

**Acceptance criteria**

1. Milestones screen lists the owner's milestones.
2. Each milestone shows title and date.
3. Opening a milestone leads to the related memory or detail.

### US-10 — Search

**Story:** As a user, I want natural-language search so that I can find memories without exact keywords.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-SEA-01 to FR-SEA-05 |
| Preconditions | User is signed in. Memories exist. |

**Expected result:** Relevant owner memories are returned.

**Acceptance criteria**

1. Keyword search returns matching owner entries.
2. A natural-language query returns semantically related owner entries.
3. Results never include another user's memories.
4. Selecting a result opens that entry.
5. Empty query does not call search, or returns a clear empty state.

### US-11 — Insights and mood

**Story:** As a user, I want insights and mood history so that I can reflect on patterns.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-INS-01, FR-INS-02, FR-INS-04 |
| Preconditions | User is signed in. |

**Expected result:** Insights and mood screens show owner-only summaries.

**Acceptance criteria**

1. Insights shows mood, activity, learnings, and achievements for a selected period.
2. Mood Tracker shows a trend and period summary.
3. Empty history shows an empty state, not another user's data.
4. Insight generation failure does not delete entries.

### US-12 — AI Mentor

**Story:** As a user, I want an AI Mentor so that I can review recent progress.

| Field | Detail |
|---|---|
| Priority | Should |
| Features | FR-INS-03 |
| Preconditions | User is signed in. |

**Expected result:** Mentor response is based on the owner's recent memories.

**Acceptance criteria**

1. Mentor screen opens from the documented navigation.
2. Response uses only the owner's data.
3. If generation fails, the user sees an error and can retry.

---

## 5. Biography, gamification, and reminders

### US-13 — Read and edit biography

**Story:** As a user, I want biography chapters so that my entries become a readable life story.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-BIO-01, FR-BIO-02, FR-BIO-03, FR-BIO-05, FR-BIO-06, FR-BIO-07 |
| Preconditions | User is signed in. |

**Expected result:** User can open the book, read a chapter, and edit chapter text.

**Acceptance criteria**

1. Book screen shows chapter, page, and completion indicators.
2. User can open and read a chapter.
3. User can edit chapter content and save the edit.
4. Chapter content is grounded in stored memories.
5. Reading the book does not require Premium.

### US-14 — Biography updates after save

**Story:** As a user, I want chapters to update after I save so that the book stays current.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-BIO-04, NFR-PERF-04, NFR-REL-03 |
| Preconditions | User saves a new or edited entry. |

**Expected result:** Save succeeds immediately; biography updates asynchronously.

**Acceptance criteria**

1. Save confirmation is not blocked on chapter generation.
2. A biography update job is enqueued after save.
3. When the job completes, chapter content reflects the new memory.
4. If the job fails, the saved entry remains intact and the job can retry.

### US-15 — Streaks, XP, and badges

**Story:** As a user, I want streaks, XP, and badges so that consistency feels rewarding.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-GAM-01 to FR-GAM-04 |
| Preconditions | User is signed in. XP values TBD. |

**Expected result:** Progress is visible and updates after qualifying saves.

**Acceptance criteria**

1. Home shows current streak and level/XP.
2. Consecutive-day saves increase streak.
3. Achievements show locked and unlocked states.
4. Streaks screen shows reward progress.
5. Exact XP amounts remain configurable until TBD values are set.

### US-03 — Reminders

**Story:** As a user, I want a daily reminder so that I remember to record my day.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-SET-01, FR-SET-02, FR-REM-01 to FR-REM-04 |
| Preconditions | User is signed in. Notification permission may be requested. Email is available. |

**Expected result:** At the configured time, the user receives a device reminder and an email reminder.

**Acceptance criteria**

1. User can set reminder time and sound.
2. Device notification is sent at the configured time when permission is granted.
3. Email reminder is sent for the same schedule.
4. Reminder leads the user toward the entry flow.
5. If notification permission is denied, email reminder still works.

---

## 6. Premium, export, and magical features

### US-18 — Premium local biography export

**Story:** As a user, I want to export my biography to my phone only if I subscribe.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-EXP-01 to FR-EXP-05, FR-EXP-07 |
| Preconditions | User is signed in. Biography exists. |

**Expected result:** Free users can read the book. Only Premium users can save it locally or print it.

**Acceptance criteria**

1. Free user can open and read chapters.
2. Free user requesting local PDF export or Print Your Book is shown the subscription path.
3. No biography file is written to local storage for a Free user.
4. Backend rejects local-export generation without active entitlement.
5. After purchase or restore, local export succeeds.
6. Store billing is used on Android and iOS.

### US-19 — Data export and account deletion

**Story:** As a user, I want to export my personal data and delete my account so that I control my information.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-SET-06, FR-SET-07, FR-SET-08, FR-EXP-06, SR-08 |
| Preconditions | User is signed in. |

**Expected result:** User can export personal data without the Premium biography gate, and can delete the account.

**Acceptance criteria**

1. Settings provides data export.
2. Data export is not blocked by Free account type.
3. Account deletion requires confirmation.
4. After deletion, the user cannot log in to the deleted account.
5. Deleted account data is removed or scheduled for irreversible removal.

### US-17 — Magical features

**Story:** As a user, I want movie, podcast, time machine, future letter, and share features so that I can relive my story.

| Field | Detail |
|---|---|
| Priority | Should |
| Features | FR-MAG-01 to FR-MAG-06 |
| Preconditions | User is signed in. |

**Expected result:** Each extra feature works from the approved entry points and stays user-scoped.

**Acceptance criteria**

1. Home or book exposes the extra features shown on the screen boards.
2. Movie, podcast, and time machine use only the owner's memories.
3. Future Letter can be saved and reopened by the same user.
4. Share opens the OS share sheet and does not create a public profile.
5. Generated recap content does not invent unsupported life events.
6. Print remains Premium-gated as in US-18.

---

## 7. Profile, theme, and home

### US-24 — Home and profile

**Story:** As a user, I want Home and Profile to show my current progress so that I know where I stand.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-PRF-01, FR-PRF-02, FR-PRF-03, FR-CAP-01 |
| Preconditions | User is signed in. |

**Expected result:** Home and Profile show owner-specific progress and account type.

**Acceptance criteria**

1. Home shows greeting, streak, level, and today's progress.
2. Start Entry opens capture.
3. Profile shows entries, streak, milestones, and Free or Premium.
4. User can open Edit Profile and save changes.

### US-20 — Theme

**Story:** As a user, I want theme settings so that the app matches the approved designs.

| Field | Detail |
|---|---|
| Priority | Must |
| Features | FR-SET-04, NFR-UX-01, NFR-UX-02 |
| Preconditions | User is signed in. |

**Expected result:** Theme change applies across the app.

**Acceptance criteria**

1. Settings shows the theme option, including Cartoon Theme.
2. Light and dark presentations from the screen boards are supported.
3. Theme choice persists across app restarts.

---

## 8. Traceability matrix

| Story | Priority | Primary SRS IDs |
|---|---|---|
| US-01 | Must | FR-ONB-01, FR-AUTH-01 |
| US-02 | Must | FR-AUTH-02 to FR-AUTH-04 |
| US-03 | Must | FR-REM-01 to FR-REM-03 |
| US-04 | Must | FR-CAP-04, FR-AI-01 |
| US-05 | Must | FR-CAP-03 |
| US-06 | Must | FR-AI-04 to FR-AI-06 |
| US-07 | Must | FR-MEM-01 |
| US-08 | Must | FR-MEM-03 to FR-MEM-07 |
| US-09 | Must | FR-MEM-08 |
| US-10 | Must | FR-SEA-01 to FR-SEA-05 |
| US-11 | Must | FR-INS-01, FR-INS-02 |
| US-12 | Should | FR-INS-03 |
| US-13 | Must | FR-BIO-01 to FR-BIO-03 |
| US-14 | Must | FR-BIO-04 |
| US-15 | Must | FR-GAM-01 to FR-GAM-04 |
| US-16 | Must | FR-CAP-07, FR-SET-03 |
| US-17 | Should | FR-MAG-01 to FR-MAG-06 |
| US-18 | Must | FR-EXP-02 to FR-EXP-05 |
| US-19 | Must | FR-SET-07, FR-SET-08 |
| US-20 | Must | FR-SET-04 |
| US-21 | Must | FR-AUTH-08 |
| US-22 | Must | FR-AI-07 |
| US-23 | Should | FR-CAP-08, FR-MED-01 |
| US-24 | Must | FR-PRF-01, FR-PRF-03 |

---

## 9. Approval checklist

Approve this document if the stories cover the approved PRD/SRS, the acceptance criteria are testable, and TBD values remain uninvented.

After approval, the next document is **Document 04 — Feature Breakdown Structure**.
