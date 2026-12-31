# Open Decisions

Updated: 31 December 2026 (Sprint 16)

This file lists what the project owner must decide. It extends the decision log in [03-open-decisions.md](../00-inception/03-open-decisions.md), which stays the record of approved decisions. When an item here is approved, record it there and update the affected documents.

Every recommendation below is a **proposal, not an approved value**.

## Status after the owner started Sprint 1 (31 December 2026)

| Item | Status |
|---|---|
| OD-01, 02, 06, 07, 08 and the section 4 corrections | Recommendation accepted; see D-13, D-14a, D-29 to D-34 in the decision log |
| OD-03 dark theme | Closed: Cartoon is the default (D-47); Light is board 2; Dark is navy on every screen (D-43) |
| OD-13, 18, 19, 20 | Closed: D-44 |
| OD-17 Invite Friends | Accepted, but hidden until a store link exists (D-44) |
| OD-14 to 16, 21 to 26, 28 | Closed with the recommended answers: D-46 to D-53. Values marked provisional there can still change |
| OD-27 launch languages | Open. The interface is in English. Entries in other languages are accepted but their AI quality is unmeasured |
| Crisis wording (D-26) | **Needs approval** by the project guide |
| OD-04 artwork and font | **Partly open.** The owner asked for the board images to be used, so pictures are cut from them (D-42). Original files are still wanted, and the right to use the artwork must be confirmed before release. Figtree stands in for the unnamed font |
| OD-10, 11, 12 account questions | Closed: D-38 and D-39 |
| Database for shared testing and production (new) | Recommendation: Neon, using its direct connection address. Tests stay on the local database. Not set up yet; decided with hosting (D-12) |
| OD-05 Playbook | Closed. PDF received and applied in Sprint 2 |
| Section 2 items and section 3 values | Open. Asked in the sprint that needs them |
| Request limit behind a proxy (new) | The limit counts per address in each server's memory. `TRUSTED_PROXIES` now names the host's proxies. With several API servers each still counts alone, so share the counts then |
| OD-29 (new): app ID | `com.beyonddiary.app` is in use. It can never change after the first store release, so confirm it before then |
| OD-30 (new): deadline and release target | Open. No document gives a submission date or says whether both stores are required |

## 1. Raised before Sprint 1

### OD-01: LLaMA 3 is no longer available on Groq's normal plans

