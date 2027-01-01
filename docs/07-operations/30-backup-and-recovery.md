# Document 30 — Backup and Recovery Strategy

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened strategy |
| Frequency, retention, RPO, RTO | TBD |

---

## 1. Purpose

A life record must survive disk failure, bad deploys, and operator error. Backups are mandatory before production launch. Targets are TBD; the procedures are not.

---

## 2. Scope

| Asset | Backup method |
|---|---|
| PostgreSQL | Automated host backups + point-in-time recovery if the chosen host supports it |
| Files in the database (D-58) | Part of the PostgreSQL backup, which grows by their size |
| R2 objects | Bucket versioning or equivalent object durability; exact R2 settings TBD with vendor review |
| Secrets | Secret manager recovery, not DB dumps |
| Mobile apps | Store listings; source in git |
| Config | Versioned non-secret config; secrets in manager |

Frequency and retention TBD.

---

## 3. Requirements

- Automated DB backups
- Restricted backup access
- Encryption at rest
- Documented restore steps
- Restore drill before launch and after major schema changes
- Separate production backups from developer laptops
- No production dump on shared student drives

---

## 4. What is in a DB backup

All user and derived data: accounts, sessions hashes, entries, memories, embeddings, chapters, insights, billing entitlements, jobs, letters.

Embeddings can be rebuilt from memories if a backup is older than the last embed, but the preferred restore is a consistent DB snapshot.

---

## 5. Restore procedure

```bash
DATABASE_URL=... infra/backup.sh <folder>        # one complete, checked file
DATABASE_URL=<new, empty database> infra/restore.sh <file>
```

The restore script refuses a database that already has tables, and undoes everything if one step fails. Use PostgreSQL's own tools of the server's version or newer. Prefer the host's point-in-time recovery when it exists.

1. Declare incident and name an owner
2. Stop writes if corruption is ongoing
3. Restore DB to a new instance
4. Point API/worker at restored DB
5. Verify extensions
6. Verify R2 objects for a sample of users
7. Re-enqueue missing embeddings if needed
8. Smoke test login, journal, search, book
9. Record RPO/RTO actually achieved; targets TBD
10. Write a short incident note without diary content

---

## 6. Object storage recovery

If a media object is missing after DB restore:

- Entry text remains
- Playback/photo may be unavailable
- Do not substitute another user's object

If R2 is lost and DB remains, media is lost unless object backup/versioning exists. That risk must be accepted or mitigated when vendor settings are chosen.

---

## 7. Deletion versus backups

Account deletion must still remove live data immediately from the product's point of view: access revoked, live DB/R2 deletion executed or scheduled.

Backup expiry handles residual copies according to TBD retention. Privacy copy must not claim instant removal from every backup if that is not true.

---

## 8. Bad deploy recovery

If a migration corrupts data:

1. Halt traffic
2. Restore last good backup or PITR point
3. Redeploy last good image
4. Re-run smoke tests

This is why migrations must be backward compatible or have a down plan.

---

## 9. Drill record

| Date | Environment | Restore duration | Data loss observed | Operator |
|---|---|---|---|---|
| 31 December 2026 | Development, PostgreSQL 16, 65 entries, 38 tables | 8 seconds; backup 4 seconds | None: every table had the same number of rows, and entries the same fingerprint | Project computer |
| Not run yet | Production-like host | | | |

A drill that was not run is not a pass.

---

## 10. Open items

- Cloud vendor backup features
- Frequency and retention
- RPO/RTO
- R2 versioning decision
- Who may access backups

Next: **Document 31 — Monitoring and Logging**.
