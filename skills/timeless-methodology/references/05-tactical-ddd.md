# Stage 5: Tactical DDD

Contents: class diagram, building blocks, aggregate rules, state changes through events, implementing in a language, services, repositories.

## Class diagram first

Draw one per bounded context, before code. It uses plain UML (`<<abstract>>`, `<<interface>>`, `<<enumeration>>`, `-` private, `+` public) and contains no tables, ORM annotations or framework types. The same diagram should be implementable in TypeScript, C#, Java or Go, or as pure functions over immutable state in Elixir or F#. Template: `assets/class-diagram.md`.

Include aggregate roots, internal entities, value objects, state enums and events. Name states in the ubiquitous language.

## Building blocks

| Block | Identify it by asking | Rules |
|---|---|---|
| Value Object | Same attributes, same thing? | Immutable, compared by value, validates itself. Money, Address |
| Entity | Does it keep its identity while its attributes change? | Compared by ID. Has a lifecycle |
| Aggregate | What must be consistent together at the end of a transaction? | One root, one consistency boundary |
| Domain Event | Does an expert care that it happened? | Immutable, past tense, has an event ID |
| Domain Service | Is it a business rule that fits no single entity? | Stateless, pure domain logic |
| Repository | - | An interface in the domain, for aggregate roots only |

Prefer value objects to primitives for anything with rules. Represent money in minor units or a decimal type, never floating point.

## Aggregate rules

**Boundary**
1. It contains everything needed to enforce its invariants, and nothing more.
2. One transaction modifies one aggregate.
3. Refer to other aggregates by ID, never by object reference.
4. Keep it small. If something can exist on its own and its parent doesn't need it to enforce a rule, make it a separate aggregate.
5. Between aggregates, use eventual consistency through events.

**Root**
1. It has a global identity; internal entities need only local ones.
2. It is the only entry point. Outside code never holds internal entities.
3. Every state change goes through one of its methods, and it enforces every invariant.
4. It creates its own internals: `order.addItem(...)`, not an `OrderItem` passed in.
5. It returns value objects, DTOs or copies.

## State changes through events

A public method checks the invariant and raises an event. The base class records the event and immediately calls the matching `on<Event>` method, which alone changes state. Collect events on the aggregate; do not use a static `DomainEvents` class.

Follow this for every transition, including creation. It gives the outbox something to publish and lets the same `on` methods rebuild state if the aggregate is event-sourced, now or later. Two consequences:

- An `on` method never validates or raises. It applies a fact.
- The event must carry everything the `on` method needs. If Gherkin says the authorization code is recorded on the order, the code belongs in `OrderPaidEvent`.

Give each event an explicit, stable type name. It is stored in the outbox and read by other contexts, so it must survive a class rename or a port to another language.

The shape, in pseudocode:

```
aggregate Order
  state: status, total, authorizationCode

  command pay(authorizationCode)
    require status is AwaitingPayment        // check the invariant
    require authorizationCode is present
    raise OrderPaid(id, total, authorizationCode)

  on OrderPaid(e)                            // apply the fact, nothing else
    status = Paid
    authorizationCode = e.authorizationCode
```

## Implementing in a language

The methodology does not prescribe a language. Use the project's existing one, or the one the user chose. If neither exists, ask, since the team's skills decide it. Never default to a language because an example uses it.

Keep the guarantees and express them in the language's own idiom. Don't transliterate class hierarchies into a language that has none.

| Guarantee | Class-based (C#, Java, Kotlin, TypeScript) | Go, Rust | Functional (Elixir, F#, Clojure) |
|---|---|---|---|
| Only the root changes state | Private fields, public methods | Unexported or private fields, methods on the type | Functions in one module own the data; every change returns a new value |
| Value objects are immutable and compared by value | Record or readonly class | Small struct passed by value, built by a validating constructor | Plain immutable data with a validating constructor function |
| Events are collected, then applied | `AggregateRoot` base class | Embedded struct or a field holding events; dispatch by type switch or match | `decide(state, command) -> events` and `evolve(state, event) -> state` |
| Broken invariants are reported | Exception or result type | Error or `Result` | Tagged tuple or result type |
| Repository and gateway are abstractions | Interface | Interface or trait | Behaviour, protocol or function argument |

In every language: domain code imports no framework, database or HTTP package; names follow the glossary; and the domain tests cover the same Gherkin scenarios. A port is correct when the same scenarios pass.

Full code, to read only when that language is in use:
- TypeScript: `references/languages/typescript.md`

For any other language, work from the pseudocode, the table and the class diagram. If the project already has a base aggregate or a DDD framework, use that instead of writing a new one.

## Services

**Domain service**: a business rule spanning concepts, such as choosing a payment route. It computes and decides.

**Application service / command handler**: orchestrates one use case. Load the aggregate, call external systems through interfaces, call one aggregate method, save. It contains no business rules: an `if` about business state belongs in the aggregate or a domain service.

```
handle PayForOrder(commandId, orderId, cardToken)
  order = orders.find(orderId), or fail "Order not found"
  fail unless order is awaiting payment
  result = gateway.authorize(order.total, cardToken, idempotencyKey = commandId)
  if result is unreachable: return it          // caller schedules the retry
  if result is approved:    order.pay(result.code)
  if result is declined:    order.declinePayment(result.reason)
  orders.save(order)
  return result
```

Points to carry over to other designs:

- The status check before the gateway call avoids charging for an order already paid. The aggregate still enforces the rule.
- The idempotency key makes a retry after a crash safe.
- Commands carry a card token, not raw card data.
- If a use case must change two aggregates, such as debiting a Wallet and paying an Order, don't save both in one handler. Change one, then let its event drive the other (stage 6).

## Repositories

The interface (`find`, `save`) lives in the domain; the implementation lives in infrastructure, so the domain never knows how it is stored. Use a separate persistence model, guard against concurrent saves with a version, and clear events only after the commit succeeds.

An aggregate can be stored in either of two ways, and the interface is the same for both:

- **State-based**: save current state and new events in one transaction (outbox). Reload through a `rehydrate` factory that raises no events.
- **Event-sourced**: append new events to the aggregate's stream. Reload by replaying them through the `on` methods.

How to choose, and the rules for each: `references/06-integration-patterns.md`, section "Persistence".

Supporting domains can use something simpler. Generic domains get only an adapter.