Groq shut down `llama-3.3-70b-versatile` and `llama-3.1-8b-instant` for free and developer accounts on 16 August 2026. Only enterprise contract customers keep access. The Llama 4 models have also been shut down. ([Groq deprecations](https://console.groq.com/docs/deprecations), [Groq models](https://console.groq.com/docs/models))

| Option | For | Against |
|---|---|---|
| **A. Stay on Groq, use `openai/gpt-oss-120b` (recommended)** | Groq's named replacement; production status; strict JSON-schema output, which extraction needs; $0.33 in / $0.71 out per 1M tokens | No longer LLaMA, so the synopsis and paper wording is out of date |
| B. Keep LLaMA 3 on another host | Matches the academic documents | Replaces Groq; new vendor, price and privacy review |
| C. Groq enterprise contract | Matches the documents exactly | Sales contract; unlikely to suit this project |

The model name will be configuration, so a later change does not need new code. Multilingual quality still has to be tested on our own samples. Tell the project guide about this change.

### OD-02: OpenAI's Whisper API shuts down on 26 February 2027

OpenAI lists `whisper-1` as deprecated with that shutdown date. ([OpenAI deprecations](https://developers.openai.com/api/docs/deprecations.md))

| Option | For | Against |
|---|---|---|
| **A. Whisper on Groq, `whisper-large-v3` (recommended)** | Still Whisper; production status; $0.111 per audio hour; same vendor and key as OD-01 | Both AI steps then depend on Groq |
| B. OpenAI `gpt-transcribe` | OpenAI's named replacement | Not Whisper; second vendor |
| C. Self-hosted Whisper | Audio stays on our servers | Needs a GPU server |

Groq also offers `whisper-large-v3-turbo` at $0.04 per hour. Compare the two on real accents and languages in Sprint 6.

### OD-03: What does "Dark" look like?

The second board is called dark, but only the background around the phones is dark. Fourteen of its 18 screens are white with blue accents. Only Onboarding, Biography Book, Streaks and AI Mentor are dark.

| Option | For | Against |
|---|---|---|
| **A. Real dark mode, extending the navy palette of the four dark screens (recommended)** | Behaves as users expect "Dark" to; palette comes from the board | The other 14 screens will look different from the board |
| B. Reproduce the board exactly | Exact fidelity | Users who choose Dark get white screens |
| C. Ship three themes: Cartoon, Classic Blue (board 2 as drawn), Dark | Covers both readings | About one third more UI work and testing |

### OD-04: Original artwork and font

The boards are flat JPEGs in which each phone is only about 160 pixels wide. The mascot, robot, microphone, flame, trophy and book covers cannot be cut out at usable quality, and the font is not named.

- **Preferred:** provide the Figma file or original PNG/SVG images and the font name.
- **Otherwise:** approve replacement artwork in the same style, and a close open-licence font. Placeholders would be used until then and tracked as unfinished.

### OD-05: App Design Playbook (closed)

Received on 31 December 2026 and stored as `docs/09-source-materials/app-design-playbook.pdf`. The [UI guide](UI_IMPLEMENTATION_GUIDE.md) shows how each section is applied.

### OD-06: Database for local development

This computer has PostgreSQL 17.12 running, but without pgvector. Docker is not installed, and drive C: has about 6 GB free.

| Option | For | Against |
|---|---|---|
| **A. Install Docker Desktop with its data on S: (recommended)** | Same setup for all four team members; includes a mail catcher and file-storage stub | Uses noticeable memory on an 11.7 GB machine; needs some C: space |
| B. Add pgvector to the existing PostgreSQL | Light | Manual build on Windows, repeated by each member |
| C. Hosted development database | Nothing to install | Needs internet and an account; synthetic data only |

### OD-07: How will iOS be built?

iOS apps cannot be built on Windows. The project needs a Mac or a cloud Mac build service, a paid Apple Developer account, and an iPhone for testing.

**Recommended:** keep the code iOS-ready, develop and test on Android first, and set up iOS builds before Sprint 4, when Apple sign-in needs them. Until then all iOS checks are marked Blocked.

### OD-08: Libraries the documents leave open

| Item | Proposal | Reason |
|---|---|---|
| Flutter state management (D-13) | Riverpod | Easy to test, little boilerplate, fits the documented layers |
| Flutter routing / HTTP | go_router / dio | Deep links and sign-in guards; central token refresh |
| Database access | Kysely with numbered SQL migrations | Typed queries while keeping visible SQL and the documented `user_id` filters |
| Password hashing (D-14) | Argon2id | Modern adaptive salted hash |

## 2. Product conflicts and gaps

| ID | Issue | Proposal | Needed by |
|---|---|---|---|
| OD-10 | **No password reset is documented.** A user who forgets the password permanently loses their diary. | Add "Forgot password" by email | Sprint 4 |
| OD-11 | **No email verification.** Someone can register with another person's address, and reminders would go there. | Add verification; allow app use, but send no reminder email until verified | Sprint 4 |
| OD-12 | Google/Apple sign-in using an email that already has a password account (D-25) | Refuse, and ask the user to sign in with the original method; add linking later | Sprint 4 |
| OD-13 | Settings shows Export Data as "Premium", but the PRD, SRS and AGENTS.md say data export is free | Follow the documents; remove the Premium label | Sprint 5 |
| OD-14 | Print Your Book says "printed book delivered to your home"; documents describe only a printable PDF | PDF only; change the card text. Delivery needs a print partner, addresses and payments | Sprint 13 |
| OD-15 | Chapter screen shows a heart with "42". Likes imply an audience, but the diary is private | Remove the count; use the heart as a private favourite or drop it | Sprint 10 |
| OD-16 | Milestones shows "Upcoming" and "Locked" goals (First Salary, First Car). The schema stores only past milestones | Release 1 shows detected milestones only, or approve a goals feature | Sprint 8 |
| OD-17 | "Invite Friends" appears on Profile but has no requirement | Share the store link through the phone's share sheet; no reward | Sprint 5 |
| OD-18 | "Dream. Plan. Achieve." tagline has no field in the database | Add an optional tagline | Sprint 5 |
| OD-19 | Backup & Sync can be turned off, but everything is stored on the server, so "off" has no meaning | Hide the switch until defined | Sprint 5 |
| OD-20 | Bell icon on Home has no screen or requirement | Open reminder settings | Sprint 5 |
| OD-21 | Moods are free text, but Calendar uses four levels (Great, Good, Okay, Not Good) | Fixed mood list, each mapped to one level | Sprint 7 |
| OD-22 | The Explorer badge implies 10 categories; only Achievement, Personal, Learning and Family are shown | Owner supplies the final list | Sprint 7 |
| OD-23 | "Productive day", the Insights percentage rings and "completion %" are undefined | Owner approves simple formulas; proposals to be drafted in the sprint | Sprints 10, 12 |
| OD-24 | Can users delete one entry? No story or API exists | Add it; expected for a private diary | Sprint 8 |
| OD-25 | Can users add an entry for a past date? The save API has no date | Today only in release 1 | Sprint 7 |
| OD-26 | Movie and Podcast name no media engine. Video generation is the largest cost and risk | Podcast with text-to-speech; movie as an animated photo-and-text recap, or defer it | Sprint 14 |
| OD-27 | Launch languages (D-07b) | English plus the languages the team can check by hand | Sprint 6 |
| OD-28 | PRD puts magical-feature shortcuts on Home, but the board does not draw them there | Place them below Today's Progress | Sprint 5 |

## 3. Proposed configuration values

All are configuration, not constants in code. Approve or change them.

| Setting | Proposal | Decision |
|---|---|---|
| Access / refresh token life | 15 minutes / 30 days | D-15 |
| Password policy | At least 10 characters; block common passwords. Development uses 8 characters without the common-password check | D-14 |
| Preview life / signed URL life | 24 hours / 10 minutes | D-16 |
| Audio | m4a, up to 10 minutes, 25 MB | D-17 |
| Photos | JPEG, PNG, WebP; 10 MB; 5 per entry | D-17 |
| Search results | 10 default, 50 maximum | D-22 |
| AI timeout / job attempts | 30 seconds / 5 | D-22 |
| Push provider | Firebase Cloud Messaging | D-18 |
| Minimum OS versions | Set from the chosen plugins in Sprint 1 | D-21 |

Still for the owner: XP and levels (D-19), service targets and backups (D-20), hosting (D-12), deletion schedule (D-24), crisis wording (D-26), age limits (D-27), store product IDs (D-28).

## 4. Technical gaps in the existing design

Found by comparing the schema, API, LLD and tests. The details are in [DATABASE_DESIGN.md](DATABASE_DESIGN.md) and [API_DOCUMENTATION.md](API_DOCUMENTATION.md). Approving this plan approves these corrections, unless the owner objects to one.
