# Stage 6: Connecting bounded contexts

Contents: bounded contexts, outbox, sagas and process managers, idempotency, CQRS, persistence (state-based or event-sourced).

## Bounded contexts

Within a context each term means exactly one thing. The same real-world concept appears differently in each: Payment is a status on the Order in Ordering, an aggregate root in Billing, and absent from Inventory. Show this in a table, `Concept | Context A | Context B`, because it stops people sharing classes.

- **Domain events** stay inside a context.
- **Integration events** are plain, versioned DTOs that cross contexts through an event bus. Translate from one to the other at the edge.
- Contexts share IDs, never entities or database tables.

Layout, one module per context:

```
src/
  shared/
    domain/          aggregate-root, domain-event
    integration/     integration-event, event-bus
  ordering/
    domain/          order, events/
    application/     place-order.usecase
    infrastructure/  repository, integration handlers, adapters
  billing/ ...
  inventory/ ...
```

`shared/` holds only technical base types, no business concepts. Start with an in-memory event bus; extracting a service later means changing the bus implementation, not the domain.

## Transactional outbox

Saving state and then publishing can lose the event if the broker is down. So write the aggregate's state and its events to an `outbox` table **in the same transaction**. A background worker publishes unprocessed rows and marks them processed.

This guarantees at-least-once delivery, so duplicates will occur and consumers must be idempotent.

Outbox row: `id (event ID), aggregate_id, aggregate_type, event_type, payload, occurred_at, processed`.

## Sagas and process managers

Use one when a process spans contexts. Every chain of cross-context policies on the board is a candidate.

- **Choreography**: each context reacts to events. Fine for two or three steps; hard to follow beyond that.
- **Process manager (orchestration)**: a stateful component listens to events and issues the next command. Prefer it when there are compensations, timeouts or branches.

You cannot roll back across services, so each step that a later step can invalidate needs a **compensating action**, such as `RefundPayment` when stock can't be reserved. Design it as a table before coding:

`Step | Command | Success event | Failure event | Timeout | Compensation`

For every process manager:
- Persist its state, saved together with the commands it issues. In-memory state is lost on restart.
- Protect against concurrent updates with a version check or by serializing per process ID.
- Decide what happens when an event arrives twice, late or out of order.
- Define what happens when a compensation itself fails: retry, then alert a person.

## Idempotency

Processing an event twice must equal processing it once. Record handled event IDs in the same transaction as the effect. Checking current state ("already Paid?") is enough only for simple cases.

## CQRS

Do not load aggregates to serve lists and dashboards. Build read models shaped for the screen or query; the green notes on the board tell you which. A projector consumes events and updates them. It must be idempotent and able to rebuild from scratch.

CQRS doesn't require event sourcing, but event sourcing does require read models. Reads lag writes slightly, so tell the user where that will be visible and how the UI deals with it.

## Persistence: state-based or event-sourced

Both implement the same domain model. The use cases, Gherkin, board, class diagram and aggregate methods do not change; only the repository and what surrounds it do. Follow the user's choice if they have made one.

| | State-based | Event-sourced |
|---|---|---|
| Source of truth | Current state, in rows or a document | The aggregate's stream of events |
| Save | Upsert the state and insert the events into the outbox, in one transaction | Append the new events to the stream |
| Load | Map the stored state to the aggregate, raising no events | Replay the stream through the `on` methods |
| Concurrent saves | Version column | Expected stream version on append |
| Publishing | Outbox worker | Subscription that reads the store from a saved position; no separate outbox if the store supports this |
| Queries | Same tables, or read models | Read models, always |
| History | Only what was explicitly kept | Complete |
| Changing the model | Data migration | Event versions and upcasters; stored events are never edited |

**Choosing.** Decide per bounded context, or even per aggregate, not once for the whole system. A state-based Ordering and an event-sourced Bundle Pricing work together, because contexts only exchange integration events.

- Suggest state-based by default. It is simpler to build, query and operate, and fits Supporting domains.
- Suggest event sourcing when history itself has business value: audit, "what did we know on that date", disputes, or new analyses over old data. That is most often a Core Domain.
- Avoid it in Generic and simple Supporting domains.
- Record the choice and its costs in an ADR.

**Rules for event-sourced aggregates**
- State changes only in `on` methods, and events carry everything those methods need. Anything not in an event is lost on reload.
- `on` methods are deterministic: no clock, random values, or external calls. Such values are decided in the command and stored in the event.
- Append with the expected version. On conflict, reload and decide again.
- Stored events are a permanent contract. Keep them separate from integration events, so other contexts don't depend on them.
- Add snapshots only when replay is measurably slow. They are a cache, never the source of truth.
- Plan how to delete personal data before storing any, since the stream is immutable.
- Replaying or rebuilding a projection must not repeat side effects such as emails or payments.

**Switching later.** Because state changes go through events in both styles, the domain code can stay mostly as it is. History from before the switch cannot be recovered, though: each existing aggregate starts its stream with an opening event such as `OrderImported` that carries its current state. If history will matter one day, keep the published events from the start.
