# Stage 8: Automated acceptance tests

If the Gherkin passes, the use case is fulfilled. The scenarios from stage 2 become the tests; don't write a separate, unrelated set.

## Two ways to run them

| | Cucumber | Fluent interface |
|---|---|---|
| Use for | Acceptance, end to end | Fast tests of domain logic |
| Goes through | The real API and read models | The aggregate or handler directly |
| Readers | Everyone | Developers |
| Speed | Slower, needs the app running | Unit-test speed |

Use the fluent style for most invariants and edge cases. Use Cucumber for each kite's main scenario and the important exceptions, or for everything if non-technical stakeholders read the results.

## Cucumber

- Run the unmodified `.feature` files against the app running locally in CI.
- Parameterize steps (`{string}`, `{float}`) so features share them. Don't hard-code an ID or price inside a step definition.
- Reach a Given state through real commands (place an order), not by writing a status into the database, so the tests can't start from an impossible state.
- Stub external systems at the anti-corruption layer, with controllable outcomes: approve, decline with a reason, time out.
- Read models are eventually consistent, so poll with a timeout in Then steps instead of asserting immediately.

## Fluent interface

Same Given / When / Then shape, in code:

```
given.anOrder('ORD-7723').inState('Awaiting Payment').withTotal(42.50)
when.theCustomerPaysWithCard('declined-card')
then.theFailedPaymentAttemptIsRecorded('do_not_honor')
    .theOrderRemainsInState('Awaiting Payment')
```

- Method names use the ubiquitous language.
- Each method returns the object that has the next methods, so the chain compiles.
- Assert raised events as well as state: "an OrderPaidEvent was raised with this payload" survives refactoring better than checking fields.
- Build starting states by calling domain methods or replaying events, not with test-only setters on the aggregate.

## Finishing

Every scenario is automated, or listed as not automated with a reason. Run the tests and report real results; don't claim a pass that wasn't observed. When a test exposes a rule nobody specified, return to stage 1 with it.
