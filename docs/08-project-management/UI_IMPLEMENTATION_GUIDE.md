# UI Implementation Guide

Updated: 31 December 2026 (Sprint 0)

## 1. References

| Reference | File | Notes |
|---|---|---|
| Board 1: Cartoon (light) | `docs/09-source-materials/ui-boards/board-1-cartoon.jpeg` | 1024 x 1536; cream and purple |
| Board 2: Dark | `docs/09-source-materials/ui-boards/board-2-dark.jpeg` | 1600 x 800; navy and blue, mostly white screens (OD-03) |
| App Design Playbook | Not provided | OD-05; not read |

Settings on board 1 shows Theme "Cartoon Theme" and board 2 shows "Dark", so these are treated as the two theme choices.

## 2. Screens

Bottom bar: **Home, Journal, + (Add), Book, Profile**.

| # | Screen | Main content | Story | Sprint |
|---|---|---|---|---|
| 1 | Onboarding | Night scene, headline, Let's Begin, 4 dots | US-01 | 5 |
| 2 | Sign Up | Name, email, password, Google, Apple, login link | US-01, 02 | 4 |
| 3 | Home | Greeting, streak, level and XP, today's progress, View Journey | US-24 | 5 |
| 4 | Daily Prompt | Three guided questions, Speak or Type | US-05 | 6 |
| 5 | Voice Recording | Listening state, timer, stop | US-04 | 6 |
| 6 | Entry Preview | Text, mood, category, bookmark, Save | US-06 | 7 |
| 7 | Journal | Date rail, entry cards, category, star, search | US-08 | 8 |
| 8 | Calendar | Month, mood colours, selected day | US-08 | 8 |
| 9 | Milestones | Trophy and list | US-09 | 8 |
| 10 | Insights | Period, mood, productive days, learnings, AI insight | US-11 | 12 |
| 11 | Biography Book | Cover, chapters, pages, completion | US-13 | 10 |
| 12 | Chapter | Title, date, picture, text, share, bookmark | US-13 | 10 |
| 13 | Streaks & Rewards | Flame, week row, rewards | US-15 | 8 |
| 14 | Achievements | All / Unlocked / Locked, progress | US-15 | 8 |
| 15 | Mood Tracker | Line chart and summary | US-11 | 12 |
| 16 | AI Mentor | Robot, observations, action | US-12 | 12 |
| 17 | Settings | Nine rows; board 2 also has Log Out | US-20 | 5 |
| 18 | Profile | Photo, statistics, account type, menu | US-24 | 5 |
| E1-E6 | Movie, Podcast, Time Machine, Future Letter, Print, Share | Cards only | US-17, 18 | 13, 14 |

## 3. Screens needed but not designed

They will be built from the same components. Each gets a preview for owner approval before its sprint is closed.

- **Account:** login, onboarding pages 2 to 4, forgot password and verification if approved
- **Capture:** text entry, processing, AI failure and manual edit, microphone denied, photo attachment
- **Memories:** entry detail and edit, search and results, empty journal, milestone detail
- **Biography:** chapter list, chapter editor, updating state, regenerate confirmation
- **Premium:** subscription, export progress, restore purchase
- **Settings:** edit profile; reminder, sound, language and theme pickers; privacy; data export; account deletion; help; about
- **Magical features:** the working screens of all six

## 4. Colour tokens

Sampled from JPEGs, so they are **approximate** and must be checked against original design files (OD-04).

| Token | Cartoon | Dark board |
|---|---|---|
| Background | `#FDF9F0` | `#FBFBFB` on white screens; `#04162F` on dark screens |
| Primary button | `#7253CF` to `#624EC4` | `#3845A1` to `#173D99` |
| Streak card | `#FDF3D6` | `#0A1737` |
| Level card | `#E2E0F3` | `#F2F3FB` |
| Success surface / journal rail | `#E4FAEA` / `#5EB35F` | Not reliably sampled / `#096FD5` |
| Record button | `#EC7B88` area; appears redder at centre | Blue |
| Book background / button | `#632F19` / gold | `#04162F` / `#FCB950` |
| Extra-feature card | Cream, pale blue | `#071828` |

Widgets use token names, never raw colour values.

## 5. Layout and type

Proposals to confirm in Sprint 2, because the boards carry no measurements:

- 4-point spacing grid with 20-point screen margins.
- Card corners about 12 to 16; pill-shaped main buttons.
- Rounded sans-serif font, name unknown (OD-04). It must also cover the launch languages.
- Touch targets of at least 48 x 48.
- Text contrast of at least 4.5:1. The boards' small grey captions may need darkening.

## 6. Shared components

App scaffold and bottom bar, app header, primary / secondary / text buttons, text field, option row, streak card, level card, progress row, entry card, date rail, category tag, mood picker, calendar, progress ring, progress bar, badge card, filter chips, period selector, line chart, settings row, statistic, message card, illustration, premium gate, and loading / empty / error views.

Each component gets widget tests and reference images in both themes.

## 7. Playbook topics from the project brief

Applied where they do not conflict with the boards; to be completed when the PDF arrives.

- [ ] Intentional alignment
- [ ] Meaningful colour names
- [ ] Meaningful headings
- [ ] Consistent spacing
- [ ] No unnecessary rounded cards
- [ ] One icon set
- [ ] Realistic content, separate from real user data
- [ ] Consistent image treatment
- [ ] Keyboard never covers fields or buttons
- [ ] Clear feedback for each action

## 8. Board details not to copy

These are drawing errors or differ between the boards:

- Calendar weekdays and dates do not match the real May 2025, and repeat numbers.
- XP numbers are unreadable or inconsistent.
- Story Keeper says 30 entries on one board and 20 on the other.
- The bookmark is a star on board 1 and a switch on board 2. Proposal: star in Cartoon, switch in Dark.
- Voice stop is a red microphone on board 1 and a blue square on board 2. Follow each board, with a clear "stop" label for screen readers.
- The Preview screen on board 2 is numbered 7 instead of 6.

## 9. Definition of done for a screen

- [ ] Compared side by side with the board in both themes
- [ ] Loading, empty, error and success states work
- [ ] Every visible control works
- [ ] Small and large phones, and large text, do not break the layout
- [ ] Keyboard and screen reader checked
- [ ] Widget tests pass
- [ ] Owner has seen screenshots
