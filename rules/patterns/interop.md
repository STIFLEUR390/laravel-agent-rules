# Pattern: Application-to-Application Communication

**Use when:** this application talks to another application, service, partner, or platform. Examples: calling a partner API, receiving webhooks, publishing events for another app, sharing identity through SSO, or exposing tools to an MCP client.

**Do not use as a substitute for** `microservices.md` when the whole system is a service fleet. This file focuses on the integration boundary.

---

## 1. Integration styles

| Style | Use when | Watch out for |
| --- | --- | --- |
| Synchronous HTTP | Caller needs the answer now | Timeouts, retries, partial failure |
| Webhook | Provider pushes an event to you | Signatures, replay, fast `2xx` |
| Message/event | Side effects can be async | Duplicates, ordering, schema drift |
| Shared file / batch | Periodic bulk exchange | Validation, idempotency, partial loads |
| SSO / identity | Users move between apps | Token validation, session mapping |
| MCP / AI tool | An agent needs a capability | Auth, least privilege, confirmation |

Choose the simplest style that meets the consistency requirement.

---

## 2. Contract first

Before writing code, define:

- Who calls whom, in which direction.
- Authentication method.
- Endpoint or event name.
- Request/response or event schema.
- Status/error codes.
- Idempotency behavior.
- Retry and timeout policy.
- Versioning and deprecation policy.
- Owner and support contact.

Write the contract down. If the other application already publishes one, treat it as authoritative and pin the version you implement.

---

## 3. Outbound HTTP rules

- Read the base URL and credentials from configuration, never hard-code them.
- Set a connect timeout and a total timeout.
- Send an `Accept` header and a stable `User-Agent`.
- Send a correlation/request ID.
- Retry only idempotent requests or requests protected by an idempotency key.
- Retry on connection errors, timeouts, `429`, and `5xx`, with exponential backoff and jitter.
- Do not retry `4xx` other than `429`.
- Respect `Retry-After`.
- Cap retries and total elapsed time.
- Treat a timeout as an unknown outcome, not a failure. Reconcile before retrying a create/charge.
- Do not log secrets or full payloads.
- Parse errors into a typed result; do not leak the provider's raw error to users.
- Use a circuit breaker when the dependency is failing consistently.
- Fake the client in tests and assert the request shape.

---

## 4. Inbound webhook rules

- Put webhook routes in the API route group or a dedicated CSRF-exempt group. Never disable CSRF globally.
- Verify the signature with the provider's documented algorithm.
- Use constant-time comparison.
- Reject timestamps outside a small tolerance window.
- Reject replays using the event ID or an idempotency store.
- Persist the event before doing slow work.
- Respond with `2xx` quickly, then process asynchronously.
- Return `4xx` for invalid signatures and malformed payloads.
- Return `5xx` only when you want the provider to retry.
- Make the handler idempotent; providers retry.
- Store the raw body only if needed for audit and protect it.
- Do not trust the event's amount, status, customer, or ownership without verifying the signature and, when needed, fetching current state from the provider.
- Alert on signature failures and processing failures.

---

## 5. Event and message rules

- Publish facts, not commands, unless the contract explicitly defines commands.
- Include event ID, name, version, occurred-at, producer, correlation ID, and payload.
- Version schemas. Add fields; do not repurpose or remove them without a migration plan.
- Keep payloads small and free of secrets.
- Assume at-least-once delivery. Consumers must be idempotent.
- Assume possible out-of-order delivery. Use version numbers or timestamps when order matters.
- Send poison messages to a dead-letter queue.
- Monitor publish failures and consumer lag.
- Document replay and backfill procedures.

---

## 6. Authentication patterns

Choose one and document it:

- OAuth 2.0 client credentials for server-to-server.
- Signed JWT assertions with short expiry.
- mTLS with per-client certificates.
- HMAC-signed requests with a shared secret and timestamp.
- API keys scoped per integration, only over TLS.

Rules:

- Separate credentials per environment and per integration.
- Store secrets in a secret manager, not in code or config files.
- Rotate credentials without downtime.
- Use the least privilege available.
- Do not put credentials in URLs.
- Do not reuse user passwords for service auth.
- For SSO, validate issuer, audience, signature, expiry, and nonce. Do not implement the protocol yourself.
- Map external identities to local users explicitly; do not auto-provision admin accounts.

