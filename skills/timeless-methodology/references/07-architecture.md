# Stage 7: Architecture with C4 and ADRs

## C4 levels

Draw **Context** and **Container** diagrams. They are normally enough to communicate the whole architecture. Skip the Component diagram, since the class diagram already covers the inside, unless the user asks for it.

- **Level 1, Context**: the system as one box, with every actor and external system from stage 1.
- **Level 2, Container**: deployable units and data stores. Group them by bounded context. Label each with its technology and responsibility, and distinguish synchronous calls from asynchronous events (solid and dashed).

Each container should trace to a bounded context, or to a role in the table below. If it traces to neither, ask why it exists. Include a legend. Mermaid flowcharts with subgraphs lay out more reliably than Mermaid's C4 syntax.

A Majestic Monolith appears as one application container with its contexts named inside it. Draw separate services only where there is a reason to deploy them separately.

## Map roles to a platform

The methodology does not prescribe a platform. The design needs the roles below; any platform that meets the needs will do. Use the one the user has chosen. If none is chosen, compare two or three candidates against the needs, the team's skills and the cost, then record the choice in an ADR. Never default to a vendor because it appears in an example.

| Role | Needs | Typical kinds of technology |
|---|---|---|
| Command handlers, API | Stateless compute | Web service, container, serverless function |
| Aggregate root instance | Commands for one ID take effect one at a time | Version check or row lock in a database, actor per ID |
| Aggregate state and outbox | One transaction covering both | Relational database, or a document or key-value store with transactions |
| Event bus | At-least-once delivery, retries, dead letters | In-memory bus in a monolith (relies on the outbox for retries), message broker, managed queue |
| Read models | Shaped for the query, eventual consistency is fine | Tables or views, key-value store, search index |
| Projector, outbox worker, process manager | Background work whose state survives a restart | Worker process or consumer, with its state in a database |
| Web UI | Hosting | Any |

Fill in a table with the columns `Role | Chosen technology | How it meets the need` and include it with the container diagram. A Majestic Monolith with one relational database can fill every role, and is a sound default when nothing calls for more.

Two rules hold on every platform:
- A queue or broker that deletes messages once they are consumed is not an event history. Keep aggregate state, or the event store, in persistent storage.
- Updating state and then publishing is the dual write the outbox prevents. Store the event with the state first, then publish.

Platform notes, to read only when that platform is the one in use:
- Cloudflare: `references/platforms/cloudflare.md`

For any other platform, work from the roles table and check current product documentation for limits and guarantees.

## Architecture Decision Records

Write one for each decision that is costly to reverse: platform, event sourcing, monolith or services, consistency strategy, bought products. Store them in version control and use `assets/adr.md`.

- One decision per record, with sections Status, Context, Decision, Consequences.
- The Context explains the forces in domain terms, including what the invariants require.
- Consequences must include negatives, such as vendor lock-in. An ADR with only positives hasn't been thought through.
- Don't rewrite an accepted ADR. Supersede it with a new one.
