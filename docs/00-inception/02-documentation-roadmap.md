# Document 00.2 — Documentation Roadmap

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Project | Beyond Diary — A Personal Biography Generator |
| Client decision | Flutter for Android and iOS; React web later if approved |
| Product name | Beyond Diary |
| Quality bar | Production-level documentation and implementation |
| Status | Package generated and deepened; remaining TBD items stay open |
| Rule | Contract changes update dependent docs together |

---

## 1. Why this order

Documents are sequenced by dependency:

1. Freeze understanding and open decisions.
2. Freeze product requirements.
3. Freeze software requirements and user stories.
4. Design architecture, data, APIs, and workflows.
5. Design AI, search, and generation behaviour.
6. Write engineering, security, testing, and operations documents.
7. Write user-facing and future-work documents last.

Writing HLD, schema, or API docs before the PRD/SRS would lock in unresolved conflicts from Stage-I.

---

## 2. Phase 0 — Inception (current)

| Order | Document | File | Depends on | Purpose |
|---|---|---|---|---|
| 0.1 | Consolidated Project Understanding Report | `docs/00-inception/01-consolidated-project-understanding.md` | Source materials | Shared factual baseline |
| 0.2 | Documentation Roadmap | `docs/00-inception/02-documentation-roadmap.md` | 0.1 | Creation order and gates |
| 0.3 | Open Decisions and Clarifications | `docs/00-inception/03-open-decisions.md` | 0.1 | Blocking questions |

**Gate:** Team approves the baseline and answers blocking decisions.

---

## 3. Phase 1 — Product and requirements

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 1 | 01 | Product Requirement Document (PRD) | `docs/01-requirements/01-prd.md` | Phase 0 approval |
| 2 | 02 | Software Requirement Specification (SRS) | `docs/01-requirements/02-srs.md` | PRD |
| 3 | 03 | User Stories and Acceptance Criteria | `docs/01-requirements/03-user-stories-and-acceptance-criteria.md` | PRD, SRS |
| 4 | 04 | Feature Breakdown Structure | `docs/01-requirements/04-feature-breakdown-structure.md` | PRD, SRS, user stories |

**Gate:** MVP scope, Flutter platforms, and non-functional expectations are approved.

---

## 4. Phase 2 — Architecture and technical design

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 5 | 05 | High-Level Design (HLD) | `docs/02-design/05-hld.md` | SRS, FBS |
| 6 | 09 | System Workflow and Interaction Documentation | `docs/02-design/09-workflows-and-interactions.md` | HLD |
| 7 | 07 | Consolidated Database Schema | `docs/02-design/07-database-schema.md` | SRS, HLD |
| 8 | 08 | API Documentation | `docs/02-design/08-api-documentation.md` | SRS, schema, HLD |
| 9 | 06 | Low-Level Design (LLD) | `docs/02-design/06-lld.md` | HLD, schema, API, workflows |

Workflow is placed before schema and API because the canonical recording/review/save flow must be fixed first. LLD is last in this phase because it needs the approved contracts.

**Gate:** Architecture, data model, and API contracts are approved.

---

## 5. Phase 3 — AI and processing

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 10 | 10 | AI Integration and Processing Design | `docs/03-ai/10-ai-integration-and-processing.md` | LLD, API |
| 11 | 11 | Semantic Search and Memory Retrieval Design | `docs/03-ai/11-semantic-search-and-memory-retrieval.md` | Schema, AI design |
| 12 | 12 | Intelligent Content Generation Design | `docs/03-ai/12-intelligent-content-generation.md` | AI design, retrieval design |

**Gate:** Embedding model, extraction schema, and generation/faithfulness rules are approved.

---

