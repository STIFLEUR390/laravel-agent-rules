# AGENTS.md - Laravel for Rust: Monolith Without Inertia

> **Scope:** one Laravel for Rust application serving server-rendered HTML with MiniJinja templates, optionally htmx or Alpine. No Inertia page layer and no separate SPA.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/monolith.md`
3. `../../stacks/rust-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing build, schema, queues, or deploy

## Project map

```text
src/routes/web.rs -> src/http/handlers/<resource> -> view("posts.show", data! { post })
                  -> src/models -> resources/views/posts/show.html -> HTML
```

New applications ship with Inertia. For this profile, do not call `inertia::render`, do not add Inertia page components, and remove `HandleInertiaRequests` from the `web` group if it is not needed.

## Must

- Put browser routes in `src/routes/web.rs` and register them with `.web(routes::web::routes)` in `src/app.rs`.
- Give each resource its own handler module under `src/http/handlers`.
- Return `view("posts.show", data! { post })` from page handlers. Return `redirect!(...)` or `Redirect::to(...)` after writes.
- Use `Json(...)` only for a real API route, not for a browser page.
- Validate with `Valid<T>` or `request.parse::<T>()` and `#[laravel::input]`. Read only the validated struct.
- Authorize with `#[policy]` structs and `user.authorize(...)` / `request.authorize(...)`. Hiding UI is not authorization.
- Use route model binding and `laravel::abort(404)` when a record is missing.
- Use typed queries, eager loading with `.with(...)` / `.load(...)`, and pagination; avoid N+1 queries.
- Wrap multi-write operations in a transaction.
- Dispatch slow work to jobs or background tasks.
- Escape output by default. MiniJinja escapes `{{ }}`. Use `safe` only for trusted HTML.
- Include CSRF tokens through the framework's form helpers and method spoofing for PUT/PATCH/DELETE.
- Run `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, and `npm run check` before handoff.

## Must not

- Add Inertia, React, Vue, Svelte, or a client-side router.
- Put SQL, HTTP calls, or business rules in templates.
- Read unvalidated request fields or trust client-supplied ownership, role, or price.
- Return JSON from a browser page route.
- Use `tokio::spawn` instead of `laravel::task` helpers.
- Block the async runtime with CPU or synchronous I/O.
- Edit an applied migration; create a new one.
- Forget a `mod` declaration; Rust silently skips undeclared files.

## Workflow

1. Find the route, handler module, model, and template involved.
2. Add a migration and model change only if the data model changes.
3. Implement validation and authorization before the write.
4. Implement the domain logic, then the handler, then the template.
5. Add a feature test for success and one failure path.
6. Run the verification commands.

## Verification

```shell
cargo test
cargo fmt
cargo clippy --all-targets
npm run types:check
npm run check
```

## Handoff

Report changed files, commands run, anything not verified, and any module declaration or migration the user must update.

## References

- Pattern: `../../rules/patterns/monolith.md`
- Stack: `../../stacks/rust-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `rust/routing.md`, `handlers.md`, `views.md`, `templates.md`, `validation.md`, `authorization.md`, `models.md`, `testing.md`
