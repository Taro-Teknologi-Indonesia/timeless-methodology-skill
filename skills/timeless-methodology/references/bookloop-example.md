# Worked example: Bookloop, "Pay for an Order"

Bookloop is an online bookstore. This follows one kite through the pipeline to show the expected detail at each stage and how each artifact feeds the next.

## 1. Use case

The cloud is **Purchase Products**: browse, check out, confirm address, pay, reserve books, ship, notify. The step "customer pays" becomes a kite because it has its own exceptions and value.

```
Use Case: Pay for an Order

Main Scenario:
1. The system asks the customer to choose a payment method.
2. The customer selects "Credit Card" and enters card details.
3. The system sends an authorization request to the Payment Gateway.
4. The Payment Gateway returns an authorization code.
5. The system marks the order as "Paid" and records the authorization code.
6. The system confirms to the customer that payment succeeded.

Alternate Scenarios:
Pay with a stored card:
  At step 2: the customer picks a previously stored card.
  1. The system uses the stored card token.
  2. The use case continues at step 3.

Pay with wallet credit:
  At step 2: the customer selects "Wallet" and has enough balance.
  1. The system debits the wallet instead of calling the Payment Gateway.
  2. The use case continues at step 5, with no authorization code.

Exception Scenarios:
Payment declined:
  At step 4: the Payment Gateway rejects the payment.
  1. The system records the failed attempt.
  2. The system asks the customer to retry with a different card.
  3. The use case ends with the order still "Awaiting Payment".

Payment Gateway unreachable:
  At step 3: the gateway does not respond within 10 seconds.
  1. The system tells the customer the payment could not be processed.
  2. The system schedules a retry in 30 seconds.
  3. The use case ends with the order still "Awaiting Payment".

Postconditions:
- Either the order is "Paid" and the authorization or wallet debit is recorded,
  or the order is still "Awaiting Payment" and the failure is recorded.
```

Concepts surfaced: Order, Payment Method, Wallet, Authorization Code. Integration point: Payment Gateway.

## 2. Gherkin (two of five scenarios)

```gherkin
Feature: Pay for an Order
  As a Customer
  I want to pay for my order
  So that the books can be shipped to me

  Background:
    Given an order "ORD-7723" exists in the "Awaiting Payment" state
    And the order total is $42.50

  # --- Alternate Scenarios ---

  Scenario: Customer pays with wallet credit
    Given the customer has a wallet balance of $120.00
    When the customer selects "Wallet" as the payment method
    And the customer clicks "Pay $42.50"
    Then the wallet is debited by $42.50
    And the wallet balance becomes $77.50
    And the order is marked as "Paid"
    And no authorization request is sent to the Payment Gateway

  # --- Exception Scenarios ---

  Scenario: Payment is declined
    When the customer pays with card number "4000000000000002"
    Then the Payment Gateway rejects the payment with reason "do_not_honor"
    And the failed payment attempt is recorded
    And the customer is offered to retry with a different card
    And the order remains in the "Awaiting Payment" state
```

## 3. Strategic classification

| Sub-domain | Category | Reasoning |
|---|---|---|
| Bundle pricing and curation | Core | Expert bundles with dynamic pricing are why customers choose Bookloop |
| Ordering, Inventory | Supporting | Own rules, but a familiar structure |
| Payment processing, Authentication, Notifications, Shipping | Generic | Buy, and wrap in adapters |

So "Pay for an Order", though busy, is not in the Core. It gets a sound model, not the richest one.

## 4. Event Storming

| Issued by | Command | Handled by | Event |
|---|---|---|---|
| Customer | Place Order | Order | Order Placed |
| Customer | Pay for Order | Payment Gateway, then Order | Payment Authorized, Order Paid / Payment Declined |
| Policy: when Order Paid | Reserve Inventory | Inventory | Inventory Reserved |
| Policy: when Inventory Reserved | Ship Order | Shipping Provider | Order Shipped |
| Policy: when Order Shipped | Notify Customer | Email service | Customer Notified |

**Hotspot:** what if inventory is insufficient after payment?

The board shows three clusters (Ordering, Inventory, Shipping) joined by policies. The hotspot sends us back to stage 1: "Out of stock after payment" is added as an exception, with a refund.

## 5. Tactical model

`Order` is the aggregate root, with `OrderItem` inside and `Money` and `Address` as value objects. Invariant: only an order awaiting payment can be paid. Events: `OrderPlacedEvent`, `OrderPaidEvent` (amount, authorization code), `PaymentDeclinedEvent` (reason). `Wallet` and `BookStock` are separate aggregates, referenced by ID. Model and code guidance: `references/05-tactical-ddd.md`.

## 6. Integration

A process manager is used because the hotspot introduced a compensation:

| Step | Command | Success | Failure | Compensation |
|---|---|---|---|---|
| 1 | (starts on Order Paid) | - | - | - |
| 2 | Reserve Inventory | Inventory Reserved | Inventory Reservation Failed | Refund Payment |
| 3 | Ship Order | Order Shipped | Shipment Failed | Release Inventory, Refund Payment |

## 7. Architecture

Context diagram: Customer, Admin, Bookloop, Payment Gateway, Shipping Provider, Email service. Containers: web app, one module per context, event bus, projector, process manager, read store. An ADR records how a single order's commands are serialized and what that costs in lock-in.

## 8. Tests

"Payment is declined" runs in Cucumber through the API with a stubbed gateway, and as a fluent test on `Order`, asserting that `PaymentDeclinedEvent` was raised and the status is still Awaiting Payment.

## Trace

| Use case | Scenario | Command | Aggregate | Event | Context | Test |
|---|---|---|---|---|---|---|
| Pay for an Order | Payment is declined | Pay for Order | Order | Payment Declined | Ordering | Cucumber, fluent |
| Pay for an Order | Out of stock after payment | Reserve Inventory | BookStock | Inventory Reservation Failed | Inventory | Cucumber |
