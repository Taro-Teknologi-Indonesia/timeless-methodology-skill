# Timeless Methodology for Claude

A Claude skill that designs software from the business up. It follows the Timeless Software Development Methodology by Irwansyah: understand the domain first, then let that model drive the code, the architecture and the tests.

It favors no programming language, no cloud vendor and no storage style: aggregates can be state-based or event-sourced. Gherkin can be written in the language your domain experts speak, with a ready template for Indonesian.

## What it does

| Stage | You get |
|---|---|
| 1. Analyze the domain | Actors, leveled use cases, glossary |
| 2. Specify | Gherkin features |
| 3. Decide where to invest | Core, Supporting and Generic sub-domains |
| 4. Event Storming | Board, bounded contexts, open questions |
| 5. Tactical DDD | Class diagram, aggregates, events, code |
| 6. Connect contexts | Outbox, sagas, read models |
| 7. Architecture | C4 diagrams and ADRs |
| 8. Close the loop | Automated acceptance tests |

You can run the whole pipeline or ask for a single stage.

**Optional: clickable prototypes.** Turn your use cases into a single HTML file that anyone can open and click through, including what happens when things go wrong. The use case is shown beside the screens, with the current step marked.

## Install

**Claude Code**

```
claude plugin marketplace add Taro-Teknologi-Indonesia/timeless-methodology-skill
claude plugin install timeless-methodology@taro-teknologi
```

**Claude on the web or desktop**

1. Open **Plugins** in the sidebar and choose **Add**, then **Add marketplace**.
2. Enter `https://github.com/Taro-Teknologi-Indonesia/timeless-methodology-skill`.
3. Add **Timeless Methodology** from the list.

On Team and Enterprise plans, an owner may need to do this. Code execution must be turned on for skills to work.

## Try it

- "Use the Timeless methodology to design a clinic appointment system."
- "Write the use cases for returning a rented car, including what can go wrong."
- "Make a clickable prototype from these use cases."
- "Convert this use case to Gherkin in Indonesian."
- "Review these aggregates. Are the boundaries right?"

## The book

The skill condenses the method. The reasoning and the full worked example are in the book: [Timeless Software Development Methodology in AI Era and Beyond, with DDD and C4](https://leanpub.com/timelesssoftwaredevelopmentmethodology).

## License

The contents of this repository are under the [MIT License](LICENSE). The book is not part of this repository and remains © 2026 Irwansyah.