---

## 7. Idempotency and replay

- Use an idempotency key for create, charge, and other non-idempotent operations.
- Store the key with the request hash and the response for a defined retention period.
- Return the original response for a repeated key with the same payload.
- Reject the same key with a different payload as a conflict.
- For inbound events, store the event ID and skip duplicates.
- For outbound retries, reuse the same idempotency key.
- Test duplicate delivery and retry behavior.

---

## 8. Failure handling

- Distinguish retryable from permanent failures.
- Do not lose an event because the consumer was down.
- Do not mark a job complete before the side effect is committed.
- Use an outbox when a database write and a publish must be atomic.
- Use compensating actions when a later step fails.
- Surface permanent failures to an operator queue with enough context to act.
- Provide a manual replay tool or command.
- Alert on dead-letter growth and repeated signature failures.

---

## 9. Data consistency

- Do not share a database between applications.
- If you cache data from another application, set a TTL and an invalidation path.
- Record the source version or timestamp of denormalized data.
- Treat the other application as the source of truth for its data.
- Do not write to another application's database, even read-only replicas unless the contract allows it.
- For financial or inventory data, reconcile periodically.

---

## 10. Versioning and deprecation

- Version the API or event schema.
- Additive changes are safe; removals and semantic changes are breaking.
- Announce deprecations with a timeline and a migration path.
- Keep old versions working until consumers migrate.
- Monitor which versions are still in use.
- Never change the meaning of an existing field.

---

## 11. MCP and AI tool integrations

- Authenticate the MCP client.
- Authorize every tool call against the current user and tenant.
- Expose the smallest useful tool surface.
- Validate arguments with the same rules as HTTP.
- Require confirmation for destructive, financial, or external side effects.
- Return structured, bounded results.
- Do not let a tool bypass rate limits, policies, or audit.
- Log actor, tool, argument summary, and outcome without secrets.
- Treat model output as untrusted.

---

## 12. Testing integrations

- Fake the remote HTTP client and assert method, URL, headers, auth, and body.
- Test timeout, connection error, `429`, `4xx`, `5xx`, and malformed responses.
- Test retry count and backoff with a fake clock.
- Test idempotency by sending the same request twice.
- Test webhook signature success, bad signature, stale timestamp, and replay.
- Test event duplicate and out-of-order delivery.
- Run a contract test against the published schema.
- Run one integration test against a sandbox when available.
- Never call a production third party from the test suite.

---

## 13. Observability

- Propagate a correlation ID across every hop.
- Log the integration name, direction, endpoint/event, status, latency, and retry count.
- Do not log secrets or personal data.
- Emit metrics for success rate, error rate, latency, retries, and dead-letter depth.
- Alert on sustained failures and on signature failures.
- Keep a runbook for each integration: how to test, replay, pause, rotate credentials, and contact the owner.

---

## 14. Anti-patterns

- Hard-coded partner URLs or credentials.
- No timeout on an outbound call.
- Retrying a non-idempotent create without a key.
- Disabling CSRF globally for one webhook.
- Trusting a webhook payload without signature verification.
- Processing a webhook synchronously and risking a timeout.
- Sharing a database between applications.
- Consuming an event without idempotency.
- Changing an event or field silently.
- Logging full payloads with tokens or personal data.
- Giving an AI tool broad write access without confirmation.

---

## 15. Definition of done

- [ ] The integration contract is documented and versioned.
- [ ] Credentials are scoped, stored securely, and rotatable.
- [ ] Outbound calls have timeouts, bounded retries, and correlation IDs.
- [ ] Inbound webhooks verify signatures, timestamps, and replay.
- [ ] Non-idempotent operations use an idempotency key.
- [ ] Events are versioned and consumers are idempotent.
- [ ] Failures go to a dead-letter or operator queue with context.
- [ ] Replay and rollback procedures exist.
- [ ] Tests cover success, timeout, retry, invalid signature, duplicate, and permanent failure.
- [ ] Metrics, logs, alerts, and a runbook exist.
