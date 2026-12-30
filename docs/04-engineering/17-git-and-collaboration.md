# Document 17 — Git and Team Collaboration Guidelines

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Team | Siddhesh Kishor Chaudhari, Ayush Vishnu Chavan, Aaditya Devidas Jadhav, Tanmay Santosh Jadhav |
| Status | Deepened collaboration rules |

---

## 1. Branches

| Branch | Purpose | Rules |
|---|---|---|
| `main` | Protected, releasable | No direct commits; no force-push |
| `feature/<story>-<slug>` | Story work | Example: `feature/us-06-preview-save` |
| `fix/<id>-<slug>` | Defects | Example: `fix/s1-search-scope` |
| `docs/<slug>` | Documentation | Contract updates |
| `release/<version>` | Optional release hardening | Store submission |

Keep branches short-lived. Rebase or merge `main` before review if the branch is stale.

---

## 2. Commits

```text
feat(entries): persist preview only after save
fix(search): enforce user_id on vector query
test(billing): reject export without entitlement
docs(schema): add preview_sessions
chore(api): add health module
```

One logical change per commit where practical. No secrets. No generated junk. No real diary text in fixtures committed to git.

---

## 3. Pull requests

PR description must include:

- Story or bug ID
- Summary of behaviour change
- Test evidence
- Doc updates, or an explicit statement that contracts did not change
- Platform notes for Android/iOS if relevant

At least one other team member reviews. The author does not self-approve.

### Review focus

- Hard rules in `AGENTS.md`
- Authz and owner scoping
- Migrations
- Flutter/API contract match
- Tests actually run
- No invented TBD values
- Screen-board fidelity for UI stories

---

## 4. Merge

Use squash or merge commits consistently for the repository. Keep `main` green. Resolve schema conflicts by adding a new migration, not by editing an applied one.

---

## 5. Suggested module ownership

| Area | Coordination |
|---|---|
| Mobile UI | Shared, screen-board fidelity |
| API/domain | Shared, contract-first |
| AI adapters | One coordinator, others review |
| Billing and stores | Shared before submission |
| Docs | Author of the code change updates contracts |

Ownership is coordination, not a silo. Cross-module PRs need reviewers from both areas.

---

## 6. Documentation changes

A contract change is incomplete until Documents 06–08 and affected tests match. `AGENTS.md` changes when a hard rule changes.

Approved requirements 01–04 change only with team agreement.

---

## 7. Secrets incidents

If a secret is committed:

1. Revoke/rotate it immediately
2. Remove it from the working tree
3. Treat git history as leaked
4. Record the incident without pasting the secret again

---

## 8. Issue tracker link

Defects follow Document 27. PRs that fix S1/S2 bugs must name the bug ID.

---

## 9. Academic collaboration

The team may share this repository with the project guide. Do not share production credentials or real user diaries with anyone outside the operating need.

Next: **Document 18 — AI-Assisted Development**.
