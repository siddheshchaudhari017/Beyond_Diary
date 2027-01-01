# Document 00.3 — Decision Log

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Project | Beyond Diary — A Personal Biography Generator |
| Status | Product decisions recorded; remaining TBDs listed for implementation |
| Updated | 30 December 2026, documentation deepen pass |
| Rule | Unanswered items stay open. Later documents will not invent them. |

---

## 1. Confirmed decisions

| ID | Topic | Decision | Date |
|---|---|---|---|
| D-01 | Product name | Beyond Diary | 30 Dec 2026 |
| D-02 | MVP scope | Screen boards 1–18, light and dark themes, plus the extra feature row. Not the LifeStory prototype. Production quality. | 30 Dec 2026 |
| D-03 | Platforms | Android and iOS | 30 Dec 2026 |
| D-04 / R-01 | Authentication | Email + password, Google Sign-In, and Sign in with Apple. JWT access + refresh tokens in secure device storage. | 30 Dec 2026 |
| D-05 / R-02 | Backend | Flutter + Node.js. NestJS on Node.js, not unstructured Express. | 30 Dec 2026 |
| D-06a | Vector search | PostgreSQL + pgvector required | 30 Dec 2026 |
| D-06b / C-03b | Embedding model | Cohere `embed-v4.0` at 1536 dimensions | 30 Dec 2026 |
| D-07 | Languages | Multilingual support with high accuracy | 30 Dec 2026 |
| D-08 | Reminders | Both device notifications and email | 30 Dec 2026 |
| D-09 | Export | Both PDF biography export and user data export | 30 Dec 2026 |
| D-10 | Biography updates | Update after a saved entry, asynchronously | 30 Dec 2026 |
| D-11 | Review before save | Mandatory | 30 Dec 2026 |
| D-12 | Deployment vendor | Deferred. Must still be public cloud, not localhost. | 30 Dec 2026 |
| C-05 | Premium | Subscription required to export/save the biography to the user's local storage. Print follows the same rule. | 30 Dec 2026 |
| C-06b | File storage | Cloudflare R2, private buckets, signed URLs | 30 Dec 2026 |
| AD-01 | Client priority | Mobile first | 30 Dec 2026 |
| AD-02 | Mobile stack | Flutter | 30 Dec 2026 |
| AD-03 | Web | React later | 30 Dec 2026 |
| AD-05 | Quality bar | Production-level scalability, reliability, security, operability | 30 Dec 2026 |
| AD-06 | API process split | NestJS API + worker | 30 Dec 2026 |
| AD-07 | Preview storage | Server-side `preview_sessions`; preview is not a journal row | 30 Dec 2026 |
| AD-08 | Jobs | Durable database-backed queue; pg-boss default unless later changed | 30 Dec 2026 |
| AD-09 | Owner mismatch | Return not found | 30 Dec 2026 |
| AD-10 | Raw text | Immutable; save copies it from the preview session | 30 Dec 2026 |
| D-29 | Language model | `openai/gpt-oss-120b` on Groq. Replaces LLaMA 3, which Groq retired for normal accounts in August 2026. | 31 Dec 2026 |
| D-30 | Speech to text | Whisper `whisper-large-v3` on Groq. OpenAI's `whisper-1` closes on 26 February 2027. | 31 Dec 2026 |
| D-31 | Local database | Docker with pgvector | 31 Dec 2026 |
| D-32 | iOS | Android first. iOS builds need a Mac or cloud Mac before Sprint 4. | 31 Dec 2026 |
| D-13 | Flutter libraries | Riverpod, go_router, dio | 31 Dec 2026 |
| D-14a | Password hashing | Argon2id. The password policy is still open. | 31 Dec 2026 |
| D-33 | Database access | Kysely with numbered SQL migrations | 31 Dec 2026 |
| D-35 | Dark theme | Navy on every screen. Figtree and Material icons until original artwork and font arrive | 31 Dec 2026 |
| D-36 | Adding jobs | Inside the database transaction that needs them | 31 Dec 2026 |
| D-37 | Search index | Exact search over the user's own rows; HNSW only if measurements show it is needed | 31 Dec 2026 |
| D-38 | Email verification and password reset | Both use a 6-digit email code: 10 minutes, used once, 5 tries. The app works before verification, but reminder emails wait for it (OD-10, OD-11) | 31 Dec 2026 |
| D-39 | Same email at a second sign-in method | Refused. Accounts are never joined by email alone (D-25, OD-12) | 31 Dec 2026 |
| D-40 | Email before production | Local test inbox (Mailpit). Production SMTP details are added later | 31 Dec 2026 |
| D-41 | Google and Apple sign-in | Mock accounts in development; real sign-in at the end of the project. Staging and production refuse to start with mock | 31 Dec 2026 |
| D-42 | Pictures | Cut from the approved boards until the originals arrive (OD-04) | 31 Dec 2026 |
| D-43 | Main design | Board 2, as the owner asked. Themes: Light (board 2, default), Dark (navy everywhere) and Cartoon (board 1). In Light, onboarding, streak, book and mentor stay navy, as drawn. Replaces D-35 for the default look | 31 Dec 2026 |
| D-44 | Settings and Profile gaps | No backup switch, since everything is on the server (OD-19); data export is free (OD-13); optional tagline (OD-18); the Home bell opens reminder settings (OD-20). Invite Friends waits for a store link (OD-17); magical shortcuts wait for their features (OD-28) | 31 Dec 2026 |
| D-45 | Onboarding on the website | Shown at every visit until the person signs in, whatever address is opened, and again after logging out or deleting the account. A session that ends by itself leads to Log in. Phones still show it once per installation (TC-01) | 31 Dec 2026 |
| D-46 | Moods, categories, badges, XP (**provisional**) | Moods: a fixed list, each mapped to Great, Good, Okay or Not Good (OD-21). Categories: Achievement, Personal, Learning, Family, Work, Health, Friends, Travel, Hobbies, Money (OD-22). Badges and goals as drawn, in migration 0005. 20 XP per entry, 100 XP per level | 31 Dec 2026 |
| D-47 | Main theme | Cartoon is the default, by the owner's instruction. Light and Dark stay in Settings. Replaces D-43 for the default | 31 Dec 2026 |
| D-48 | Biography (**provisional**) | One chapter per calendar month; 250 words per page; completion is recorded days out of 365 (OD-23). An edited chapter is never rewritten; later days go into a new one | 31 Dec 2026 |
| D-49 | Journal rules | An entry can be deleted (OD-24). Entries are for today only (OD-25). Milestones shows detected ones only (OD-16). The chapter screen has no heart count (OD-15) | 31 Dec 2026 |
| D-50 | Print Your Book | A printable PDF. No home delivery (OD-14) | 31 Dec 2026 |
| D-51 | Movie and podcast | Both play on the device: an animated recap, and the phone's own reading voice. No video is generated and nothing is sent to another company (OD-26) | 31 Dec 2026 |
| D-52 | Deleting an account | Access ends at once. The worker removes files and rows for good after about 20 minutes, when old upload links can no longer work (D-24). Backups keep copies until they expire | 31 Dec 2026 |
| D-53 | Home shortcuts | "Explore your story" below Today's Progress (OD-28) | 31 Dec 2026 |
| D-54 | Journey tab | By the owner's picture: the Journal tab is now a road called Journey. One yellow sign for each day, newest first, three in view, and a boy whose face shows the mood of that day. Days without a mood are not guessed. Replaces board screen 7, which stays as a list for screen readers, very large text and very low screens. The numbers below show the *latest* milestone, because nothing in the diary says which one is the biggest | 31 Dec 2026 |
| D-55 | PDF cover | The owner found the plain cover poor. The PDF now has its own picture: a boy reading at night under the moon, with a road behind him. It is drawn by a script in this repository, so no outside artwork is used. Titles use Playfair Display, renamed as its licence asks. A PDF cannot move, so the animation is in the app | 1 Jan 2027 |
| D-56 | Avatar and first-time setup | By the owner's flow: a new account first makes an avatar, then sets its preferences, and is then asked for the first entry. All of it can be skipped. All artwork is drawn by the app; nothing is taken from Snapchat or Bitmoji. Which items need Premium is decided in `avatar-catalogue.ts` and can be changed there. Hindi and Marathi apply to the book only, until the menus are translated | 1 Jan 2027 |
| D-57 | One character everywhere | By the owner's request: after signing in, every character is the user's own avatar, also on the PDF cover. On Home it behaves as the whole diary suggests: the server counts first, and the AI may choose the words, face and gesture. After something hard it only comforts. The podcast voice follows Male or Female. Before signing in there is no avatar, so the board pictures stay there; the mentor stays a robot | 1 Jan 2027 |
| D-58 | Files during the trial | By the owner's choice: photos, recordings and PDFs are kept in the database (Neon), so the trial needs no Cloudflare account. They are still private and opened only through signed links that expire. R2 (C-06b) stays the plan for real use, because the free database has little space; it takes over when its settings are given and the files are copied | 1 Jan 2027 |
| D-59 | Background jobs during the trial (**provisional**) | `WORKER_IN_API=on` lets the API run the jobs too, because Render has no free worker. Jobs and reminders wait while the free server sleeps. Real use needs the separate worker | 1 Jan 2027 |
| D-60 | Premium during the trial | `FREE_PREMIUM=on` gives every account Premium, because nothing can be bought before the store accounts exist. The owner turns it on, and off again before launch | 1 Jan 2027 |
| D-34 | Schema and API corrections | DB-01 to DB-11 and API-G1 to API-G11 in `docs/08-project-management/` | 31 Dec 2026 |

