# Stage 1: Analyzing the domain with use cases

A domain is the real-world activity the software supports, not the software: a bank's domain is money and risk, not "the core banking application". Look for its **actors, concepts, rules and events**.

Use cases analyze behavior well and structure poorly. Don't settle how concepts relate here; stages 4 and 5 do that. A use case should take minutes to write and be readable by a product owner.

## Actors

Actors are roles outside the system boundary, not job titles.

- **Primary**: starts the interaction and has the goal (Customer).
- **Secondary**: a person or system called on to fulfill the goal (Payment Gateway). Each one is a future integration point.

"The database" and "the order service" are internals, not actors.

## Is it a use case?

It must complete and give the primary actor something they value. Test: could you tell the actor you did it, and would they be satisfied? "I placed an order for you" passes. "I validated your card number format" does not.

## Levels

| Level | Nickname | Scope | Example |
|---|---|---|---|
| Summary | Cloud | Strategic, many sessions, may span days | Purchase Products |
| User goal | Kite | One complete interaction the user values | Pay for an Order |
| Subfunction | Fish | Small step reused by several use cases | Validate a Credit Card Number |

Aim mostly for kites, anchored by one or two clouds. Write a fish only when several kites share it. All clouds is a vision without a plan; all fish is a feature list without a story.

## Template

Copy `assets/use-case.md`. It is deliberately small: do not add Stakeholders, Frequency, Priority or similar fields, because long templates are neither filled in nor read.

- **Main Scenario**: the most common successful path. If you can't pick one, there are probably two use cases.
- **Alternate Scenarios**: different routes that still succeed.
- **Exception Scenarios**: paths that fail or abort, leaving the goal unmet and the system consistent.
- **Postconditions**: concrete end states for both success and failure. "The order is Paid and the authorization code is recorded", not "it works".

Name each alternate and exception, and say where it branches in plain words: "At step 3: the customer picks a stored card." Do not use Cockburn's 2a/3b numbering; it puts off non-technical reviewers.

## Order of work

1. Write the cloud-level use case with the user.
2. Draft candidate kites from its steps. The user accepts or rejects them.
3. For each kite, look for missing alternates and exceptions: rejected, timed out, unavailable, duplicated, expired, cancelled midway, changed since it was last seen. Mark the ones you added as proposals.
4. Review wording with the user and update the glossary.

## What to extract

Besides the use cases, hand on: the actor list, candidate concepts, failure modes, integration points, and a glossary draft. Note any concept that follows different rules in different use cases. That is a likely seam between bounded contexts.

## Optional: UI prototype, no code

Offer this when a quick reaction from stakeholders would help. From one use case produce:

1. ASCII wireframes, screen by screen, including failure screens
2. A component inventory per screen
3. A Mermaid screen flow

No code yet: it commits the team to a framework before anyone has agreed on the screens. The use case is the contract and the UI only a projection of it, so remove any panel or field that isn't in the use case. If something is needed, add it to the use case first.