## 6. Phase 4 — Developer and engineering

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 13 | 14 | Repository and Folder Structure | `docs/04-engineering/14-repository-and-folder-structure.md` | HLD, LLD |
| 14 | 15 | Coding Standards and Best Practices | `docs/04-engineering/15-coding-standards.md` | Folder structure |
| 15 | 16 | Environment Configuration Guide | `docs/04-engineering/16-environment-configuration.md` | API, AI design |
| 16 | 13 | Developer Handbook | `docs/04-engineering/13-developer-handbook.md` | 14, 15, 16 |
| 17 | 17 | Git and Team Collaboration Guidelines | `docs/04-engineering/17-git-and-collaboration.md` | Team working method |
| 18 | 18 | AI-Assisted Development Guidelines + `AGENTS.md` | `docs/04-engineering/18-ai-assisted-development.md` and root `AGENTS.md` | All approved design docs |

`AGENTS.md` is deferred until architecture and rules are stable. Writing it now would encode undecided choices.

**Gate:** A developer can set up, code, and review against one agreed structure.

---

## 7. Phase 5 — Security and privacy

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 19 | 19 | Security Design Document | `docs/05-security/19-security-design.md` | SRS, API, HLD |
| 20 | 20 | Data Privacy and Retention Policy | `docs/05-security/20-privacy-and-retention.md` | Security design |
| 21 | 21 | Threat Modelling Document | `docs/05-security/21-threat-model.md` | Security + privacy |
| 22 | 22 | AI Safety and Validation Guidelines | `docs/05-security/22-ai-safety-and-validation.md` | AI docs + threat model |

These can start after HLD/API, but they should be finished before implementation of auth, media, and AI calls.

---

## 8. Phase 6 — Testing and quality

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 23 | 23 | Software Testing Strategy | `docs/06-testing/23-testing-strategy.md` | SRS, API, LLD |
| 24 | 24 | Test Case Documentation | `docs/06-testing/24-test-cases.md` | User stories, testing strategy |
| 25 | 25 | API Testing Documentation | `docs/06-testing/25-api-testing.md` | API docs |
| 26 | 26 | Integration Testing Documentation | `docs/06-testing/26-integration-testing.md` | HLD, AI docs |
| 27 | 27 | Bug Tracking and Issue Management | `docs/06-testing/27-bug-tracking.md` | Team workflow |
| 28 | 28 | User Acceptance Testing (UAT) | `docs/06-testing/28-uat.md` | PRD, user stories |

Test cases cannot be marked with actual results or pass/fail until software exists. Until then, Actual Result and Status will remain `Not executed`.

---

## 9. Phase 7 — Deployment, operations, and handover

| Order | Doc No. | Document | Proposed path | Depends on |
|---|---|---|---|---|
| 29 | 29 | Deployment Guide | `docs/07-operations/29-deployment-guide.md` | Environment guide, chosen host |
| 30 | 30 | Backup and Recovery Strategy | `docs/07-operations/30-backup-and-recovery.md` | Schema, privacy policy |
| 31 | 31 | Monitoring and Logging | `docs/07-operations/31-monitoring-and-logging.md` | Deployment, security |
| 32 | 32 | User Manual | `docs/07-operations/32-user-manual.md` | Approved UI flows |
| 33 | 33 | Maintenance and Future Enhancement | `docs/07-operations/33-maintenance-and-future-enhancements.md` | Full package |

The user manual should follow the Flutter screens. Future enhancements will include the deferred React web app and any UI extras that are out of MVP.

---

## 10. Folder plan

```text
docs/
  00-inception/
  01-requirements/
  02-design/
  03-ai/
  04-engineering/
  05-security/
  06-testing/
  07-operations/
```

The full package now exists. See `docs/README.md`.

---

## 11. Review protocol

For each document:

1. Draft the document.
2. Check it against this report, the approved decisions, and earlier approved documents.
3. Present it for review.
4. Revise if needed.
5. Mark it approved.
6. Start the next dependent document.

No batch generation of the full package.

---

## 12. Current next step

The documentation package is the implementation baseline. Start coding from Document 14 and `AGENTS.md`. Close remaining TBD items in `03-open-decisions.md` before treating guessed values as approved.
