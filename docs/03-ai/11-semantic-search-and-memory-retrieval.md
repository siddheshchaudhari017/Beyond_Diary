# Document 11 — Semantic Search and Memory Retrieval Design

| Field | Value |
|---|---|
| Author | Tanmay Jadhav |
| Product | Beyond Diary |
| Date | 30 December 2026 |
| Model | Cohere `embed-v4.0` |
| Dimensions | 1536 |
| Metric | Cosine distance (`<=>`) |
| Index | HNSW `vector_cosine_ops` |
| Status | Deepened implementation design |

---

## 1. Purpose

Personal memories are short, multilingual, and private. A user should be able to ask "When did I crack the interview?" and find the matching day even if those exact words were never typed. Retrieval must never cross users.

This document specifies embedding writes, search reads, generation retrieval, fallbacks, and operational checks.

---

## 2. Invariants

| ID | Invariant |
|---|---|
| SE-INV-01 | Every search and retrieval query filters by authenticated `user_id` |
| SE-INV-02 | Documents use `input_type=search_document`; queries use `input_type=search_query` |
| SE-INV-03 | Stored vectors are 1536-dimensional `embed-v4.0` only |
| SE-INV-04 | Mixed embedding models or dimensions in one HNSW index are forbidden |
| SE-INV-05 | Owner mismatch or cross-user hits are a release-blocking defect |
| SE-INV-06 | Search snippets come from the owner's stored text, not from a generative rewrite |
| SE-INV-07 | If semantic search is unavailable, fallback stays owner-scoped keyword search |

---

## 3. Why this design

| Requirement | Response |
|---|---|
| Natural-language find | Multilingual embeddings + pgvector |
| Keyword find | ILIKE/text match on owner `raw_text` and `refined_text` |
| Privacy | `memory_embeddings.user_id` denormalised and mandatory in SQL |
| Consistency with memories | Vectors live in PostgreSQL, not a separate search cluster |
| Multilingual accuracy | Cohere `embed-v4.0` at 1536 dimensions |
| Post-save freshness | Async embed job; keyword can find the new text immediately |

---

## 4. Document text

```text
document_text = refined_text
if summary is present and not already contained in refined_text:
  document_text += "\n" + summary
source_text_hash = sha256(document_text)
```

`raw_text` remains stored for faithfulness and keyword fallback. The embedding document prefers the user-approved refined text because that is what the journal shows. Keyword search still covers both fields so a user can find original wording.

If refined text is edited later, `document_text` and hash change and a re-embed job is required.

---

## 5. Write path

```text
save or refined-text edit
  -> commit entry/memory
  -> enqueue embed_memory { memoryId, userId, textHash }
worker:
  load memory + entry where user.status = active
  abort if user deleted
  rebuild document_text and hash
  if existing row hash matches: succeed without provider call
  vector = Cohere embed-v4.0, input_type=search_document, output_dimension=1536
  upsert memory_embeddings (
    memory_id, user_id, embedding, embedding_model, embedding_dimensions,
    source_text_hash, embedded_at
  )
```

Idempotency key: `memory_id + text_hash`.

Batch backfill uses the same worker. A model change requires a full rebuild into a new index or a controlled cutover. Do not write a second model into the live index.

---

## 6. Query path

### 6.1 API

`POST /v1/search`

```json
{ "query": "When did I crack the interview?", "limit": 10, "from": null, "to": null }
```

Validation:

- Query required after trim
- `limit` required until default/max TBD are configured; server still enforces a configured maximum
- Optional `from` / `to` dates
- Optional category filter may be added without breaking owner scoping

### 6.2 Mode selection

```text
if query blank: VALIDATION_ERROR
count owner embeddings
if count = 0:
  keyword search
else:
  try embed query with input_type=search_query
  on Cohere failure: keyword search
  SQL vector search WHERE user_id = owner
```

Response `mode` is `semantic` or `keyword_fallback`.

### 6.3 Semantic SQL

```sql
SELECT m.id AS memory_id,
       e.id AS entry_id,
       e.entry_date,
       e.refined_text,
       (me.embedding <=> $2::vector) AS distance
FROM memory_embeddings me
JOIN memories m ON m.id = me.memory_id
JOIN entries e ON e.id = m.entry_id
WHERE me.user_id = $1
  AND ($3::date IS NULL OR e.entry_date >= $3)
  AND ($4::date IS NULL OR e.entry_date <= $4)
ORDER BY me.embedding <=> $2::vector
LIMIT $5;
```

Never omit `me.user_id = $1`. Never accept a client-supplied user id.

Score for display may be `1 - distance`. Ranking uses distance ascending.

### 6.4 Keyword SQL

```sql
SELECT e.id, e.entry_date, e.refined_text
FROM entries e
WHERE e.user_id = $1
  AND (
    e.refined_text ILIKE '%' || $2 || '%'
    OR e.raw_text ILIKE '%' || $2 || '%'
  )
ORDER BY e.entry_date DESC, e.created_at DESC
LIMIT $3;
```

Escape wildcard characters in the user query before ILIKE so a query of `%` cannot broaden the match unintentionally.

