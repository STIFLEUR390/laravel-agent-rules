# AGENTS.md - Laravel for Go: JSON API

> **Scope:** a stateless Laravel for Go API consumed by a SPA, mobile app, CLI, or another service. No server-rendered pages and no Inertia.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/api.md`
3. `../../stacks/go-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/patterns/interop.md` when another application consumes this API
7. `../../rules/delivery.md` when changing deploy, schema, or queues

## Project map

```text
routes/api.go -> handlers/<resource> -> web.JSON
              -> models/queries
              -> validation structs -> JSON response
```

Register the API route function as `Routes.API` in `bootstrap/app.go`. Set `APIPrefix` to a versioned path such as `/api/v1` when the API is public.

## Must

- Keep machine routes in `routes/api.go`; they are stateless and prefixed with `/api` by default.
- Use `web.JSON(value)` for responses and `web.JSON(value).WithStatus(...)` for non-200 statuses.
- Validate with `r.Validate[T]()` and a struct that implements `Rules()`. Validation failures return `422` JSON.
- Use `r.Query` / `r.QueryInto` for query parameters and validate filters, sort keys, and pagination bounds.
- Use `r.ExpectsJSON()` when a handler is shared with HTML, but keep API handlers JSON-only.
- Return a consistent JSON envelope for resources and errors. Do not expose raw models with accidental fields.
- Use correct status codes: `200`, `201`, `202`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`, `503`.
- Paginate every collection with a bounded page size. Use `web.StreamJSON` for large exports.
- Authorize every object access with `auth.Authorize` and policies. Return `404` for cross-tenant records when existence is sensitive.
- Authenticate with a request guard. Store a SHA-256 hash of API tokens, not the token.
- Rate-limit auth, search, export, and expensive writes.
- Use idempotency keys for retried creates and charges.
- Keep the OpenAPI/contract document in sync with the code.
- Run `go test ./...`, `gofmt -w .`, `go vet ./...`, and `npm run check` before handoff.

## Must not

- Add sessions, CSRF, Inertia, or HTML views to API routes.
- Use `web.View` or `inertia.Render` from an API route.
- Return `200` for every outcome or mix error shapes.
- Expose passwords, tokens, internal notes, or other tenants' data.
- Accept a client-supplied owner, tenant, role, price, total, or status.
- Use unbounded pagination or unfiltered `Model::all()` equivalents.
- Break a field name or status code without a version and deprecation.
- Log secrets, tokens, or full request bodies.

## Workflow

1. Define or update the endpoint contract.
2. Add the route, validation struct, and handler package.
3. Implement the query with eager loading and pagination.
4. Add feature tests for success, validation, auth, not found, conflict, and rate limit.
5. Update the OpenAPI document and any client.
6. Run the verification commands.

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

Report the contract change, changed files, commands run, anything not verified, and any consumer that must be updated.

## References

- Pattern: `../../rules/patterns/api.md`
- Interop: `../../rules/patterns/interop.md`
- Stack: `../../stacks/go-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `go/routing.md`, `handlers.md`, `responses.md`, `validation.md`, `authentication.md`, `authorization.md`, `testing.md`
