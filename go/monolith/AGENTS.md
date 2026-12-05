# AGENTS.md - Laravel for Go: Monolith Without Inertia

> **Scope:** one Laravel for Go application serving server-rendered HTML with `html/template`, optionally htmx or Alpine. No Inertia page layer and no separate SPA.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/monolith.md`
3. `../../stacks/go-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing build, schema, queues, or deploy

## Project map

```text
routes/web.go -> handlers/<resource> -> web.View("posts.show", data)
              -> models -> resources/views/posts/show.html -> HTML
```

New applications ship with Inertia. For this profile, do not call `inertia.Render`, do not add Inertia page components, and remove the Inertia middleware from the `web` group if it is not needed.

## Must

- Put browser routes in `routes/web.go`; register them as `Routes.Web` in `bootstrap/app.go`.
- Give each resource its own handler package under `handlers/`, such as `handlers/posts`.
- Return `web.View("posts.show", data)` from page handlers. Return `web.Redirect` or `web.RedirectRoute` after writes.
- Use `web.JSON` only for a real API route, not for a browser page.
- Validate with `r.Validate[T]()` and a struct that implements `Rules()`. Read only the validated struct.
- Authorize with `auth.Authorize` and policies (`auth.Ability[models.User]`). Hiding UI is not authorization.
- Use route model binding with `model.FromRoute[T]` and return the framework's 404 when missing.
- Use `model.Query[T]()` with eager loading and pagination; avoid N+1 queries.
- Wrap multi-write operations in a transaction.
- Dispatch slow work to jobs (`jobs.All`) after commit where appropriate.
- Escape output by default. Go templates escape for HTML, attributes, and URLs. Only pass `template.HTML` for trusted markup.
- Include CSRF tokens in forms through the framework's helpers. Use method spoofing for PUT/PATCH/DELETE in HTML forms.
- Run `go test ./...`, `gofmt -w .`, `go vet ./...`, and `npm run check` before handoff.

## Must not

- Add Inertia, React, Vue, Svelte, or a client-side router.
- Put SQL, HTTP calls, or business rules in templates.
- Read unvalidated request fields or trust client-supplied ownership, role, or price.
- Return JSON from a browser page route.
- Start a goroutine with `go` and use the request context after the response. Use `r.Background` for work that outlives the response.
- Store request-specific data in a shared service.
- Edit an applied migration; create a new one.
- Skip registration in `jobs.All`, `listeners.All`, `migrations.All`, or `commands.All`.

## Workflow

1. Find the route, handler package, model, and view involved.
2. Add a migration and model change only if the data model changes.
3. Implement validation and authorization before the write.
4. Implement the domain logic, then the handler, then the template.
5. Add a feature test for success and one failure path.
6. Run the verification commands.

## Verification

```shell
go test ./...
gofmt -w .
go vet ./...
npm run types:check
npm run check
```

## Handoff

Report changed files, commands run, anything not verified, and any registration list or migration the user must update.

## References

- Pattern: `../../rules/patterns/monolith.md`
- Stack: `../../stacks/go-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `go/routing.md`, `handlers.md`, `views.md`, `templates.md`, `validation.md`, `authorization.md`, `models.md`, `testing.md`
