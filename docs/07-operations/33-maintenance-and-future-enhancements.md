# Document 33 — Maintenance and Future Enhancement Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened maintenance baseline |

---

## 1. Purpose

After launch, Beyond Diary needs routine care: dependencies, models, stores, backups, and documentation. Future work must not silently break privacy or faithfulness rules.

---

## 2. Routine maintenance

| Cadence | Work |
|---|---|
| Continuous | Monitor errors, jobs, AI cost, billing failures |
| Daily during launch week | Review S1/S2, failed jobs, reminder failures |
| Weekly | Defect triage, dependency alerts |
| Monthly | Backup restore check, access review, cost review |
| Per release | Store builds, migration check, smoke tests, UAT subset |
| On key leak | Rotate secrets immediately |
| After prompt/model change | Re-run faithfulness sample and isolation tests |

---

## 3. Model and prompt maintenance

- Version prompts (`extract_v1`, `chapter_v1`, `mentor_v1`)
- Re-embed if Cohere model or dimensions change
- Never mix embedding models in one index
- Re-evaluate multilingual search after the language pack is chosen
- Track fallback rate, validation failures, and hallucination reports
- A provider or model change is a release event

---

## 4. Store and identity maintenance

- Renew certificates and billing products
- Re-verify Sign in with Apple and Google sign-in after SDK updates
- Watch subscription restore issues
- Keep privacy forms aligned with actual processors

---

## 5. Data maintenance

- Sweep expired preview sessions
- Re-enqueue missing embeddings
- Clean orphan media that never reached `ready`
- Confirm deletion jobs complete
- Do not run unscoped "cleanup" SQL

---

## 6. Open items to close

These remain TBD and must not be invented in code:

| ID | Item |
|---|---|
| D-07b | Launch language list |
| D-12 | Cloud host and region |
| — | Push provider |
| — | Password hashing algorithm and password policy |
| — | Access/refresh TTLs |
| — | Preview TTL |
| — | Signed URL TTL |
| — | Media types and size limits |
| — | Search default/max limit |
| — | AI timeouts and job max attempts |
| — | XP award and level curve |
| — | Badge unlock thresholds |
| — | Biography recent window, chapter grouping, completion formula |
| — | SLOs and alert thresholds |
| — | Backup frequency, retention, RPO/RTO |
| — | Log retention |
| — | Physical deletion schedule |
| — | Minimum Android/iOS versions |
| — | Crisis response copy |
| — | Flutter state-management library |
| — | Identity account-linking policy |
| — | Age gating if stores require it |

Close a TBD by recording the decision in the decision log and updating affected docs.

---

## 7. Future enhancements

Approved later or optional work:

- React web app
- Memory consolidation and evidence-gated writing from the research paper
- Additional languages after evaluation
- Stronger movie/podcast media pipeline
- Certificate pinning
- Admin tooling, only with a new security review and a new user class decision

Out of scope until separately approved:

- Public social profiles
- LifeStory prototype demo tools
- Silent auto-save without preview

---

## 8. Documentation upkeep

Contract changes update schema, API, LLD, tests, and `AGENTS.md` together. Do not let code drift from docs.

Requirements 01–04 change only with team agreement.

---

## 9. End of package

This completes the deepened documentation set. Implementation can start from the monorepo structure in Document 14, following the build order in Document 04 and the hard rules in `AGENTS.md`.

TBD items stay explicit until the team decides them.
