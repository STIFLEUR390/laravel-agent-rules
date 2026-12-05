# AGENTS.md - Laravel PHP: JSON API

> **Scope:** a stateless Laravel API consumed by a SPA, mobile app, CLI, or another service. No server-rendered pages. If this application also renders HTML, use the monolith or Inertia profile for the HTML side and keep the API surface separate.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/api.md`
3. `../../stacks/php-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/patterns/interop.md` when another application consumes this API
7. `../../rules/delivery.md` when changing deploy, schema, or queues

## Project map

```text
routes/api.php -> app/Http/Controllers/Api
               -> app/Http/Requests
               -> app/Actions or domain code
               -> app/Models
               -> app/Http/Resources -> JSON
```

## Must

- Keep every machine route in `routes/api.php`, under a versioned prefix such as `/api/v1`.
- Install the API layer with `php artisan install:api`; use Sanctum tokens for third-party clients and cookie auth only for a first-party SPA.
- Use `FormRequest` for validation. Validation failures return `422` JSON, never a redirect.
- Use API Resources (`app/Http/Resources`) for output. Never return raw models.
- Use one stable error envelope with a machine-readable `code`, a safe `message`, field `details`, and a `request_id`.
- Return correct status codes: `200`, `201`, `202`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`, `503`.
- Paginate every collection with a bounded `per_page`; use cursor pagination for large datasets.
- Allowlist filters, sort fields, and included relationships. Never accept raw column names.
- Authorize every object access, not just the route. Return `404` for cross-tenant records when existence is sensitive.
- Apply rate limits to auth, search, export, and expensive writes.
- Use idempotency keys for retried creates and charges.
- Keep the OpenAPI/contract document in sync with the code.
- Run `php artisan test` and `./vendor/bin/pint --dirty` before handoff.

## Must not

- Add Blade views, sessions, or CSRF to API routes.
- Return `200` for every outcome or mix error shapes.
- Expose passwords, tokens, internal notes, or other tenants' data.
- Accept a client-supplied owner, tenant, role, price, total, or status.
- Use unbounded `per_page`, unbounded `with()`, or unfiltered `Model::all()`.
- Break a field name or status code without a version and deprecation.
- Log secrets, tokens, or full request bodies.
- Disable auth or rate limits to make a test pass.

## Workflow

1. Define or update the endpoint contract: method, path, auth, request, response, errors.
2. Add the route, form request, resource, and controller method.
3. Implement the domain action and query with eager loading and pagination.
4. Add feature tests for success, validation, auth, not found, conflict, and rate limit.
5. Update the OpenAPI document and any client.
6. Run the verification commands.

## Verification

```shell
php artisan test
php artisan route:list --path=api -v
./vendor/bin/pint --dirty
```

## Handoff

Report the contract change, changed files, commands run, anything not verified, and any consumer that must be updated.

## References

- Pattern: `../../rules/patterns/api.md`
- Interop: `../../rules/patterns/interop.md`
- Stack: `../../stacks/php-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `laravel/routing.md`, `controllers.md`, `requests.md`, `eloquent-resources.md`, `sanctum.md`, `validation.md`, `rate-limiting.md`, `testing.md`
