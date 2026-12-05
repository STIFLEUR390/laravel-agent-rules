# Pattern: Server-Rendered Monolith Without Inertia

**Use when:** one application serves HTML from the server, with Blade, Go templates, or MiniJinja. Optional Livewire/Alpine/htmx for dynamic islands. No Inertia and no separate SPA.

**Do not use when:** the product is JSON-only (use `api.md`) or the UI is an Inertia SPA (use `inertia.md`).

---

## 1. Shape

```text
request -> route -> middleware -> controller/handler
        -> form request / typed input -> domain action
        -> model/query -> view/template -> HTML
```

The server owns routing, rendering, validation, authorization, and persistence. JavaScript is an enhancement, not a second application.

---

## 2. Rules

### Routing and controllers

- Put browser routes in the web route file. Add API routes only for a real machine interface.
- Use resource routes for standard CRUD.
- Keep route closures for trivial redirects or health pages only.
- One controller/handler per resource or page group.
- Controller methods should read as a short sequence: authorize, validate, act, respond.
- Use route model binding for records and return `404` when missing.
- Use named routes for every link and redirect.

### Input

- Validate with a form request or typed input object.
- Authorize inside the form request when the rule is request-specific.
- Use only validated data.
- Preserve old input and field errors on validation failure.
- Reject unexpected fields when the form is strict.
- Treat query parameters as input: validate filters, sort keys, and pagination limits.

### Domain logic

- Put multi-step operations in an action or domain service.
- Use a transaction when more than one row or table changes.
- Dispatch slow work to a queue after commit.
- Emit domain events for facts that other parts of the application care about.
- Keep models focused on persistence, relationships, scopes, casts, and small domain helpers.

### Views

- Use a layout and reusable components.
- Escape output by default.
- Never query the database from a template.
- Never put authorization or pricing logic in a template.
- Keep templates mostly declarative; move branching logic into view models or prepared data.
- Render pagination from the framework's paginator.
- Use the framework's asset helper for built CSS/JS.

### Forms

- Every state-changing form includes a CSRF token.
- Use method spoofing for PUT/PATCH/DELETE in HTML forms.
- Redirect after a successful POST/PUT/PATCH/DELETE.
- Show a flash message after redirect.
- Disable double submission on the client, but still make the server idempotent where duplicate writes matter.

### Auth

- Use session authentication for browser routes.
- Use policies/gates for object-level authorization.
- Protect admin routes with a dedicated middleware and policy.
- Re-check authorization in actions called from jobs or commands.

---

## 3. Rendering choices

| Need | Preferred approach |
| --- | --- |
| Static page | Controller + template |
| CRUD | Resource routes + controller + templates |
| Reusable UI | Template components |
| Small dynamic island | Livewire (PHP) or htmx/Alpine |
| Full-page live updates | Polling or broadcast to a small script, not a second SPA |
| Charts | Server-rendered data + a small chart script |
| File upload | Standard multipart form + server-side validation |

Do not introduce a client-side router. Do not add a JSON API solely to feed the same page.

---

## 4. Performance

- Eager-load relationships used by the view.
- Paginate every list.
- Select only the columns the page needs when tables are wide.
- Add indexes for filters, joins, and ordering.
- Cache expensive, shared fragments with a clear invalidation rule.
- Avoid caching per-user HTML unless the cache key includes the user and permissions.
- Measure query count on list pages before optimizing.

---

## 5. Testing

- Feature-test each page and form through the real stack.
- Assert the rendered view/template and the data it receives.
- Assert validation errors and old input.
- Assert authorization for guest, owner, non-owner, and admin.
- Assert database state after writes.
- Test one dynamic-island interaction at the HTTP or component level.
- Use a browser test only for critical multi-step journeys.

---

## 6. Anti-patterns

- Business logic in templates.
- Queries in templates.
- JSON responses from browser page routes.
- A separate SPA added "for interactivity".
- Client-side-only validation.
- Hiding admin links instead of authorizing admin actions.
- Returning a view directly from a POST without redirecting.
- Unbounded lists.
- One giant controller for the whole application.

---

## 7. Definition of done

- [ ] The page renders through a real request.
- [ ] Input is validated and only validated data is used.
- [ ] Authorization is enforced server-side.
- [ ] The form has CSRF and redirects on success.
- [ ] The template escapes user data.
- [ ] Lists are paginated and relationships eager-loaded.
- [ ] Tests cover success, validation failure, and authorization failure.
- [ ] No SPA/Inertia layer was introduced.
