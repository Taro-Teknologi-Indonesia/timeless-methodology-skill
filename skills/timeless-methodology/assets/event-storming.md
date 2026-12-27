# Event Storming: <flow name>

```mermaid
flowchart LR
  subgraph L1["1 - Payment"]
    direction LR
    A1((Customer)):::actor --> C1[Pay for Order]:::command --> X1[Payment Gateway]:::external
    X1 --> E1(Payment Authorized):::event --> E2(Order Paid):::event
    X1 --> E3(Payment Declined):::event
  end
  subgraph L2["2 - Reservation"]
    direction LR
    P1[When Order Paid,<br/>then Reserve Inventory]:::policy --> C2[Reserve Inventory]:::command --> G1[Inventory]:::aggregate --> E4(Inventory Reserved):::event
    E4 --> R1[Stock Levels]:::readmodel
    H1[What if inventory<br/>is insufficient?]:::hotspot -.- G1
  end
  E2 --> P1

  classDef event fill:#F5A623,stroke:#B3700B,color:#000
  classDef command fill:#6FB1FC,stroke:#2E6FB7,color:#000
  classDef actor fill:#FFF176,stroke:#B8A800,color:#000
  classDef external fill:#E6A0D8,stroke:#9C4F8C,color:#000
  classDef readmodel fill:#81C784,stroke:#3B7D3E,color:#000
  classDef aggregate fill:#D2B48C,stroke:#8B6B3D,color:#000
  classDef hotspot fill:#E53935,stroke:#8E1B18,color:#fff
  classDef policy fill:#C9B6F2,stroke:#7657B8,color:#000
```

Replace the sample flow and keep the class definitions.

## Lanes

| Issued by | Command | Handled by | Event(s) |
|---|---|---|---|

## Scenario paths

| Gherkin scenario | Path on the board |
|---|---|

## Findings

- **Candidate contexts:**
- **Seams (policies crossing contexts):**
- **Hotspots:** question, owner, what it blocks
- **Changes needed in use cases or Gherkin:**
