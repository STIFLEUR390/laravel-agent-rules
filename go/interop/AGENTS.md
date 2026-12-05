# AGENTS.md - Laravel for Go: Application-to-Application Communication

> **Scope:** this Laravel for Go application integrates with another application, partner, or platform. It calls outbound APIs, receives webhooks, publishes or consumes events, shares identity, or exposes MCP tools. It is not necessarily a microservice.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/interop.md`
3. `../../stacks/go-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing credentials, queues, or deploy

## Project map

```text
handlers/webhooks/ or a feature package -> inbound webhook
routes/webhooks.go (Bare)               -> no session, no CSRF, own middleware
services/ or a feature package          -> outbound client
events/listeners + jobs                 -> async flow
```

Use `Routes.Bare` for webhooks that must live outside `/api` and outside the `web` middleware group. Add signature verification middleware explicitly.

## Must

- Define the integration contract before coding: direction, auth, schema, errors, idempotency, timeout, retry, version.
- Read base URLs and credentials from configuration or a secret manager. Never hard-code them.
- Set connect and total timeouts on every `httpclient` call.
- Retry only idempotent requests or requests with an idempotency key. Use backoff and jitter. Do not retry `4xx` except `429`.
- Send a correlation/request ID and preserve it across jobs, events, and workflows.
- Parse provider errors into a typed result. Do not leak raw provider errors to users.
- Verify inbound webhook signatures with a constant-time comparison, reject stale timestamps, and reject replays.
- Put webhooks in `routes/api.go` or a `Bare` route function with explicit signature middleware. Never disable CSRF globally.
- Persist the webhook event, return `2xx` quickly, and process asynchronously with a job.
- Make webhook and event handlers idempotent.
- Use the transactional outbox when a database write and a publish must be atomic.
- Version event and webhook schemas. Add fields; do not silently remove or repurpose them.
- For SSO, validate issuer, audience, signature, expiry, and nonce. Do not implement the protocol yourself.
- For MCP/AI tools, authenticate, authorize every call, validate arguments, and require confirmation for destructive actions.
- Fake the remote client in tests and assert method, URL, headers, auth, and body.

## Must not

- Hard-code partner URLs, secrets, or credentials in code or tests.
- Call a partner synchronously in a web request when a queue or `r.Background` would do.
- Trust a webhook payload without signature verification.
- Process a webhook synchronously and risk a provider timeout.
- Consume an event without idempotency.
- Log tokens, secrets, or full personal payloads.
- Share a database with the other application.
- Change an event or webhook field without a version and a migration plan.
- Let an AI tool bypass policies, tenancy, rate limits, or audit.

## Workflow

1. Write down the contract and the failure behavior.
2. Implement the outbound client or inbound endpoint with auth and timeouts.
3. Add idempotency, replay protection, and dead-letter/retry handling.
4. Add correlation IDs and structured logs.
5. Add tests for success, timeout, retry, invalid signature, duplicate, and permanent failure.
6. Update the runbook.

## Verification

```shell
go test ./...
gofmt -w .
go vet ./...
npm run check
laravel route:list -v
```

## Handoff

Report the contract, auth method, retry/idempotency behavior, changed files, commands run, anything not verified, and how to replay or disable the integration.

## References

- Interop pattern: `../../rules/patterns/interop.md`
- Stack: `../../stacks/go-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `go/http-client.md`, `csrf.md` (webhook section), `routing.md` (bare routes), `queues.md`, `events.md`, `workflows.md`, `context.md`
