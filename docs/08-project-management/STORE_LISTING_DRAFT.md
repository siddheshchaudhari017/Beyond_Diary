# Store Listing Draft

Updated: 31 December 2026. **Draft.** The owner, the project guide and someone responsible for privacy must approve it. Nothing has been submitted.

## Text

| Field | Draft |
|---|---|
| Name | Beyond Diary |
| Short description | Speak or write about your day. Your diary becomes your life story. |
| Category | Lifestyle |

> Tell Beyond Diary about your day, by voice or by typing. It suggests a tidy entry, and you check every word before it is saved. Your own words are always kept.
>
> - A journal, calendar and search for your memories
> - A biography that grows month by month, with pages you can turn
> - Moods, streaks, badges and milestones
> - Letters to your future self, and this day in earlier years
>
> Reading your book and downloading your data are free. Premium lets you save or print your biography as a PDF.

## Privacy forms

What the app does today. Answer the stores' questions from this table, and check it again before submitting.

| Data | Why | Sent to |
|---|---|---|
| Email, name, optional photo | Account | Our server |
| Diary text, moods, photos | The service itself | Our server and file storage (Cloudflare R2) |
| Voice recordings | Turned into text | Our server; Groq |
| Diary text | Suggestions, biography, insights, mentor | Groq |
| Diary text and searches | Search by meaning | Cohere |
| Phone address for notifications | Reminders, once built | Google (Firebase) |
| Purchase receipt | Premium | Google or Apple |

- No advertising, tracking or sale of data is built.
- Traffic must use HTTPS when released. Tokens stay in the phone's secure storage.
- People can delete their account in the app: Settings, Delete account. Google Play also asks for a **web page** where deletion can be requested. That page does not exist yet.
- Copies in backups remain until those expire. Say so; the period is not decided (D-20).
- Check each provider's current terms on storing and training before answering for them.

## Still needed

- [ ] App ID confirmed (OD-29) and the right to use the artwork (D-42)
- [ ] Public privacy policy and account-deletion page
- [ ] Support email address
- [ ] Minimum age (D-27)
- [ ] App icon and screenshots from real phones, using invented diary text
- [ ] Permission texts checked on both phones: microphone, photos, notifications
- [ ] Premium product and price in both stores (D-28)
- [ ] Languages (OD-27)

## Release notes, first version

> Welcome to Beyond Diary. Speak or write about your day, check it, and watch your story grow.