D-13, D-14a and D-29 to D-34 were recommended in the Sprint 0 report and are recorded as accepted by the owner's instruction to start Sprint 1. D-35 to D-37 were recommended and are recorded as accepted by the owner's instruction to use the best suitable answers. D-44, D-46 and D-48 to D-53 follow the same instruction. The owner can still change any of them.

`yes proceed` on 30 December 2026 is recorded as acceptance of the revised embedding recommendation and Cloudflare R2.

### Premium rule

Saving or exporting the biography to local device storage requires an active subscription. Print Your Book follows the same Premium rule unless later changed.

Reading the book in the app is free. Personal data export from Settings is free.

### Out of scope from the prototype

LifeStory branding, Skip to Home Demo, Load Sample Portfolio, and Reset demo data.

---

## 2. Still open

These items remain TBD. Implementation must read them from configuration or leave them unset. Code and docs must not invent production values.

| ID | Item | Handling |
|---|---|---|
| D-07b | Exact v1 launch language list | English is the language shown on current screens. Additional languages are not invented. |
| D-12 | Cloud host / region | Deferred by the team |
| D-14 | Password policy | 8 to 128 characters while developing. Blocking common passwords is not built. Final policy TBD |
| D-15 | Access and refresh token TTLs | Configuration. Development uses 15 minutes and 30 days; production TBD |
| D-16 | Preview TTL and signed URL TTL | Configuration. Development uses 24 hours and 10 minutes; production TBD |
| D-17 | Media types and size limits | Configuration. Development uses 25 MB of audio, 10 MB a photo and 5 photos per entry; production TBD |
| D-18 | Push provider | The server can use Firebase Cloud Messaging. The Firebase project and the app side are missing |
| D-19 | XP, level curve, badge thresholds | Provisional values in D-46 |
| D-20 | SLOs, alert thresholds, backup/log retention, RPO/RTO | TBD; monitoring and backups still required |
| D-21 | Minimum Android/iOS versions | TBD |
| D-22 | Search limits, AI timeouts, job max attempts | Configuration. Development uses 30 seconds and 3 attempts; production TBD |
| D-23 | Biography recent window, chapter grouping, completion formula | Provisional values in D-48 |
| D-24 | Physical deletion schedule | Live data: D-52. How long backups are kept is TBD |
| D-26 | Crisis response copy | A general text is in use and notices English phrases only. The project guide must approve it before release |
| D-27 | Age gating if stores require it | TBD |
| D-28 | Store product IDs | TBD at store setup |

---

## 3. Next step

The documentation package is the implementation baseline. See `docs/README.md`. Close TBD items by updating this log and the affected documents.
