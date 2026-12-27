# Stage 6: Connecting bounded contexts

Contents: bounded contexts, outbox, sagas and process managers, idempotency, CQRS, event sourcing.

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

CQRS doesn't require event sourcing. Reads lag writes slightly, so tell the user where that will be visible and how the UI deals with it.

## Event sourcing: opt in deliberately

The event stream becomes the source of truth and state is rebuilt by replaying the `on` methods. The gains are a complete audit log, time travel, new projections from old data, and debugging by replay. The costs are eventual consistency, event versioning (upcasters), snapshots and projection rebuilds.

Default to state plus outbox. Consider event sourcing for a Core Domain where audit or history is itself valuable, and record it in an ADR. Avoid it in Generic and simple Supporting domains. Events that hold personal data need a deletion plan, since the log is immutable.