### 6.5 Result payload

```json
{
  "mode": "semantic",
  "results": [
    {
      "entryId": "uuid",
      "score": 0.82,
      "snippet": "truncated refined_text",
      "entryDate": "2026-05-25"
    }
  ]
}
```

Snippet length is a presentation concern. Selecting a result opens `GET /v1/entries/{id}` for the owner.

Empty query: the client does not call search, or the API returns `VALIDATION_ERROR`. Either way, no unscoped listing is allowed.

---

## 7. Pending index behaviour

A user may search immediately after save. The new memory may not yet have an embedding.

Required behaviour:

1. Semantic search still runs on existing embeddings.
2. Keyword fallback can find the new text if semantic search is unavailable.
3. After embedding succeeds, the new memory becomes semantically searchable.
4. The API must not wait on the embed job before returning save 201.

Operational check: count of owner memories missing embeddings.

---

## 8. Retrieval for generation

Biography, insights narrative, mentor, movie, and podcast retrieval return **memories**, not generated answers.

### 8.1 Always-include set

1. Milestone memories for the owner
2. Newest memories in the configured window (`BIOGRAPHY_RECENT_WINDOW_DAYS`, TBD; until set, a configured window must exist in config, not a guessed constant in code comments treated as approved)
3. Top semantic hits for the task query

Deduplicate by memory id. Sort by entry date for chapter writing.

This prevents a purely semantic retriever from dropping yesterday's entry because it was not similar to a generic chapter query.

### 8.2 Task queries

| Consumer | Example task query |
|---|---|
| Chapter update | "recent progress, challenges, and milestones" |
| Mentor | The user's mentor message, plus recent context |
| Insights summary | "this period mood, learnings, and achievements" |
| Movie / podcast | "life journey highlights and milestones" |

### 8.3 Mentor grounding

```text
retrieve owner memories
if none: reply that there is not enough recorded history
else: send only those snippets + the user message to Groq
return reply + sourceEntryIds
```

There is no API that retrieves another user's memories. Mentor must ignore requests to reveal someone else's diary.

---

## 9. Filters

| Filter | Required | Where applied |
|---|---|---|
| Owner `user_id` | Always | SQL |
| Date range | Optional | SQL on `entries.entry_date` |
| Category | Optional | SQL on `entries.category` |

Filters are applied with owner scoping, not after an unscoped vector search in application memory.

If the planner cannot combine HNSW with `user_id` well at scale, a later optimisation may use iterative filtered search or partitioning. Correctness remains owner scoping. That optimisation is not a reason to drop the filter.

---

## 10. Multilingual and cross-lingual search

Cohere `embed-v4.0` is chosen for multilingual retrieval. After the launch language list is confirmed, evaluation queries must include:

- Same-language query against same-language entries
- Query in the user's preferred language against mixed-language entries, if the UI allows that
- Keyword fallback in those languages

Until evaluation, do not claim a numeric accuracy target.

Do not translate stored entries solely to make search work. Cross-lingual retrieval is an embedding responsibility.

---

## 11. Re-embedding

Re-embed when:

- `refined_text` or summary used in `document_text` changes
- `source_text_hash` mismatches
- Embedding model or dimensions change

A dimensions change also requires a schema migration. Document 07 forbids changing `vector(1536)` without a re-embed plan.

---

## 12. Failure matrix

| Failure | Search behaviour | Durable data |
|---|---|---|
| Cohere query embed fails | `keyword_fallback` | Unchanged |
| No embeddings yet | `keyword_fallback` | Unchanged |
| pgvector query fails | Error to client; do not fall back to another user's data | Unchanged |
| Embed job fails | Journal intact; search may miss semantic match | Entry intact |
| User deleted | No new embeddings; searches fail closed | Deletion job proceeds |

---

## 13. Security tests

| ID | Test | Expected |
|---|---|---|
| SE-T1 | User A searches a phrase that exists only in user B's diary | No user B entry IDs |
| SE-T2 | User A searches immediately after own save, before embed | Own entry findable by keyword or later semantic |
| SE-T3 | SQL review / static check | Vector query contains `user_id` predicate |
| SE-T4 | Deleted user token | Search unauthenticated / rejected |

SE-T1 is release blocking (threat T10).

---

## 14. Observability

- Search latency
- Semantic vs keyword_fallback ratio
- Cohere query error rate
- Embed job failures
- Memories missing embeddings
- Owner-scope canary test in staging

Numeric SLO TBD. Dashboards are still required.

---

## 15. Evaluation protocol

When a build exists:

1. Create a synthetic owner corpus, including at least one non-English sample once the pack exists.
2. Write queries with known relevant entries.
3. Record hit quality for semantic and keyword modes.
4. Run the isolation test with a second user.
5. Do not publish an accuracy claim without that labelled set.

Pass bars TBD after the sample exists.

---

## 16. Open items

- Search default and max `limit`
- Recent-memory window for generation retrieval
- Launch languages
- Search latency SLO
- Faithfulness/relevance numeric targets

Next: **Document 12 — Intelligent Content Generation**.
