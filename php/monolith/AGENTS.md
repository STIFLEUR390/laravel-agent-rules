# AGENTS.md - Laravel PHP: Monolith Without Inertia

> **Scope:** one Laravel PHP application serving server-rendered HTML with Blade, optionally Livewire or Alpine. No Inertia, no separate SPA, no JSON API unless explicitly added.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/monolith.md`
3. `../../stacks/php-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing schema, config, queues, or deploy

If this repository has its own `AGENTS.md` or team conventions, they override this profile where they are more specific. Report conflicts instead of guessing.

## Project map

```text
routes/web.php -> app/Http/Controllers -> app/Http/Requests
               -> app/Actions or domain code
               -> app/Models -> resources/views -> HTML
```

New code goes in the standard Laravel location. Use `php artisan make:*` instead of hand-creating files when a generator exists.

## Must

- Put browser routes in `routes/web.php`; keep `routes/api.php` out unless the application actually exposes an API.
- Use `Route::resource` for CRUD, named routes, and route model binding.
- Validate with a `FormRequest`; read only `$request->validated()`.
- Authorize with policies, gates, or `$this->authorize()`. Hiding UI is not authorization.
- Keep controllers thin: authorize, validate, call an action, return a view or redirect.
- Return `view(...)` from page controllers. Never return HTML strings from controllers.
- Use Blade escaping (`{{ }}`); `{!! !!}` only for trusted, sanitized HTML.
- Include `@csrf` in every state-changing form and `@method(...)` for spoofed verbs.
- Redirect after writes, with a flash message. Let validation failures redirect back with errors and old input.
- Eager-load relationships, paginate every list, and add indexes for filters and ordering.
- Wrap multi-write operations in `DB::transaction()`.
- Queue slow work with jobs; dispatch after commit when side effects must not run on rollback.
- Run `php artisan test` and `./vendor/bin/pint --dirty` before handoff.

## Must not

- Add Inertia, React, Vue, Svelte, or a client-side router.
- Query the database or put business rules in Blade.
- Use `$request->all()`, disable CSRF, or remove middleware to make a test pass.
- Edit an applied migration; create a new one.
- Put secrets in code, tests, logs, or committed `.env` files.
- Use `env()` outside `config/`.
- Rewrite unrelated code or reformat the repository.

## Workflow

1. Find the route, controller, form request, action, model, and view involved.
2. Add or update the migration only if the data model changes.
3. Implement validation and authorization before the write.
4. Implement the action, then the controller, then the view.
5. Add a feature test for the happy path and one failure path.
6. Run the verification commands.

## Verification

```shell
php artisan test
./vendor/bin/pint --dirty
php artisan route:list
```

For risky migrations, inspect with `php artisan migrate --pretend` before running anything. Never run `migrate:fresh` outside local/testing.

## Handoff

Report changed files, commands run and their results, anything not verified, and any migration or configuration step the user must perform.

## References

- Pattern: `../../rules/patterns/monolith.md`
- Stack: `../../stacks/php-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Source docs: `laravel/routing.md`, `controllers.md`, `requests.md`, `views.md`, `blade.md`, `validation.md`, `authorization.md`, `eloquent.md`, `testing.md`
