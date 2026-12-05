# AGENTS.md - Laravel for Go: Microservice

> **Scope:** this repository is one independently deployable Go service in a larger system. It owns its data and exposes a contract to other services. If it is the only deployable unit, use the monolith, API, or Inertia profile instead.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/microservices.md`
3. `../../rules/patterns/api.md`
4. `../../stacks/go-laravel.md`
5. `../../rules/patterns/interop.md`
6. `../../rules/security.md`
7. `../../rules/testing.md`
8. `../../rules/delivery.md`

## Project map

```text
routes/api.go -> handlers/<resource> -> web.JSON
              -> models + this service's database
              -> services/services.go -> outbound clients
              -> events/listeners + jobs + workflows
```

Use `workflows` for durable multi-step processes. Use jobs for short background work. Use events for facts other parts of the system care about.

## Must

- Own one bounded context and its database. Never read or write another service's tables.
- Expose a versioned API contract under `routes/api.go`; document it with OpenAPI or an equivalent schema.
- Authenticate service-to-service calls with scoped credentials, signed assertions, or mTLS. Do not trust the network.
- Propagate a correlation/trace ID on every inbound and outbound call, job, workflow, and event.
- Give every outbound `httpclient` call a timeout. Retry only idempotent operations, with backoff and jitter. Do not retry `4xx` except `429`.
- Use idempotency keys for creates and charges. Treat a timeout as an unknown outcome.
- Use queues and events for side effects that do not need to block the caller.
- Make consumers idempotent and tolerant of duplicates and out-of-order delivery.
- Use the transactional outbox when a database write must reliably produce an event.
- Model cross-service sagas as workflows or persisted steps with compensation. Do not use distributed transactions.
- Keep services concurrency-safe. `services.New` runs once and every request shares the result. Pass per-request values as arguments.
- Avoid import cycles: `bootstrap` imports handlers and jobs, so handlers and jobs must not import `bootstrap`.
- Keep API and event schemas backward compatible for at least one deploy window.
- Health: `/up` for liveness; add readiness checks for database, cache, queue, and critical dependencies.
- Graceful shutdown: drain in-flight requests and stop consuming new work.
- Deploy the binary, queue workers, and scheduler together.
- Add contract, integration, and failure-path tests.

## Must not

- Share a database, domain models, or migrations with another service.
- Join across service databases or query another service's replica directly.
- Build a synchronous call chain across many services for one request.
- Use fire-and-forget events with no persistence, retry, or dead-letter path.
- Retry non-idempotent writes blindly.
- Store request-specific state in a shared service.
- Treat internal traffic as trusted or skip authorization on internal endpoints.
- Change an event or API field without versioning and a consumer migration.
- Deploy without a runbook for the service and its dependencies.

## Workflow

1. Confirm the service boundary and data ownership.
2. Define or update the API/event contract.
3. Implement the domain action and this service's persistence.
4. Add outbound calls with timeouts, retries, idempotency, and correlation IDs.
5. Add or update the outbox, consumer, or workflow path if events are involved.
6. Register new jobs, listeners, workflows, commands, and migrations in their `All` lists.
7. Add contract, feature, idempotency, and failure-path tests.
8. Run the verification commands and update the runbook.

## Verification

```shell
go test ./...
gofmt -w .
go vet ./...
npm run types:check
npm run check
laravel route:list --path=api -v
```

## Handoff

Report the contract change, data ownership, new dependencies, failure behavior, commands run, anything not verified, and the consumer migration plan.

## References

- Microservices: `../../rules/patterns/microservices.md`
- API: `../../rules/patterns/api.md`
- Interop: `../../rules/patterns/interop.md`
- Stack: `../../stacks/go-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `go/routing.md`, `http-client.md`, `queues.md`, `events.md`, `workflows.md`, `services.md`, `deployment.md`, `context.md`
