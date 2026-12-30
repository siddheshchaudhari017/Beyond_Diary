# Document 18 — AI-Assisted Development Guidelines

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened rules for coding assistants |
| Root file | `AGENTS.md` |

Assistants must follow the approved docs. Convenience is not a reason to change architecture, invent TBD values, or weaken privacy rules.

---

## 1. Source of truth order

1. Decision log
2. PRD, SRS, user stories, FBS
3. Design docs 05–09
4. AI docs 10–12
5. Security docs 19–22
6. Engineering, testing, operations
7. `AGENTS.md`

If the user asks for a shortcut that violates a hard rule, refuse the shortcut and implement the documented rule.

---

## 2. Allowed work

- Create the monorepo skeleton in Document 14
- Implement documented modules in the Document 04 build order
- Add migrations that match Document 07
- Add tests for documented stories and security cases
- Update docs when a contract changes and the team agrees
- Use fakes in CI

---

## 3. Forbidden work

- Switching the mobile app to React
- Calling Whisper, Groq, or Cohere from Flutter
- Saving entries without preview
- Taking `raw_text` from the save client as authority
- Unscoped queries
- Client-only Premium checks
- Inventing TBD values: languages, TTLs, media limits, XP, SLOs, push provider, cloud host, password algorithm, completion formula
- LifeStory branding or prototype demo tools
- Logging diary content or tokens
- Marking tests passed without running them
- Editing applied migrations
- Mixing embedding models in one index
- Silently overwriting user-edited chapters

---

## 4. How to start a coding task

The prompt should include:

- Story or bug ID
- Doc paths
- Constraints, especially owner scoping and preview
- Target platform if mobile

Ask for a small change set. After coding, report what was run and what could not be verified.

---

## 5. Database changes

1. Propose the schema change
2. Update Document 07
3. Add a numbered migration
4. Update repositories and tests
5. Do not edit an applied migration

Vector dimension or model changes require a re-embed plan.

---

## 6. API changes

Update Document 08 first or in the same change. Keep `/v1` and the standard error object. Add authz tests.

---

## 7. Flutter changes

Match screen boards. Keep secrets out of the app. Handle loading, empty, error, and permission states. Verify Android and iOS where the change is platform-sensitive.

---

## 8. Testing honesty

If the environment cannot run tests, say so. Do not fabricate Actual Result or Pass. Until software exists, Document 24 remains Not executed.

---

## 9. Privacy while assisting

Do not paste real user diaries into prompts, logs, or tickets. Use synthetic examples. Do not ask the model to "just store everything" without owner filters.

---

## 10. Root file

`AGENTS.md` is the short form of these rules for every coding session. If Document 18 and `AGENTS.md` ever diverge, fix both in the same change.

Next: security documents.
