# UI Implementation Guide

Updated: 31 December 2026 (Sprint 5)

## 1. References

| Reference | File | Notes |
|---|---|---|
| Board 1: Cartoon (light) | `docs/09-source-materials/ui-boards/board-1-cartoon.jpeg` | 1024 x 1536; cream and purple. The Cartoon theme |
| Board 2: main design | `docs/09-source-materials/ui-boards/board-2-dark.jpeg` | 1600 x 800; white and blue with navy scenes. The Light theme, default (D-43) |
| App Design Playbook | `docs/09-source-materials/app-design-playbook.pdf` | The boards win where they differ |

The third theme, Dark, uses board 2's navy on every screen. `NightScope` keeps onboarding, streak, book and mentor navy in Light.

Screens 1 to 3, 17 and 18 work. Screens 4 to 16 are drawn as views in their feature folders, take their data as parameters, and appear only in the gallery under **Screens**. The sprint in the table connects them.

## 2. Screens

Bottom bar: **Home, Journey, + (Add), Book, Profile**.

| # | Screen | Main content | Story | Sprint |
|---|---|---|---|---|
| 1 | Onboarding | Night scene, headline, Let's Begin, 4 dots | US-01 | 5 |
| 2 | Sign Up | Name, email, password, Google, Apple, login link | US-01, 02 | 4 |
| 3 | Home | Greeting, streak, level and XP, today's progress, View Journey | US-24 | 5 |
| 4 | Daily Prompt | Three guided questions, Speak or Type | US-05 | 6 |
| 5 | Voice Recording | Listening state, timer, stop | US-04 | 6 |
| 6 | Entry Preview | Text, mood, category, bookmark, Save | US-06 | 7 |
| 7 | Journey | Road with a sign for each day, boy with the day's mood, card, search (D-54). The board's date rail is the fallback | US-08 | 8 |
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

Home (D-57): built from the picture the owner gave on 1 January 2027. Never place a drawn person on a page after sign-in; use `UserAvatar`, `MoodFace` or `UserBookCover`.

Avatar page, setup steps and ready page (D-56): built from the owner's description in `features/avatar/`. The layout follows the screenshots the owner gave; the artwork is our own.

## 4. Design tokens

The code is the source of truth, in `apps/mobile/lib/core/design/`:

| File | Holds |
|---|---|
| `app_colors.dart` | Three palettes, named by purpose. The only file allowed raw colours; a test enforces this |
| `app_tokens.dart` | Spacing (4, 8, 12, 16, 24, 32, and 20 for page margins), corners, sizes, motion, image shapes |
| `app_theme.dart` | Type sizes and theme set-up |
| `app_icons.dart` | Every icon |

Colours were sampled from the boards. These differ on purpose:

| Change | Reason |
|---|---|
| Journal date marker, streak text and star are darker in Cartoon | White or coloured text did not reach readable contrast |
| Field outlines are darker | A control's edge needs 3:1 |
| Every Dark screen is navy | D-35 |

Book covers use Storybook Display (Playfair Display, renamed). Everywhere else the font is Figtree, standing in for the unnamed board font. It has no Devanagari letters, so the phone's own font would show Hindi or Marathi.

## 5. Components

In `lib/core/design/components/`:

| File | Components |
|---|---|
| `app_page.dart` | Page with keyboard-safe action, section |
| `app_button.dart` | Primary, secondary, tonal, gold and text button; icon button |
| `app_text_field.dart` | Text and password field; the label sits inside and moves to the top edge while typing |
| `app_surfaces.dart` | Card, list row, tag, choice chips |
| `app_status_view.dart` | Loading, empty, error |
| `app_progress.dart` | Streak, level, done row, badge, statistic, bar, ring |
| `entry_card.dart` | Journal entry with date marker |
| `app_picker.dart`, `app_select.dart` | List to choose one value; field that opens it |
| `mood.dart` | The four moods, always with a face |
| `night_scope.dart` | Navy parts of the Light theme |
| `app_images.dart` | Picture and profile photo, with fallbacks |
| `app_notice.dart` | Form error and short confirmation |
| `phone_frame.dart` | Phone-sized frame in a wide browser |

The calendar and mood chart live with their views. The book reader is in `features/book/`: `page_curl.dart` draws the turning page, `paginator.dart` divides the text, `reader.dart` holds the controls.

