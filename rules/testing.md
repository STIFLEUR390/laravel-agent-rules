# Testing Rules

**Load this file when** adding or changing tests, fixing a bug, changing validation or authorization, or wiring an external integration.

The goal is confidence in real behavior, not a coverage number. Test the paths that would hurt if they broke.

---

## 1. Test shape

Use the cheapest test that can catch the failure:

```text
unit test            pure functions, value objects, rules, policies, calculations
feature test         HTTP request through routing, middleware, validation, auth, database
contract test        JSON schema, API client, event schema, webhook payload
component test       Inertia/React/Vue/Svelte component in isolation
end-to-end test      real browser, real JS, critical user journeys
```

For Laravel applications, feature tests are the default. They exercise the framework wiring that unit tests bypass.

---

## 2. Feature test rules

- Send a real request through the application. Do not call the controller method directly.
- Assert status, redirect target, response body or view, session errors, and database state.
- Use the framework's client (`$this->get()`, `tests.New(t)`, `app.get()`), not a raw HTTP client.
- Use named routes where possible.
- Follow redirects only when the redirect itself is not the subject.
- Assert that unauthorized users are actually denied, not merely redirected to a generic page.
- Assert that validation errors are attached to the correct field.
- Assert that state-changing requests do not mutate data when validation or authorization fails.
- Use `assertDatabaseHas` / `assertDatabaseMissing` or the stack equivalent.
- Do not assert on incidental HTML structure; assert on stable text, status, redirects, and data.
- Do not depend on test execution order.

---

## 3. Database isolation

- Use the framework's refresh mechanism for each test (`RefreshDatabase` in PHP, `laraveltest.RefreshDatabase` in Go, `refresh_database` in Rust).
- Use a dedicated test database. Never point tests at development or production.
- Use transactions where the framework supports them and the test does not need committed state.
- Keep migrations runnable from scratch.
- Seed only what the test needs.
- Use factories/builders instead of hand-written rows.
- Make unique values actually unique per test to avoid order coupling.

---

## 4. Factories and fixtures

- A factory should produce a valid record by default.
- Use named states for meaningful variants (`->unverified()`, `->admin()`, `->suspended()`).
- Do not hide required relationships in a factory without making them explicit.
- Keep fixtures small and readable.
- Do not share mutable fixtures between tests.
- For time-sensitive behavior, freeze or travel time instead of sleeping.

---

## 5. Fakes and doubles

Fake at the boundary, not in the middle of your domain:

- HTTP client for third-party APIs.
- Queue for dispatched jobs.
- Event dispatcher for domain events.
- Mail and notification channels.
- Filesystem or object storage.
- Clock for time-dependent logic.

Rules:

- Assert the interaction when the interaction is the requirement ("an email is queued").
- Otherwise assert the observable outcome ("the order is marked paid").
- Do not mock the class under test.
- Do not assert implementation details that a refactor would break.
- Never let a fake silently accept an unexpected request. Use strict/stray-request protection where available.
- Never call the real network in tests.

---

## 6. Authorization matrix

For every protected resource, test:

| Actor | Case | Expected |
| --- | --- | --- |
| Guest | Read/write | Redirect to login or `401` |
| Authenticated, wrong owner | Read/write | `403` or `404` |
| Authenticated, right owner | Read/write | Success |
| Admin/super-admin | Sensitive action | Success, audited |
| Cross-tenant user | Read/write | `403` or `404` |

Add a test for the negative case even when the positive case already passes.

---

## 7. Validation matrix

For every validated input, test:

- Missing required field.
- Wrong type.
- Empty string or zero where not allowed.
- Too short, too long.
- Out-of-range number or date.
- Invalid enum value.
- Invalid nested object or list item.
- Unknown field, if the contract rejects unknown fields.
- A valid boundary value.

Assert that invalid input does not write to the database.

---

## 8. API tests

- Assert status codes, headers, and JSON shape.
- Assert the error envelope for validation, auth, not found, conflict, and rate limit.
- Assert pagination metadata.
- Assert filtering, sorting, and field selection.
- Assert that sensitive fields are absent.
- Assert idempotency behavior for retried writes.
- Assert versioning behavior when multiple versions exist.
- Keep a contract test against the published schema when the API is consumed by another application.

---

## 9. Inertia tests

- Assert the component name.
- Assert the props the page depends on.
- Assert that sensitive props are absent.
- Assert validation errors are shared as `errors` and that the response is a redirect, not a `422`.
- Assert authorization redirects or error pages.
- Use the adapter's Inertia assertions when available.
- Test the client component separately for rendering and interaction.
- Use an end-to-end test for critical multi-step journeys.

---

## 10. Microservice and integration tests

- Unit-test domain logic inside the service.
- Feature-test the service's own HTTP API.
- Contract-test the API against its OpenAPI/JSON Schema.
- Consumer-test the exact fields and status codes the calling application relies on.
- Test timeout, retry, and failure handling with a fake server.
- Test idempotency by sending the same request or event twice.
- Test webhook signature verification, timestamp rejection, and replay rejection.
- Test that a failed downstream call does not leave partial state.
- Test the outbox/queue handoff when one exists.
- Run at least one integration test against real infrastructure in CI when feasible.

---

## 11. Determinism and speed

- No `sleep()` in tests. Use time control or synchronous fakes.
- No dependence on the current date, locale, timezone, or random seed without pinning it.
- No dependence on network access.
- No dependence on a shared database row created by another test.
- Keep the fast suite fast enough to run on every change.
- Put slow end-to-end tests in a separate suite with a clear command.
- Fix flaky tests instead of retrying them.

---

## 12. Bug fixes

1. Reproduce the bug with a failing test.
2. Confirm the test fails for the expected reason.
3. Fix the smallest cause.
4. Confirm the test passes.
5. Add adjacent coverage if the bug revealed a gap.

If a failing test cannot be written (for example, an infrastructure-only issue), state why in the handoff.

---

## 13. Minimum coverage expectations

Cover these paths for every feature:

- Happy path.
- Validation failure.
- Unauthenticated access.
- Unauthorized access.
- Not found.
- Duplicate/conflict where relevant.
- External dependency failure where relevant.
- Boundary values.
- Regression test for the bug being fixed.

Coverage percentage is not a goal. Untested critical paths are the problem.

---

## 14. Test review checklist

- [ ] The test would fail if the behavior regressed.
- [ ] The test exercises the real entry point.
- [ ] The test is deterministic.
- [ ] The test does not touch the network or production data.
- [ ] The test uses factories or explicit fixtures.
- [ ] The test asserts the outcome, not the implementation.
- [ ] The failure message is understandable.
- [ ] The test is in the right suite.
- [ ] The relevant suite passes locally and in CI.
