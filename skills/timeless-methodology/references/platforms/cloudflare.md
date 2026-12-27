# Platform notes: Cloudflare

One possible port of the design, and the one used in the book. Read this only when the user has chosen Cloudflare. The roles and their needs are in `references/07-architecture.md`.

| Role | Option |
|---|---|
| Command handlers, API | Workers |
| Aggregate root instance | Durable Objects, one per aggregate ID, or D1 with a version check |
| Aggregate state and outbox | Durable Object storage, or D1 |
| Event bus | Queues |
| Simple read models | Workers KV |
| Queryable read models | D1 |
| Projector, outbox worker, process manager | Workers consuming Queues, with state in Durable Objects or D1 |
| Web UI | Pages |

- A Durable Object handles commands for its ID in one place, which suits an aggregate root. The cost is lock-in to a proprietary compute model, so record it in an ADR.
- In-memory state is lost when an object is evicted. Persist it in the object's storage.
- Queues do not keep history, so never plan to rebuild state from them.
- Check current Cloudflare documentation for limits before relying on them.
