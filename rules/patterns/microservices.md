# Pattern: Microservices

**Use when:** the system is split into independently deployable services with their own data, and this repository is one service or the orchestration layer for several services.

**Do not use when:** the application is a single deployable unit. A modular monolith is cheaper and safer until there is a concrete scaling, ownership, or deployment reason to split it.

Combine with `api.md` for each service's HTTP surface, `interop.md` for outbound/inbound integrations, and `delivery.md` for deployment and observability.

---

## 1. When a split is justified

Split only when at least one of these is true:

- Different scaling profiles (for example, image processing versus CRUD).
- Different release cadence or ownership by separate teams.
- A hard isolation or compliance boundary.
- A failure domain that must not take down the rest of the product.
- A technology choice that cannot reasonably live in the main application.

Do not split because "microservices are modern", because a folder got large, or because a framework makes it easy to create another app.

---

## 2. Service boundaries

- One service owns one bounded context.
- The service owns its database and schema. No other service reads or writes it directly.
- Cross-service data is obtained through an API, an event, or a read model, never a shared table.
- Database joins across services are forbidden.
- Shared libraries are for contracts, errors, logging, and auth helpers, not for shared domain models or shared persistence.
- Each service has a clear public contract and a clear owner.
- Keep the number of services small. A distributed monolith is worse than a monolith.

---

## 3. Data ownership

- Each service is the source of truth for its data.
- Other services store only the identifiers and denormalized fields they need, with a freshness policy.
- Do not use distributed transactions. Use sagas, workflows, or compensating actions.
- Use the transactional outbox pattern when a database write must reliably produce an event:
  1. Write the state change and the outbox row in one transaction.
  2. A relay publishes the outbox row.
  3. Consumers process idempotently.
- Design for at-least-once delivery. Duplicates are normal.
- Use idempotency keys for commands and event handlers.
- Keep an audit trail for cross-service state changes.

---

## 4. Synchronous communication

Use request/response only when the caller cannot proceed without the answer.

- Every outbound call has a timeout.
- Retry only idempotent operations, with backoff and jitter.
- Do not retry `4xx` responses except `429` with `Retry-After`.
- Use a circuit breaker or bulkhead when a dependency is unhealthy.
- Propagate correlation and trace IDs.
- Authenticate service-to-service calls with short-lived credentials, mTLS, or signed assertions.
- Use an idempotency key for create/charge operations.
- Return a typed error that the caller can act on. Do not leak internal errors.
- Avoid chatty call chains. If a page needs five services, use a BFF or read model.

---

## 5. Asynchronous communication

Prefer events for side effects that do not need to block the caller.

- Name events as facts in the past tense (`OrderPlaced`, not `PlaceOrder`).
- Version the event schema.
- Include an event ID, occurred-at timestamp, producer, correlation ID, and schema version.
- Keep events small. Consumers fetch details when needed.
- Consumers must be idempotent and tolerate out-of-order delivery.
- Use a dead-letter queue for poison messages.
- Monitor lag, failures, and retry counts.
- Do not use events for request/response workflows that need an immediate answer.

---

## 6. Sagas and workflows

- Model long-running multi-service processes as an explicit workflow or saga.
- Every step is idempotent and retryable.
- Define compensating actions for steps that already committed.
- Persist workflow state so it survives restarts and deploys.
- Use the stack's workflow feature when available:
  - Go: durable workflows with steps, sleeps, waits, and resumes.
  - PHP/Rust: queued job chains, batches, and persisted status, or an external workflow engine.
- Do not hide a saga inside a chain of fire-and-forget events with no state.

---

## 7. Service authentication and authorization

- Services authenticate to each other. Do not rely on network location.
- Use least-privilege credentials per service and per environment.
- Propagate the end-user identity only when the downstream service needs it, and preserve the original actor for audit.
- Do not let a service widen a user's permissions because it is internal.
- Internal endpoints are still authorized.
- Rotate service credentials.
- Log the actor, service, and correlation ID for every cross-service action.

---

## 8. Resilience

- Fail fast when a dependency is down; do not hang requests.
- Degrade gracefully where the product allows it.
- Set connection pool and concurrency limits.
- Isolate bulkheads for critical dependencies.
- Make writes idempotent.
- Design for partial failure: a notification failure must not roll back an order.
- Test timeouts, retries, duplicate delivery, and dependency failure.

---

## 9. Observability

- Every request, job, and event carries a correlation/trace ID.
- Logs include service name, environment, actor, route/job/event, outcome, and latency.
- Emit metrics for request rate, errors, latency, queue depth, consumer lag, and dependency health.
- Use distributed tracing across HTTP and messaging boundaries.
- Alert on user-visible symptoms and on queue backlog.
- Provide a runbook per service and per critical integration.

---

## 10. Deployment

- Each service deploys independently.
- Contracts are backward compatible across at least one deploy window.
- Use expand/contract migrations.
- Health and readiness endpoints are mandatory.
- Graceful shutdown drains in-flight requests and stops consuming new work.
- Feature flags gate cross-service behavior changes.
- Run contract tests in CI before deploying a producer or consumer.

---

## 11. Testing

- Unit-test the domain inside the service.
- Feature-test the service's own HTTP API.
- Contract-test the published API and event schemas.
- Consumer-test the exact behavior the calling service relies on.
- Test idempotency by sending the same command/event twice.
- Test timeout, retry, and circuit-breaker behavior with a fake dependency.
- Test the outbox relay and consumer handoff.
- Run at least one integration test against real infrastructure.
- Test the saga's compensation path.

---

## 12. Anti-patterns

- Shared database across services.
- Shared domain models across services.
- Synchronous call chains across many services for one page.
- Distributed transactions.
- Fire-and-forget events with no persistence or retry.
- Retrying non-idempotent writes.
- Treating internal network traffic as trusted.
- One service per table.
- A "microservice" that cannot deploy independently.
- No correlation ID, so failures cannot be traced.
- No owner or runbook.

---

## 13. Definition of done

- [ ] The service owns its data and does not touch another service's database.
- [ ] Public API and event contracts are documented and versioned.
- [ ] Outbound calls have timeouts, retries only where safe, and correlation IDs.
- [ ] Consumers are idempotent and handle duplicates and ordering.
- [ ] Cross-service workflows have persisted state and compensation.
- [ ] Service-to-service auth is least-privilege and audited.
- [ ] Health, readiness, metrics, logs, and traces are in place.
- [ ] Contract, integration, and failure-path tests pass.
- [ ] Deploy and rollback are independent.
- [ ] A runbook exists for the service and its critical dependencies.
