# Document 27 — Bug Tracking and Issue Management Guidelines

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened process |
| Tracker | One shared tracker; tool name TBD |

---

## 1. Purpose

Every defect has an ID, a severity, and an owner. Security and privacy defects are not buried in chat.

---

## 2. Types

| Type | Use |
|---|---|
| Bug | Incorrect behaviour |
| Story | Approved user story work |
| Task | Engineering chore |
| Spike | Time-boxed investigation |
| Security | Vulnerability or privacy defect |
| Decision | TBD item that blocks implementation |

---

## 3. Severity

| Level | Definition | Examples | Release impact |
|---|---|---|---|
| S1 | Cross-user leak, data loss, auth break, Premium bypass, secret leak | A reads B entry; free export writes file; raw_text overwritten | Blocker |
| S2 | Must flow broken | Cannot save, search, login, or open book | Blocker for Must stories |
| S3 | Should feature or partial defect | Mentor error, photo attach fail | Fix or defer explicitly |
| S4 | Cosmetic | Spacing, copy | Non-blocking |

A bug that logs diary text is S1.

---

## 4. Required fields

- Title
- Type
- Severity
- Platform: Android / iOS / API / Worker
- Environment
- Steps
- Expected
- Actual
- Story ID or threat ID
- Request ID or job ID
- Evidence

Do not paste diary text into public tickets if avoidable. Use entry IDs. Never paste tokens, passwords, or signed URLs.

---

## 5. Workflow

```text
Open -> Triaged -> In progress -> In review -> Verified -> Closed
```

Reopen if verification fails. S1 cannot be Closed by the author alone.

---

## 6. Triage cadence

- New S1: immediately
- S2: same day during implementation
- Others: at least weekly
- Before store submission: zero open S1, zero open S2 on Must stories

---

## 7. Labels

`android`, `ios`, `api`, `ai`, `security`, `privacy`, `billing`, `regression`, `blocked-tbd`

Use `blocked-tbd` when a case cannot run because a decision such as push provider is still open.

---

## 8. Security bugs

1. Restrict discussion to the team
2. Do not post exploit payloads that contain real user data
3. Fix, add regression test, then close
4. If a secret leaked, follow Document 17 rotation steps

---

## 9. Definition of verified

A tester other than the fixer repeats the steps on the affected platform. API bugs need the API assertion, not only a UI screenshot.

---

## 10. Mapping to tests

When a bug is fixed, add or update a case in Document 24 or 25 so it cannot return silently.

Next: **Document 28 — UAT**.
