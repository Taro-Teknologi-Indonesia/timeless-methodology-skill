# Optional: prototypes from use cases

A prototype lets people see and try what a use case describes before anything is built. Reading "the payment is declined" gets a nod; clicking into it gets "wait, what happens to my order?" That reaction is the point.

It is optional. Skip it for systems without a user interface, and for use cases nobody disputes.

## Two kinds

| | Wireframes | Clickable prototype |
|---|---|---|
| What | ASCII screens, component inventory, Mermaid screen flow | One HTML file people open and click through |
| Use when | A quick check in chat or in a document | Stakeholders need to try the flow, or the flow has several branches |
| Needs | Drafted use case | Main, alternate and exception scenarios written |

When the use cases of a product with a UI are ready, offer the choice once: none, wireframes or clickable. If the user asked for one, build it without asking again. The best moment is after stage 1 or 2, while changes are still cheap.

## Rules for both

- **The use case is the contract; the screens are a projection of it.** Every screen, field and button traces to a step. If something useful is missing, propose it in the use case first, then draw it.
- **Show the failures.** Every alternate and exception scenario must be reachable.
- **Use the glossary.** Buttons, states and messages use the expert's words and language.
- **Sample data only**, and the same values as the Gherkin where it exists. No real people, credentials or payment details, and no copy of another company's branding.
- **It is not the product.** No framework, backend, API or business logic. It is thrown away once it has answered its questions; production code starts from the domain model at stage 5. Tell the user this, since a working-looking screen suggests the software is nearly done.

## Clickable prototype

Copy `assets/prototype.html` and replace two parts: the screens (`<template data-screen>`) and the `prototype` data. Leave the engine alone. It is one file with no dependencies, so it opens in any browser.

It gives the reviewer:
- the app on one side, and on the other the use case with the current step marked
- buttons for what happens outside the app, such as the Payment Gateway declining, so exceptions can be tried on purpose
- the current state of the domain concepts, such as Order state
- a list of paths tried and not yet tried
- notes per step, copied out as Markdown
- a button that hides the use case, for a clean demonstration

### Steps

1. List the screens the scenarios need. Several steps can share a screen, and a system step with nothing to see needs none.
2. Copy the scenario names, steps and postconditions word for word from the use case into the data.
3. Write a node for each point in the flow. In-app choices go under `on`. Answers from a secondary actor, timeouts and anything else the primary actor does not control go under `ask` and `answers`.
4. Put `scenario` on the choice that starts an alternate or exception, and `end: true` where the use case ends.
5. Put the preconditions in `state`, and each change in `set`, using the state names from the glossary.
6. Show hotspots at the node where they matter, instead of quietly choosing an answer.
7. To join use cases, such as Place an Order and then Pay for an Order, use `go: 'pay-for-an-order#choose'`. Build one use case at a time and keep a file to one cloud-level flow.
8. Set `lang` to `id` for Indonesian labels around the app. For another language, add its labels to `LABELS`.

Keep the plain look by default: it keeps the conversation on the flow, not on colors. If the user wants it closer to the final product, change the variables at the top of the file and the markup of the screens. Set `device` to `phone` or `desktop` according to where the actor works.

### Check it

The page checks itself when it opens and lists any mismatch at the top: a button that does nothing, a missing screen, a scenario no path finishes. The same list is in `window.prototypeProblems`. Open it in a browser if one is available, click through every scenario, and fix all problems before handing it over. If no browser is available, trace each scenario through the nodes by hand and say it was not opened.

Save it as `docs/prototypes/<flow>.html`. Where the environment can show or host a page, show it there too.

## After the review

Prototype feedback is input to the pipeline. For each note, decide:

| The note is about | Goes to |
|---|---|
| A missing path or rule | The use case, then its Gherkin |
| A wrong or confusing term | The glossary, then everywhere it appears |
| A question nobody can answer | A hotspot |
| Layout or wording only | The prototype, or the later UI design |

Update the use case first, then the prototype, so they never disagree. A prototype that produced no changes is a good sign, but check that reviewers tried the exception paths.
