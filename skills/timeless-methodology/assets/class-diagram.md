# Domain model: <context>

```mermaid
classDiagram
  class AggregateRoot {
    <<abstract>>
    -DomainEvent[] domainEvents
    #raiseEvent(event) void
    +getDomainEvents() DomainEvent[]
    +clearDomainEvents() void
  }
  class Order {
    -string id
    -string customerId
    -OrderStatus status
    -OrderItem[] items
    +place(id, customerId, items)$ Order
    +pay(authorizationCode) void
    +declinePayment(reason) void
  }
  class OrderItem {
    <<internal entity>>
    -string bookId
    -int quantity
    -Money price
    +subtotal() Money
  }
  class Money {
    <<value object>>
    +int cents
    +string currency
    +add(other) Money
  }
  class OrderStatus {
    <<enumeration>>
    AwaitingPayment
    Paid
    Cancelled
  }
  class DomainEvent {
    <<interface>>
    +string eventId
    +string aggregateId
    +Date occurredOn
  }
  class OrderPaidEvent {
    +Money amount
    +string authorizationCode
  }
  AggregateRoot <|-- Order
  Order "1" *-- "many" OrderItem : contains
  OrderItem --> Money
  Order --> OrderStatus : has state
  DomainEvent <|.. OrderPaidEvent
  Order ..> OrderPaidEvent : raises
```

Replace the sample classes. Include no tables, ORM annotations or framework types.

## Invariants

| Rule | Enforced by | Gherkin scenario |
|---|---|---|

## Commands and events

| Command | Aggregate method | Event(s) raised |
|---|---|---|
