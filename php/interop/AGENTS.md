# AGENTS.md - Laravel PHP: Application-to-Application Communication

> **Scope:** this Laravel application integrates with another application, partner, or platform. It calls outbound APIs, receives webhooks, publishes or consumes events, shares identity, or exposes MCP tools. It is not necessarily a microservice.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/interop.md`
3. `../../stacks/php-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing credentials, queues, or deploy

## Project map

```text
app/Services or app/Integrations  -> outbound client
routes/api.php or routes/webhooks.php -> inbound webhook
app/Events / app/Listeners        -> event flow
app/Jobs                          -> async processing
app/Http/Middleware               -> signature verification, correlation IDs
```

Keep each integration in its own class or package. Do not scatter HTTP calls through controllers.

## Must

- Define the integration contract before coding: direction, auth, schema, errors, idempotency, timeout, retry, version.
- Read base URLs and credentials from configuration or a secret manager. Never hard-code them.
- Set connect and total timeouts on every outbound call.
- Retry only idempotent requests or requests with an idempotency key. Use backoff and jitter. Do not retry `4xx` except `429`.
- Send a correlation/request ID and preserve it across jobs and events.
- Parse provider errors into a typed result. Do not leak raw provider errors to users.
- Verify inbound webhook signatures with a constant-time comparison, reject stale timestamps, and reject replays.
- Put webhooks in `routes/api.php` or a dedicated CSRF-exempt route group. Never disable CSRF globally.
- Persist the webhook event, return `2xx` quickly, and process asynchronously.
- Make webhook and event handlers idempotent.
- Use the transactional outbox when a database write and a publish must be atomic.
- Version event and webhook schemas. Add fields; do not silently remove or repurpose them.
- For SSO, validate issuer, audience, signature, expiry, and nonce. Do not implement the protocol yourself.
- For MCP/AI tools, authenticate, authorize every call, validate arguments, and require confirmation for destructive actions.
- Fake the remote client in tests and assert method, URL, headers, auth, and body.

## Must not

- Hard-code partner URLs, secrets, or credentials in code or tests.
- Call a partner synchronously in a web request when a queue would do.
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
php artisan test
php artisan route:list --path=api -v
./vendor/bin/pint --dirty
```

## Handoff

Report the contract, auth method, retry/idempotency behavior, changed files, commands run, anything not verified, and how to replay or disable the integration.

## References

- Interop pattern: `../../rules/patterns/interop.md`
- Stack: `../../stacks/php-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `laravel/http-client.md`, `csrf.md`, `routing.md`, `queues.md`, `events.md`, `billing.md` (Stripe webhooks), `mcp.md`, `converse.md`
