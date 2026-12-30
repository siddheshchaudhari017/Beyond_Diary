# Document 23 — Software Testing Strategy

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened strategy |
| Execution | Software not built yet; all cases remain Not executed |

---

## 1. Objectives

Prove the approved stories, prevent cross-user leaks, verify preview/save and Premium rules, and confirm Android and iOS journeys before store release.

Testing must show that Beyond Diary is a private, faithful life record. A green UI with a missing owner filter is a failed release.

---

## 2. Quality gates

| Gate | Required before |
|---|---|
| Unit + API tests with fakes | Merge to `main` |
| Isolation tests T2/T10 | Merge of any private read/search |
| Staging integration | UAT |
| Device tests on Android and iOS | Store submission |
| UAT Must journeys | Store submission |
| No open S1 defects | Store submission |

Numeric performance SLOs TBD. Until then, measure and record latency. Do not invent pass numbers.

---

## 3. Test pyramid

| Layer | Intent | Examples |
|---|---|---|
| Unit | Fast, no network | Streak timezone rules, entitlement predicate, DTO validators, faithfulness heuristic, refresh rotation |
| Widget / Flutter unit | UI states | Preview save/discard, empty journal, Premium paywall |
| API | Postgres + fake AI | Authz, preview/save, search scope, raw text immutability |
| Integration | Staging + live or fake providers | R2 upload, Whisper/Groq preview, billing sandbox, reminders |
| Mobile integration | App + API | Onboarding to save, book read |
| Device | Hardware | Mic, notifications, billing, local PDF save |
| UAT | Humans | Screen-board journeys |
| Security | Adversarial | UUIDOR, signed URL misuse, export bypass |
| Resilience | Fault injection | Groq down, embed job fail, worker down after save |

---

## 4. Environments

| Environment | What runs | Data |
|---|---|---|
| CI | Unit + API with fake AI, test Postgres | Synthetic A/B users |
| Staging | Integration, live providers, store sandbox | Synthetic diaries |
| Production | Smoke checks only | Real users; no destructive tests |

CI must not depend on live Groq, Whisper, or Cohere.

---

## 5. Test data

- Synthetic entries only
- Two users minimum for isolation
- English samples now; additional languages after the pack is named
- No production dumps
- No real classmate diaries

---

## 6. Traceability

| Story | Primary cases |
|---|---|
| US-01 to US-02, US-21 | TC-01 to TC-04 |
| US-04 to US-07, US-22 | TC-05 to TC-10 |
| US-08 to US-12 | TC-11 to TC-15, TC-28 |
| US-13 to US-15 | TC-16 to TC-18, TC-29 |
| US-03 | TC-19 |
| US-18 to US-19 | TC-20 to TC-23 |
| US-16, US-20, US-23, US-17, US-24 | TC-24 to TC-27, TC-29 |
| Security | TC-30 and Documents 25–26 |

Full procedures live in Document 24. API cases live in Document 25.

---

## 7. AI testing

| Kind | Where | Pass rule |
|---|---|---|
| Contract | CI fakes | Schema, fallback, no auto-save |
| Live transcription/extraction | Staging small suite | Record quality; numeric bar TBD |
| Faithfulness | Staging sample | Count unsupported events; bar TBD |
| Isolation | CI and staging | No cross-user context |

Do not claim multilingual accuracy until the language pack and evaluation set exist.

---

## 8. Non-functional testing

| Area | Approach |
|---|---|
| Performance | Measure preview, save, journal, search, export; SLOs TBD |
| Reliability | Save durable if worker is down; jobs retry; previous chapters kept |
| Scalability | Search query includes owner filter; media uses signed URLs |
| Usability | Screen boards, light/dark, empty/error states |
| Operability | Health/ready, redacted logs |
| Security | Threat-model blockers |

---

## 9. Platform matrix

| Flow | Android | iOS |
|---|---|---|
| Email auth | Required | Required |
| Google login | Required | Required |
| Apple login | Where supported | Required |
| Voice | Device | Device |
| Push reminder | After provider chosen | After provider chosen |
| Email reminder | Required | Required |
| Billing sandbox | Play | StoreKit |
| Local PDF | Device storage | Device storage |

---

## 10. Entry and exit

Entry: feature implemented against docs.

Exit for release:

- Must stories pass
- No S1 bugs
- Security tests T2/T3/T6/T10 pass
- UAT journeys pass on both platforms
- TBD items that block a flow are either decided or the flow is explicitly incomplete

Should stories (media attach, mentor, magical features) must either pass or be explicitly deferred in writing.

---

## 11. Defect handling

Follow Document 27. Security, data-loss, auth break, and Premium bypass are S1 and block release.

---

## 12. Responsibilities

| Role | Duty |
|---|---|
| Author | Tests for the change |
| Reviewer | Check isolation and hard rules |
| QA/UAT owner | Run Document 28 on devices |
| Release owner | Confirm gates |

Exact person names TBD by the team; the duties are not optional.

---

## 13. Honesty rule

Do not mark a case Pass unless it was executed. If a device or provider is unavailable, mark Blocked and say why.

Next: **Document 24 — Test Cases**.
