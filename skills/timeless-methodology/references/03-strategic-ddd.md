# Stage 3: Strategic DDD

Decide where to put the best design effort. This is the most important architectural choice in the project: teams that skip it spend two years perfecting authentication while a competitor ships better pricing.

## Classify each sub-domain

| Category | Test | Treatment |
|---|---|---|
| **Core** | If we outsourced it or used an off-the-shelf product, would we lose our identity? | Best people, deepest modeling, most testing, full tactical DDD, its own storming session |
| **Supporting** | Are the rules specific to us, though a competitor's version would look much the same? | Solid but simpler: fewer aggregates, active record or CRUD for the dull parts |
| **Generic** | Can we buy a product that does this well enough? | Buy or subscribe. Wrap it in an anti-corruption layer and don't model its internals |

Common Generic candidates: authentication, notifications, file storage, delivery, often payment processing.

## Finding the Core

The obvious answer is often wrong. "Selling books" is not core for a bookstore, since every bookstore sells books; its curated bundles with dynamic pricing might be. The Core is rarely the largest or most technically difficult part.

It follows from business strategy, so ask: "Why do customers choose you over the alternatives?" If the strategy isn't stated, propose a Core with your reasoning and have the user confirm it. If everything seems core, ask which one part they would keep if they could build only one themselves.

## Output

1. A table: `Sub-domain | Category | Reasoning | Build or buy`, naming candidate products for Generic rows.
2. After stage 4, a context map: which contexts depend on which, in what direction, and by which pattern.

| Pattern | Use when |
|---|---|
| Anti-corruption layer | The other model must not leak into ours. Default for external systems |
| Customer / supplier | The downstream team can influence the upstream one |
| Conformist | We accept the upstream model as it is |
| Partnership | Two contexts succeed or fail together and plan jointly |

Contexts also guide team boundaries: one team per context lets work proceed in parallel once the event contracts are agreed. Taking shortcuts in a Supporting domain is fine when it is a deliberate choice; write it down.
