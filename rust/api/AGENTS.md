# AGENTS.md - Laravel for Rust: JSON API

> **Scope:** a stateless Laravel for Rust API consumed by a SPA, mobile app, CLI, or another service. No server-rendered pages and no Inertia.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/api.md`
3. `../../stacks/rust-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/patterns/interop.md` when another application consumes this API
7. `../../rules/delivery.md` when changing deploy, schema, or queues

## Project map

```text
src/routes/api.rs -> src/http/handlers/<resource> -> Json(value)
                  -> src/models/queries
                  -> Valid<T> -> JSON response
```

Register the API route function with `.api(routes::api::routes)` in `src/app.rs`. Set `api_prefix("/api/v1")` when the API is public.

## Must

- Keep machine routes in `src/routes/api.rs`; they are stateless and prefixed with `/api` by default.
- Return `Json(value)` for responses and `(StatusCode::CREATED, Json(value))` for creates.
- Validate with `Valid<T>` or `request.parse::<T>()` and `#[laravel::input]`. Validation failures return `422` JSON.
- Use `#[laravel::query]` and `Query<T>` for query parameters and validate filters, sort keys, and pagination bounds.
- Use `request.wants_json()` when a handler is shared with HTML, but keep API handlers JSON-only.
- Return a consistent JSON envelope for resources and errors. Do not expose raw models with accidental fields.
- Use correct status codes: `200`, `201`, `202`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`, `503`.
- Paginate every collection with a bounded page size. Use `JsonStream` for large exports.
- Authorize every object access with `#[policy]` and `user.authorize(...)`. Return `404` for cross-tenant records when existence is sensitive.
- Authenticate with a `RequestGuard`. Store a SHA-256 hash of API tokens, not the token.
- Rate-limit auth, search, export, and expensive writes.
- Use idempotency keys for retried creates and charges.
- Keep the OpenAPI/contract document in sync with the code.
- Run `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, and `npm run check` before handoff.

## Must not

- Add sessions, CSRF, Inertia, or HTML views to API routes.
- Use `view(...)` or `inertia::render(...)` from an API route.
- Return `200` for every outcome or mix error shapes.
- Expose passwords, tokens, internal notes, or other tenants' data.
- Accept a client-supplied owner, tenant, role, price, total, or status.
- Use unbounded pagination or unfiltered queries.
- Break a field name or status code without a version and deprecation.
- Log secrets, tokens, or full request bodies.

## Workflow

1. Define or update the endpoint contract.
2. Add the route, input struct, and handler module.
3. Implement the query with eager loading and pagination.
4. Add feature tests for success, validation, auth, not found, conflict, and rate limit.
5. Update the OpenAPI document and any client.
6. Run the verification commands.

## Verification

```shell
cargo test
cargo fmt
cargo clippy --all-targets
npm run types:check
npm run check
laravel route:list --path=api -v
```

## Handoff

Report the contract change, changed files, commands run, anything not verified, and any consumer that must be updated.

## References

- Pattern: `../../rules/patterns/api.md`
- Interop: `../../rules/patterns/interop.md`
- Stack: `../../stacks/rust-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `rust/routing.md`, `handlers.md`, `responses.md`, `validation.md`, `authentication.md`, `authorization.md`, `testing.md`
