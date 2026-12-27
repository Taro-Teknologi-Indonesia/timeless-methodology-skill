# Stage 2: From use case to Gherkin

Use cases are for discovery; Gherkin is for specification. It removes ambiguity ("recorded" where? "debited" by how much?) and can be executed. If something can't be written in Gherkin, it isn't understood well enough to test.

## Conversion

| Use case | Gherkin |
|---|---|
| Name | Feature, with As a / I want / So that |
| Preconditions | Given (Background when shared by all scenarios) |
| Trigger | When |
| Main scenario | First Scenario |
| Each alternate scenario | Its own Scenario |
| Each exception scenario | Its own Scenario |
| Postconditions | Then |
| Same logic, different data | Scenario Outline with Examples |

Start from `assets/feature.feature`, or `assets/feature.id.feature` for Indonesian. Keep the three comment banners (Main, Alternate, Exception) so each scenario can be traced to the use case.

## Rules

- **Concrete data.** `ORD-7723`, `$42.50`, `"do_not_honor"`. Anyone should be able to reproduce the scenario by hand.
- **State both the change and the result.** "The wallet is debited by $42.50" and "the wallet balance becomes $77.50".
- **Say where things are recorded.** "The authorization code is recorded on the order."
- **Assert what must not happen** when it matters: "no authorization request is sent to the Payment Gateway".
- **On failure, assert the state that remains**: "the order remains in the Awaiting Payment state".
- **One triggering intent per scenario.** Several When/And steps are fine if they build up to a single command.
- **Then steps must be verifiable** from outside. Avoid "the system handles it correctly".
- **Use Scenario Outline** when only the data varies, so a new case is a new row. Keep separate scenarios when behavior differs.
- Use glossary terms and exact state names.

When a use case doesn't say enough to write a step, that is a finding. Ask, or write the scenario with a `# HOTSPOT:` comment. Don't quietly choose a rule.

## Writing Gherkin in another language

Gherkin is not tied to English. Write it in the language the domain expert speaks, because they have to review it. Follow the user's choice, or the language of the existing use cases and features. Cucumber's parser supports dozens of languages: put `# language: <code>` on the first line and use that language's keywords. Check that the project's own BDD tool supports the language too.

Indonesian (`# language: id`), template in `assets/feature.id.feature`:

| English | Indonesian |
|---|---|
| Feature | Fitur |
| Background | Latar Belakang, Dasar |
| Scenario | Skenario |
| Scenario Outline | Garis-Besar Skenario, Skenario konsep |
| Examples | Contoh, Misal |
| Given | Dengan, Diketahui, Diasumsikan, Bila, Jika |
| When | Ketika |
| Then | Maka, Kemudian |
| And | Dan |
| But | Tetapi, Tapi |

- `Jika` and `Bila` mean Given, not When. Use `Ketika` for the action, and prefer `Dengan` or `Diketahui` for Given to avoid confusion.
- Use one language per feature file and, ideally, per project, so step definitions are shared and not duplicated.
- Step definitions match the step text, so they are written in that language too. The keyword functions of the test library stay the same.
- Local number formats need care: in `Rp150.000` the dot separates thousands, and a built-in number parameter may misread it. Define a custom parameter type for money.
- State names must match the glossary exactly. If the code uses another language than the expert, the glossary records one fixed pair per term (`Menunggu Pembayaran` = `AwaitingPayment`), so the translation is explicit and never improvised.

For other languages, take the keywords from the official Gherkin language list, not from memory.

## Workflow

Write the use case (discovery), convert it (specification), review it with the expert (validation), automate it (verification, stage 8). After Event Storming, return here: each new event or resolved hotspot usually adds or sharpens a scenario. On the board, Given is a past event, When a command, and Then a new event.
