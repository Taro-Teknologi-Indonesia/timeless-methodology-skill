# Language example: TypeScript

One possible implementation of stage 5, in the language the book uses. Read this only when the project uses TypeScript. The rules are in `references/05-tactical-ddd.md`.

Events are dispatched on an explicit `type` string, not `constructor.name`, because bundlers may rename classes.

## Aggregate

```ts
interface DomainEvent {
  readonly type: string;
  readonly eventId: string;
  readonly aggregateId: string;
  readonly occurredOn: Date;
}

abstract class AggregateRoot {
  private _domainEvents: DomainEvent[] = [];

  protected raiseEvent(event: DomainEvent): void {
    this.apply(event);
    this._domainEvents.push(event);
  }

  protected apply(event: DomainEvent): void {
    const handler = (this as any)[`on${event.type}`];
    if (typeof handler !== 'function') throw new Error(`No handler for ${event.type}`);
    handler.call(this, event);
  }

  getDomainEvents(): DomainEvent[] { return [...this._domainEvents]; }
  clearDomainEvents(): void { this._domainEvents = []; }
}

class Money {
  constructor(readonly cents: number, readonly currency: string) {
    if (!Number.isInteger(cents)) throw new Error('Money is held in whole cents.');
  }
  add(other: Money): Money {
    if (this.currency !== other.currency) throw new Error('Cannot add different currencies.');
    return new Money(this.cents + other.cents, this.currency);
  }
  equals(other: Money): boolean {
    return this.cents === other.cents && this.currency === other.currency;
  }
}

enum OrderStatus { AwaitingPayment = 'Awaiting Payment', Paid = 'Paid' }

abstract class OrderEvent implements DomainEvent {
  abstract readonly type: string;
  readonly eventId = crypto.randomUUID();
  readonly occurredOn = new Date();
  constructor(readonly aggregateId: string) {}
}

class OrderPlacedEvent extends OrderEvent {
  readonly type = 'OrderPlacedEvent';
  constructor(id: string, readonly customerId: string, readonly total: Money) { super(id); }
}
class OrderPaidEvent extends OrderEvent {
  readonly type = 'OrderPaidEvent';
  constructor(id: string, readonly amount: Money, readonly authorizationCode: string) { super(id); }
}
class PaymentDeclinedEvent extends OrderEvent {
  readonly type = 'PaymentDeclinedEvent';
  constructor(id: string, readonly reason: string) { super(id); }
}

interface OrderState {
  id: string;
  customerId: string;
  total: Money;
  status: OrderStatus;
  authorizationCode?: string;
  failedAttempts: string[];
}

class Order extends AggregateRoot {
  private _status = OrderStatus.AwaitingPayment;
  private _customerId!: string;
  private _total!: Money;
  private _authorizationCode?: string;
  private _failedAttempts: string[] = [];

  private constructor(readonly id: string) { super(); }

  static place(id: string, customerId: string, total: Money): Order {
    if (total.cents <= 0) throw new Error('An order needs a positive total.');
    const order = new Order(id);
    order.raiseEvent(new OrderPlacedEvent(id, customerId, total));
    return order;
  }

  // Event-sourced load: replay the stream; nothing is raised again.
  static fromHistory(id: string, history: DomainEvent[]): Order {
    if (history.length === 0) throw new Error('No events for this order.');
    const order = new Order(id);
    history.forEach((event) => order.apply(event));
    return order;
  }

  // State-based load: restore the stored state; nothing is raised.
  static rehydrate(s: OrderState): Order {
    const order = new Order(s.id);
    order._customerId = s.customerId;
    order._total = s.total;
    order._status = s.status;
    order._authorizationCode = s.authorizationCode;
    order._failedAttempts = [...s.failedAttempts];
    return order;
  }

  toState(): OrderState {
    return {
      id: this.id, customerId: this._customerId, total: this._total, status: this._status,
      authorizationCode: this._authorizationCode, failedAttempts: this.failedAttempts,
    };
  }

  pay(authorizationCode: string): void {
    this.requireAwaitingPayment();
    if (!authorizationCode) throw new Error('An authorization code is required.');
    this.raiseEvent(new OrderPaidEvent(this.id, this._total, authorizationCode));
  }

  declinePayment(reason: string): void {
    this.requireAwaitingPayment();
    this.raiseEvent(new PaymentDeclinedEvent(this.id, reason));
  }

  get status(): OrderStatus { return this._status; }
  get total(): Money { return this._total; }
  get authorizationCode(): string | undefined { return this._authorizationCode; }
  get failedAttempts(): string[] { return [...this._failedAttempts]; }

  private requireAwaitingPayment(): void {
    if (this._status !== OrderStatus.AwaitingPayment) throw new Error('Order is not awaiting payment.');
  }

  private onOrderPlacedEvent(e: OrderPlacedEvent): void {
    this._customerId = e.customerId;
    this._total = e.total;
    this._status = OrderStatus.AwaitingPayment;
  }
  private onOrderPaidEvent(e: OrderPaidEvent): void {
    this._status = OrderStatus.Paid;
    this._authorizationCode = e.authorizationCode;
  }
  private onPaymentDeclinedEvent(e: PaymentDeclinedEvent): void {
    this._failedAttempts.push(e.reason);
  }
}
```

A project needs only the loader for the storage style it uses: `fromHistory` for event-sourced, `rehydrate` and `toState` for state-based. The command methods are the same for both.

## Command handler

```ts
interface OrderRepository {
  findById(id: string): Promise<Order | null>;
  save(order: Order): Promise<void>;
}

type Authorization =
  | { outcome: 'approved'; code: string }
  | { outcome: 'declined'; reason: string }
  | { outcome: 'unreachable' };

interface PaymentGateway {
  authorize(amount: Money, cardToken: string, idempotencyKey: string): Promise<Authorization>;
}

interface PayForOrderCommand { commandId: string; orderId: string; cardToken: string }

class PayForOrderHandler {
  constructor(private orders: OrderRepository, private gateway: PaymentGateway) {}

  async execute(cmd: PayForOrderCommand): Promise<Authorization['outcome']> {
    const order = await this.orders.findById(cmd.orderId);
    if (!order) throw new Error('Order not found.');
    if (order.status !== OrderStatus.AwaitingPayment) throw new Error('Order is not awaiting payment.');

    const result = await this.gateway.authorize(order.total, cmd.cardToken, cmd.commandId);
    if (result.outcome === 'unreachable') return result.outcome; // caller schedules the retry
    if (result.outcome === 'approved') order.pay(result.code);
    else order.declinePayment(result.reason);

    await this.orders.save(order);
    return result.outcome;
  }
}
```
