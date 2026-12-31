# Implementation Plan

Updated: 31 December 2026
Status: **waiting for owner approval. No application code has been written.**

## 1. Starting point

- One commit on `main`, containing documents, two screen boards, the synopsis, the paper and the presentation. There is no source code.
- 33 numbered design documents, giving 87 functional requirements, 21 non-functional requirements, 10 security requirements and 24 user stories.
- The documents are detailed and mostly consistent. The remaining gaps are in [OPEN_DECISIONS.md](OPEN_DECISIONS.md).

## 2. Architecture in brief

A Flutter app talks to a NestJS API. A separate NestJS worker handles slow jobs. PostgreSQL stores data and search vectors, and R2 stores private files. See [ARCHITECTURE.md](ARCHITECTURE.md).

## 3. Roadmap

| Sprint | Goal | Depends on | Result the owner can see |
|---|---|---|---|
| 0 | Analysis and planning | - | These documents |
| 1 | Project setup | OD-01 to OD-08 | App and server both start; automated checks run |
| 2 | Design system | 1, OD-03, OD-04, OD-05 | Component gallery in both themes |
| 3 | Server and database foundation | 1, OD-06 | Migrated database, working job queue |
| 4 | Accounts | 2, 3 | Sign up, log in, log out |
| 5 | Onboarding, Home, Settings, Profile | 4 | Navigation through the main app |
| 6 | Text and voice capture | 5 | Record or type; see the transcript |
| 7 | AI preview, save, streak and XP | 6 | An experience becomes an approved memory |
| 8 | Journal, Calendar, Milestones, Achievements | 7 | Browse and edit memories |
| 9 | Embeddings and search | 8 | "When did I crack the interview?" works |
| 10 | Biography | 9 | Chapters appear and can be edited |
| 11 | Reminders | 5, 7 | Daily push and email |
| 12 | Insights, Mood, Mentor | 8, 9 | Reflection screens |
| 13 | Premium, PDF, data export, deletion | 10 | Purchase, export and account deletion |
| 14 | Magical features | 10, 13 | Time Machine, Letter, Share, Podcast, Movie |
| 15 | Full testing and security | All | Test report |
| 16 | Deployment | 15, D-12 | Store-ready builds and live server |

Sprints 2 and 3 can run in parallel.

### Changes from the initial sprint list

- **Journal moves before search.** A search result must open an entry, so entry screens come first.
- **Streak and XP move into Sprint 7.** They are updated in the same database transaction as the save.
- **Reminders move earlier (Sprint 11).** The app's build order puts them after biography.
- **Account deletion and data export join Sprint 13,** because they share file generation with PDF export.
- **Security is built in every sprint.** Sprint 15 is a final check, not where it begins.

## 4. Release checkpoints

| Checkpoint | After | Meaning |
|---|---|---|
| Core demo | 7 | Record, review and save works from start to finish |
| Product demo | 10 | The full path from daily experience to biography works. **If time becomes short, protect this one.** |
| Feature complete | 14 | All approved scope is present |
| Release candidate | 15 | No open critical defects |

## 5. Accounts and equipment needed

| Item | Needed by |
|---|---|
| Android SDK. `ANDROID_HOME` points to `S:\dev\android-sdk`, which does not exist | 1 |
| Android phone | 1 |
| Google sign-in project; Apple Developer account; Mac or cloud Mac | 4 |
| Groq key and Cloudflare R2 account | 6 |
| Cohere key | 9 |
| Firebase project and email sending account | 11 |
| Google Play and App Store billing setup | 13 |
| Hosting and domain | 15 |

Keys go only into a local `.env` file or a secret manager. Do not paste them in chat or commit them.

## 6. Main risks

| Risk | Effect | Response |
|---|---|---|
| Specified AI models retired | Core feature cannot run | OD-01, OD-02; replaceable adapters |
| AI invents facts | Loss of trust | Review before save, structure and support checks, stored sources |
| One user sees another's data | Critical | Owner filter and two-user test on every private endpoint |
| Missing artwork | UI does not match the boards | OD-04 before Sprint 2 |
| No iOS equipment | iOS release blocked | OD-07 |
| Scope is large for four students | Late core features | Checkpoints above; magical features last |
| Store review and tester rules | Late release | Open developer accounts early and check current rules |
| Low disk space on C: | Failed installs | Keep SDKs and caches on S: |

## 7. How each sprint runs

1. Confirm goal, requirements and screen references.
2. Work on a branch in small commits.
3. Test, fix and test again.
4. Update these documents.
5. Deliver a completion report with evidence.
6. Wait for owner approval. Nothing is pushed without it.
