# AGENTS.md - Laravel PHP: Microservice

> **Scope:** this repository is one independently deployable service in a larger system. It owns its data and exposes a contract to other services. If it is the only deployable unit, use the monolith, API, or Inertia profile instead.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/microservices.md`
3. `../../rules/patterns/api.md`
4. `../../stacks/php-laravel.md`
5. `../../rules/patterns/interop.md`
6. `../../rules/security.md`
7. `../../rules/testing.md`
8. `../../rules/delivery.md`

## Project map

```text
routes/api.php -> app/Http/Controllers/Api -> app/Actions
               -> app/Models + this service's database
               -> app/Events -> app/Listeners
               -> app/Jobs -> queue
               -> Http client -> other services
```

The service boundary is the bounded context, not a folder. Keep the domain inside the service and the contract at the edge.

## Must

- Own one bounded context and its database. Never read or write another service's tables.
- Expose a versioned API contract and document it with OpenAPI or an equivalent schema.
- Authenticate service-to-service calls with scoped credentials, signed assertions, or mTLS. Do not trust the network.
- Propagate a correlation/trace ID on every inbound and outbound call, job, and event.
- Give every outbound HTTP call a timeout. Retry only idempotent operations, with exponential backoff and jitter. Do not retry `4xx` except `429`.
- Use idempotency keys for creates and charges. Treat a timeout as an unknown outcome.
- Use queues and events for side effects that do not need to block the caller.
- Make consumers idempotent and tolerant of duplicates and out-of-order delivery.
- Use the transactional outbox when a database write must reliably produce an event.
- Model multi-step cross-service work as a saga or persisted workflow with compensation. Do not use distributed transactions.
- Keep API and event schemas backward compatible for at least one deploy window.
- Health: `/up` for liveness; add readiness checks for database, cache, queue, and critical dependencies.
- Graceful shutdown: drain in-flight requests and stop consuming new work.
- Deploy the API, queue workers, and scheduler together.
- Add contract, integration, and failure-path tests.

## Must not

- Share a database, domain models, or migrations with another service.
- Join across service databases or query another service's replica directly.
- Build a synchronous call chain across many services for one request.
- Use fire-and-forget events with no persistence, retry, or dead-letter path.
- Retry non-idempotent writes blindly.
- Treat internal traffic as trusted or skip authorization on internal endpoints.
- Change an event or API field without versioning and a consumer migration.
- Deploy without a runbook for the service and its dependencies.

## Workflow

1. Confirm the service boundary and data ownership.
2. Define or update the API/event contract.
3. Implement the domain action and this service's persistence.
4. Add outbound calls with timeouts, retries, idempotency, and correlation IDs.
5. Add or update the outbox/consumer path if events are involved.
6. Add contract, feature, idempotency, and failure-path tests.
7. Run the verification commands and update the runbook.

## Verification

```shell
php artisan test
php artisan route:list --path=api -v
./vendor/bin/pint --dirty
php artisan migrate --pretend
```

## Handoff

Report the contract change, data ownership, new dependencies, failure behavior, commands run, anything not verified, and the consumer migration plan.

## References

- Microservices: `../../rules/patterns/microservices.md`
- API: `../../rules/patterns/api.md`
- Interop: `../../rules/patterns/interop.md`
- Stack: `../../stacks/php-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `laravel/routing.md`, `sanctum.md`, `queues.md`, `events.md`, `http-client.md`, `deployment.md`, `horizon.md`
