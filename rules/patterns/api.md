# Pattern: JSON API

**Use when:** the application is a stateless HTTP API consumed by a SPA, mobile app, CLI, or another service. No server-rendered pages are part of this profile.

**Do not use when:** the app renders HTML (use `monolith.md`) or uses Inertia (use `inertia.md`). A microservice's internal API should combine this file with `microservices.md`.

---

## 1. Shape

```text
request -> API route -> auth guard -> rate limit -> validate
        -> authorize -> domain action -> query
        -> resource/transformer -> JSON response
```

The API is a contract. Treat every route, field, status code, and error shape as public surface.

---

## 2. Resource design

- Model resources as nouns: `/invoices`, `/users/{user}`, `/teams/{team}/members`.
- Use HTTP verbs for actions:
  - `GET` read
  - `POST` create
  - `PUT` full replace
  - `PATCH` partial update
  - `DELETE` remove
- Use nested routes only when the child cannot exist without the parent.
- Keep nesting shallow (parent plus one child).
- Use a stable identifier. Prefer opaque IDs (UUID/ULID) in public APIs when enumeration is a risk.
- Do not expose database auto-increment IDs if another application might depend on them and the storage may change.
- Use query parameters for filtering, sorting, pagination, and field selection.
- Use verbs in the path only for real actions that are not CRUD (`/invoices/{invoice}/send`). Document them explicitly.

---

## 3. Versioning

- Version from day one: `/api/v1`.
- Prefer URL versioning for public APIs. Header versioning is acceptable when the client ecosystem supports it.
- Additive changes (new optional field, new endpoint) do not need a new version.
- Breaking changes need a new version and a deprecation window.
- Keep multiple versions only as long as consumers need them.
- Never reuse a version number after publishing it.

---

## 4. Requests

- Accept `application/json` for JSON bodies.
- Validate everything: type, presence, length, range, enum, format, nested shape, list size.
- Reject unknown fields when the contract is strict.
- Do not accept a client-supplied owner, tenant, role, price, total, or status unless the endpoint is explicitly administrative and authorized.
- Bound pagination (`per_page` max), list sizes, and query complexity.
- Use idempotency keys for retried `POST` operations that create or charge.
- Accept a correlation ID header and propagate it.

---

## 5. Responses

- Return JSON only.
- Use a consistent envelope. Either wrap consistently or return the resource directly, but do not mix.
- Include a stable resource `id` and a `type` when the client needs polymorphic handling.
- Omit sensitive fields by default: passwords, tokens, secrets, internal notes, other tenants' data.
- Return timestamps in ISO 8601 with timezone.
- Return money as integer minor units plus currency, never floating point.
- Return pagination metadata:
  - current page or cursor
  - per-page
  - total when cheap, or next/prev links
- Use `204 No Content` for successful deletes with no body.
- Use `201 Created` with a `Location` header for creates.
- Use `202 Accepted` for asynchronous work, with a status URL if the client can poll.

### Status codes

| Code | Use |
| --- | --- |
| `200` | Successful read/update |
| `201` | Created |
| `202` | Accepted for async processing |
| `204` | Success, no body |
| `400` | Malformed request |
| `401` | Not authenticated |
| `403` | Authenticated but not allowed |
| `404` | Not found, including cross-tenant records |
| `409` | Conflict, duplicate, state conflict |
| `422` | Validation failed |
| `429` | Rate limited |
| `500` | Unexpected server error |
| `503` | Dependency unavailable or maintenance |

### Error shape

Use one shape everywhere:

```json
{
  "error": {
    "code": "validation_failed",
    "message": "The given data was invalid.",
    "details": {
      "email": ["The email field is required."]
    },
    "request_id": "req_01..."
  }
}
```

Rules:

- Stable machine-readable `code`.
- Human-readable `message` that does not leak internals.
- Field-level `details` for validation.
- `request_id` for support.
- No stack traces, SQL, file paths, or class names.
- Do not change the shape between versions.

---

## 6. Authentication and authorization

- Use token authentication for third-party clients.
- Use cookie-based SPA authentication for a first-party SPA when supported.
- Hash tokens at rest.
- Scope tokens and enforce scopes per endpoint.
- Rate-limit per token and per IP.
- Authorize every object access, not just the route.
- Return `404` for cross-tenant resources when exposing existence is a risk.
- Do not put secrets in query strings.

---

## 7. Pagination, filtering, sorting

- Default to a bounded page size.
- Support cursor pagination for large or changing datasets.
- Use explicit, documented filter names.
- Allowlist sortable fields and sort directions.
- Do not expose raw SQL, column names, or arbitrary query expressions.
- Return stable ordering. Add a tiebreaker (usually `id`) to every sort.

---

## 8. Performance and reliability

- Avoid N+1 queries with eager loading.
- Select only needed columns for list endpoints.
- Cache expensive, user-independent reads with a clear invalidation rule.
- Use timeouts for every downstream call.
- Use background jobs for work that does not need to finish in the request.
- Keep responses small; support field selection or sparse fieldsets for large resources.
- Use compression and conditional requests where appropriate.
- Protect against abusive payloads with body-size limits.

---

## 9. Documentation and contracts

- Publish an OpenAPI document or equivalent.
- Keep examples executable or generated from tests.
- Document authentication, errors, pagination, rate limits, and versioning.
- Generate client SDKs from the contract when consumers need them.
- Treat the contract as code: review changes, run contract tests, and version breaks.

---

## 10. Testing

- Feature-test each endpoint through the real middleware and auth stack.
- Assert status, headers, JSON shape, and absence of sensitive fields.
- Test validation failure for every required field.
- Test `401`, `403`, `404`, `409`, `422`, and `429`.
- Test pagination boundaries and invalid filters.
- Test idempotency for retried creates.
- Test rate limiting.
- Run contract tests against the published schema.
- Use fakes for downstream services.

---

## 11. Anti-patterns

- Returning raw models with accidental fields.
- Using `200` for every outcome.
- Mixing error shapes across endpoints.
- Exposing internal IDs or stack traces.
- Unbounded `per_page`.
- Filtering or sorting by arbitrary column names.
- Authenticating with a session on a stateless API.
- Trusting a client-supplied tenant or owner.
- Breaking a field name without a version.
- Using a `POST` for a read because it is convenient.
- Returning a huge list without pagination.

---

## 12. Definition of done

- [ ] Route is under the versioned API prefix.
- [ ] Authentication and authorization are enforced and tested.
- [ ] Input is validated; unknown and oversized payloads are rejected.
- [ ] Response uses the shared envelope and omits sensitive fields.
- [ ] Status codes match the outcome.
- [ ] Pagination/filtering/sorting are bounded.
- [ ] Errors use the stable error shape.
- [ ] Rate limiting is applied where needed.
- [ ] Contract/docs are updated.
- [ ] Tests cover success, validation, auth, not found, conflict, and rate limit.