To see everything, run a development build and choose **Design gallery** in Settings. Reference images are in `test/features/gallery/goldens/` and `test/app/goldens/`.

## 6. Artwork

On 31 December 2026 the owner asked for the board images to be used. These were cut from the boards, enlarged four times and given transparent backgrounds. They are in `apps/mobile/assets/art/` and listed in `app_art.dart`:

| File | Source | Used on |
|---|---|---|
| `boy_celebrating.png` | Board 1, screen 12 | Confirm email, chapter sample |
| `boy_thinking.png` | Board 1, screen 4 | Onboarding, Add entry |
| `boy_writing.png` | Board 1, screen 3 | Streak card in Cartoon |
| `open_book.png` | Board 2, screen 4 | Empty Journal |
| `book_cover.png` | Board 1, screen 11, with the sample name removed | Empty Book in Cartoon |
| `campfire.png` | Board 2, screen 1 | Onboarding |
| `portrait_lavender.png`, `portrait_peach.png` | Board 2, screens 2 and 18 | Sign up, Log in |
| `flame.png` | Board 2, screen 13, number removed | Streak card |
| `pdf_cover.jpg` | Drawn by `apps/api/assets/cover/make-cover.mjs` (D-55) | Moving book on the Premium page; same picture as in the PDF |
| Drawn in code | `avatar_painter.dart`, `journey_road.dart`, `living_flame.dart` | The user's character on every page (D-57), Journey road, fire of the streak page |
| `boy_portrait.png` | Board 2, screen 3 | Level card. Small and soft |
| `book_cover_dark.png` | Board 2, screen 11, sample name removed | Onboarding, Book |
| `robot.png` | Board 2, screen 16, head only | Onboarding, insights and mentor |

The boards are small, so larger pictures would look soft. Replace the files with the originals, keeping the names. Before release, confirm that the project has the right to use the artwork. Still missing: milestone and achievement pictures, for which icons are used.

The Google mark is drawn in code; use Google's official button when real sign-in is added.

## 7. Playbook

| Section | How it is applied | Checked by |
|---|---|---|
| 1 Alignment | Content starts at the reading edge; only empty, loading and error views are centred | Gallery images; right-to-left test |
| 2 Colour | Purpose-named tokens; state also shown by icon, text or outline | Contrast tests |
| 3 Headings | One page title, short section titles, set type sizes | Long-name test |
| 4 Spacing | One scale, safe areas, 48-point touch targets | Small-phone, large-text and touch tests |
| 5 Cards | Only for things that open, stand out or belong together; settings rows are flat | Review of each screen |
| 6 Icons | One family; filled when selected; labels for screen readers | Label test |
| 7 Content | Fictional samples kept in the gallery folder | Long and extreme value tests |
| 8 Images | 16:9 covers, 4:3 thumbnails, round photos; space kept when missing | Missing and broken picture test |
| 9 Keyboard | The page scrolls, and its action joins the content | Simulated keyboard test |
| 10 Feedback | Pressed, focused, disabled and working states; repeat taps ignored; motion of 150 ms, off with reduced motion | Button and motion tests |

Two exceptions: the Playbook suggests Lucide icons, but the Material set needs no extra package and suits the boards. Bottom bar labels stop growing at 1.3 times normal size so all five fit; screen readers still read them in full.

Later screens must meet the same ten points.

## 8. Board details not to copy

These are drawing errors or differ between the boards:

- Calendar weekdays and dates do not match the real May 2025, and repeat numbers.
- XP numbers are unreadable or inconsistent.
- Story Keeper says 30 entries on one board and 20 on the other.
- The bookmark is a star on board 1 and a switch on board 2. Built as a star, with a switch in Entry Preview.
- Voice stop is a red microphone on board 1 and a blue square on board 2. The square is used, with a "stop" label for screen readers.
- The Preview screen on board 2 is numbered 7 instead of 6.

## 9. Definition of done for a screen

- [ ] Compared side by side with the board in all three themes
- [ ] Loading, empty, error and success states work
- [ ] Every visible control works
- [ ] Small and large phones, and large text, do not break the layout
- [ ] Keyboard and screen reader checked
- [ ] Widget tests pass
- [ ] Owner has seen screenshots
