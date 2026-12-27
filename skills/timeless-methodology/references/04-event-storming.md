# Stage 4: Event Storming

Model what happens before modeling what exists. Arguing about structure first stalls; people agree on events quickly.

## Domain events

A domain event is an immutable, self-describing fact in the past tense that domain experts care about: `Order Placed`, `Payment Declined`. It carries its type, the aggregate's identity, a timestamp and the payload needed to act on it. Commands can be rejected; events can't. To undo one, issue a compensating event.

"Row Updated" or "API Called" is not a domain event. Failures the business cares about are.

## Legend

| Color | Element | Notes |
|---|---|---|
| Orange | Domain Event | Past tense |
| Blue | Command | Imperative: Place Order |
| Yellow | Actor | A human who issues commands |
| Pink / purple | External System | Non-human participant |
| Green | Read Model | View used for a query or decision |
| Tan | Aggregate | Handles the command and protects the rules |
| Red | Hotspot | Open question, problem or risk |
| Lilac | Policy | "When X, then Y": reacts to an event, issues a command |

## From Gherkin to the board

| Gherkin | Board |
|---|---|
| Given (a prior state) | The earlier event that caused it |
| When | Command |
| Then, success | Event |
| Then, failure | Exception event |
| Then "remains in state X" | Nothing new |
| Actor / external system named | Yellow / pink note |
| One event automatically causing a command | Policy |

Not every UI step is a command. Merge clicks into the intent they express, unless the domain cares about the step itself.

## Building it

1. Place events left to right in time order.
2. In front of each, put its command and who or what issues it (actor or policy).
3. Between command and event, put the aggregate or external system that handles it.
4. Add read models where someone needs information to decide.
5. Add hotspots for every unanswered question. One belonging to the whole flow can float.
6. Walk every Gherkin scenario along the board. A scenario with no path, or a path with no scenario, is a gap.

Grammar of a lane: `Actor or Policy -> Command -> Aggregate or External System -> Event -> (Policy -> ...)`.

Use one lane per step, one board per flow, and a separate, more rigorous session for the Core Domain. `assets/event-storming.md` has a Mermaid board with the colors set. Use a whiteboard tool instead if the user prefers one.

## Reading the board

- **Clusters** of events sharing an aggregate and vocabulary are candidate bounded contexts.
- **Policies that cross clusters** are the seams. Each becomes an integration event in stage 6.
- **Hotspots** show where the model is incomplete. Give each an owner; resolve those that affect aggregates or money before stage 5.
- **External systems** need an anti-corruption layer.
- **The aggregate with the most state transitions** is the center of its flow, but not necessarily the Core Domain.

Report what the board revealed, not just the board. Then update the use cases, Gherkin and context map.
