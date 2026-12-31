# Document 31 — Monitoring and Logging Documentation

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Status | Deepened operability baseline |
| Latency SLOs, log retention, alert thresholds | TBD |

---

## 1. Purpose

Production must be observable without leaking life records. Dashboards and alerts are required even while numeric SLOs remain TBD.

---

## 2. Logging standard

Each log line is structured JSON:

```json
{
  "ts": "2026-12-30T10:00:00Z",
  "level": "info",
  "requestId": "...",
  "userId": "...",
  "route": "POST /v1/entries",
  "status": 201,
  "latencyMs": 42,
  "jobType": null,
  "errorCode": null
}
```

Worker logs include `jobId`, `jobType`, `userId`, `attempt`, `status`.

Forbidden in logs:

- Passwords
- Access or refresh tokens
- Raw or refined diary text
- Transcripts and prompts
- Audio
- Receipts
- Signed URLs
- Provider API keys

`userId` is allowed for support correlation. Diary content is not.

---

## 3. Request identity

API generates or accepts a request ID and returns it in the error object. Jobs spawned by a user action carry a correlating ID where practical.

---

## 4. Metrics

| Metric | Why |
|---|---|
| HTTP RPS, latency, 4xx, 5xx | API health |
| Auth failure rate | Abuse / outage |
| Preview success / fallback / fail | AI quality of service |
| Whisper / Groq / Cohere error rate | Provider health |
| Job queue depth and age | Worker health |
| Embed lag; memories missing embeddings | Search freshness |
| Search latency and fallback ratio | Retrieval |
| Biography job success/fail | Book freshness |
| Billing verify failures | Premium |
| Export failures | Paid feature |
| Reminder send failures by channel | Engagement |
| Deletion job failures | Privacy |
| DB connections and ready check | Data plane |

Latency SLO numbers TBD; measure from day one of staging.

---

## 5. Dashboards

Minimum dashboards:

1. API health
2. Worker and jobs
3. AI providers
4. Billing and export
5. Reminders
6. Security: auth failures, 404 spikes on private IDs

---

## 6. Alerts

| Alert | Condition |
|---|---|
| API down | Health check fails |
| DB unavailable | Ready check fails |
| High 5xx | Sustained error spike; threshold TBD |
| Job backlog or stopped worker | `/health/jobs` fails: a job is 10 minutes late (provisional) |
| AI outage | Provider error spike |
| Billing failures | Repeated verify errors |
| Deletion failures | `delete_account` failing |
| Public bucket risk | Config drift if detectable |

Until thresholds are set, staging still alerts on process down and ready-check failure.

---

## 7. Health endpoints

- `GET /health`: process up
- `GET /ready`: database reachable

- `GET /health/jobs`: 503 when a job has waited more than 10 minutes

Watch all three from outside, every minute. The worker also logs a heartbeat each minute. A worker that is down must be visible even if the API is up.

---

## 8. Tracing

Propagate `requestId` from API to worker jobs where a user action spawned the job. Do not put diary text into trace attributes.

---

## 9. Retention and access

Log retention TBD. Access to logs is restricted to the team. Production logs are not copied into public chat.

---

## 10. Privacy checks

A release candidate fails if a capture-flow log sample contains diary text or tokens. This is TC-43. Last check: 31 December 2026, the logs of a real local run against 206 phrases of the diary, the email, the password, tokens and links. None was found.

---

## 11. Incident use

On S1:

1. Use request IDs, not diary dumps
2. Preserve logs
3. Follow Document 21 incident priorities

On-call roster TBD; a named owner is still required before production.

Next: **Document 32 — User Manual**.
