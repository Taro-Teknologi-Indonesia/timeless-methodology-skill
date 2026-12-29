---
name: timeless-methodology
license: MIT
description: Irwansyah's Timeless Software Development Methodology, a DDD pipeline from use cases through Gherkin, strategic DDD, Event Storming, tactical DDD and C4/ADRs to acceptance tests. Use it whenever the user mentions Timeless or "my methodology", and for any software analysis or design work - turning an idea, brief or hackathon problem into a system design, writing or reviewing use cases, Gherkin or feature files, event storming boards, bounded contexts, context maps, aggregates, domain models, class diagrams, sagas, outbox, CQRS, event sourcing, C4 diagrams, ADRs, acceptance tests, or wireframes and clickable prototypes from use cases - even if DDD is not named. Also use it when starting to code a feature with real business rules, so the design comes first. Not for small bug fixes, styling, or throwaway scripts.
---

# Timeless Software Development Methodology

Model the business first, independently of technology, then let that model drive the code, the architecture and the tests. Frameworks change; how an order gets paid does not. AI makes the boilerplate cheap, but it needs an unambiguous map of the business, and each stage here produces part of that map.

## The pipeline

| # | Stage | Takes in | Produces | Read |
|---|-------|----------|----------|------|
| 1 | Analyze the domain | Brief, expert's words | Actors, leveled use cases, glossary | `references/01-use-cases.md` |
| 2 | Specify | Use cases | Gherkin features | `references/02-gherkin.md` |
| 3 | Decide where to invest | Use cases, business strategy | Core / Supporting / Generic classification | `references/03-strategic-ddd.md` |
| 4 | Event Storming | Gherkin, use cases | Board, candidate contexts, policies, hotspots | `references/04-event-storming.md` |
| 5 | Tactical DDD | Board, glossary | Implementation-agnostic class diagram, then code | `references/05-tactical-ddd.md` |
| 6 | Connect contexts | Policies that cross contexts | Integration events, outbox, sagas, read models | `references/06-integration-patterns.md` |
| 7 | Architecture | Contexts, external systems | C4 context and container diagrams, ADRs | `references/07-architecture.md` |
| 8 | Close the loop | Gherkin, code | Automated acceptance and domain tests | `references/08-acceptance-tests.md` |

**Optional, after stage 1 or 2: prototype.** Turn use cases into wireframes or a clickable HTML prototype, so people can try the main, alternate and exception paths before anything is built. Offer it once when the product has a user interface; build it whenever the user asks. Read `references/prototype.md`.

Read a stage's reference before working on that stage, and only that one. Templates to copy are in `assets/`. `references/bookloop-example.md` follows one feature through every stage; read it when unsure how much detail a stage needs or how two stages connect.

## Choosing where to start

- **Requirements are roughly known** (most common): start at stage 1.
- **Greenfield, and nobody can say what the system should do**: run a Big Picture Event Storming first. List everything that happens in the business, cluster the events, name each cluster as a use case, then go to stage 1.
- **The user asks for one artifact** ("write the Gherkin for this", "draw the class diagram"): do that stage only. Use the upstream artifacts they have. If one is missing, derive the minimum needed, show it briefly, and say it was derived. Don't impose the whole pipeline on a small request.
- **Existing code or a legacy system**: recover the use cases and domain events from its behavior first, then classify and find contexts. Modernize Core contexts first.

The order is a loop, not a waterfall. Gherkin written at stage 2 is a first version: storming exposes edge cases, so go back and update the use cases and scenarios before moving to stage 5. When any later stage reveals a missing rule, fix the earliest artifact it belongs in and carry the change forward. Otherwise the documents drift apart and stop being trustworthy.

## Principles that hold at every stage

1. **Use the expert's words.** One term per concept, the same in the use case, Gherkin, board, diagram, code and UI. If the expert says "awaiting payment", the code says `AwaitingPayment`, never `PENDING`. Prefer "Customer" to "User" and a named state to "Status". Keep a glossary and record each correction. Write use cases, Gherkin and boards in the language the expert works in, such as Indonesian. If the code uses another language, the glossary fixes one pair per term; don't translate silently.
2. **Do not invent requirements.** Work from what is written. Offer missing scenarios or rules as labeled proposals or hotspots, not as facts. Rename a concept only for a strong reason, since renaming erases the expert's vocabulary.
3. **Failure paths are first-class.** Each exception gets a scenario, an event, and a test. Most production incidents live in paths nobody wrote down.
4. **Keep the domain pure.** No tables, ORM annotations, HTTP or vendor types in the model, class diagram or domain code. That is what makes it portable across languages and platforms.
5. **Spend design effort by category.** Full tactical DDD for Core, simpler patterns for Supporting, buy Generic and wrap it. Full DDD everywhere is over-engineering.
6. **Start as a Majestic Monolith.** One deployable, with a module per bounded context, talking only through integration events. Extract a service later when there is a concrete reason; domain code should not change when that happens.
7. **Technology comes last, and the methodology favors no language or vendor.** Write code in the project's or user's language. Choose a platform at stage 7 by the roles the design needs, and record why in an ADR. TypeScript and Cloudflare are only the book's examples. The same goes for storage: an aggregate can be state-based or event-sourced, chosen per context, without changing the model. If the user has already fixed the platform, treat it as a constraint there and keep it out of the earlier stages.

## Working with the user

The user is the domain expert, or the link to one. Shared understanding between people comes first, so:

- Confirm the cloud-level use case and the Core Domain choice before building on them. They steer everything downstream and are the costliest to get wrong.
- Ask about what only they know: strategy, business rules, wording. Settle conventional matters yourself and state what you chose.
- If they want the whole pipeline in one go or are not available, continue. Mark assumptions `ASSUMPTION:` and open questions as hotspots, and list both at the end.
- Show progress as artifacts, not descriptions of artifacts.

## Checks before moving on

| Leaving stage | Must be true |
|---|---|
| 1 Use cases | Each has a primary actor outside the system who would be satisfied by the result; exceptions are written; postconditions name concrete states |
| 2 Gherkin | Every main, alternate and exception scenario has a matching Scenario, with concrete data and verifiable Then steps |
| 3 Strategic | Every sub-domain is classified with a reason tied to business strategy; Generic ones name a product to buy |
| 4 Storming | Every scenario traces a path on the board; events are past tense; unknowns are hotspots, not silent guesses; new findings are back in the use cases and Gherkin |
| 5 Tactical | Every command on the board is a method or handler, every event a class; each invariant is enforced by exactly one aggregate root; no infrastructure in the diagram |
| 6 Integration | Every cross-context policy has an event, a handler and a compensation where a later step can fail; every consumer is idempotent |
| 7 Architecture | Every actor and external system from stage 1 is in the C4 context diagram; every bounded context is placed in a container; each hard-to-reverse choice has an ADR |
| 8 Tests | Every Gherkin scenario runs and passes, or is listed as not yet automated |

For a multi-stage design, finish with a traceability table, because it shows gaps at a glance:

`Use case | Scenario | Command | Aggregate | Event(s) | Context | Test`

## Deliverables

Follow the project's existing layout if there is one. Otherwise:

```
docs/
  glossary.md
  use-cases/<verb-phrase>.md
  features/<verb-phrase>.feature
  strategy.md              sub-domains and context map
  prototypes/<flow>.html   optional
  event-storming/<flow>.md
  domain-model/<context>.md
  architecture/c4.md
  adr/NNN-<decision>.md
```

If the user asked for a single document, use these as its sections in pipeline order.
