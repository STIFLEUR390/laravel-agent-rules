# AGENTS.md - Laravel PHP: Inertia Monolith

> **Scope:** one Laravel PHP application that renders React, Vue, or Svelte page components through Inertia, with server-side routing and controllers. No separate SPA and no parallel JSON API for the same pages.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/inertia.md`
3. `../../stacks/php-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing SSR, assets, queues, or deploy

## Project map

```text
routes/web.php -> app/Http/Controllers -> app/Http/Requests
               -> app/Actions or domain code
               -> app/Models -> Inertia::render('Page', props)
               -> resources/js/pages/Page.tsx|vue|svelte
```

## Must

- One route and controller action per page, exactly as in a server-rendered monolith.
- Return `Inertia::render('Page/Name', $props)` from page controllers. Never return JSON or a full Blade page for an Inertia route.
- Keep page components under `resources/js/pages`; the component name must match the path.
- Pass minimal, explicit, serializable props. Use API Resources or explicit arrays, never raw models with hidden fields.
- Use `HandleInertiaRequests::share()` only for lean global data. Wrap expensive shared data in a lazy prop.
- Use deferred, optional, once, and merge props for expensive or paginated data.
- Validate with `FormRequest`; on failure Laravel redirects back with errors. Inertia exposes them as the `errors` prop. Never return `422` JSON for an Inertia form.
- Redirect after writes. Use `redirect()->route(...)` or `back()` with a flash message.
- Use the Inertia `<Link>` component for internal navigation and `router.visit()` for programmatic visits.
- Use `<Form>` or `useForm`; disable submission while processing and show field errors.
- Authorize on the server before rendering or passing props. Hiding a component is not authorization.
- Keep layouts persistent for navigation and shell state.
- Type page props in TypeScript and keep them aligned with the server payload.
- If SSR is enabled, build `npm run build:ssr`, run the SSR server, set `INERTIA_SSR=true`, and guard browser-only APIs.
- Run `php artisan test`, `./vendor/bin/pint --dirty`, and the frontend checks before handoff.

## Must not

- Build a second JSON API or call `fetch()`/Axios to load page data.
- Pass secrets, tokens, password hashes, internal notes, or other tenants' data in props.
- Use client-side authorization or client-only validation as the source of truth.
- Use plain `<a href>` for internal links.
- Add a client-side router or duplicate server props in a global store.
- Return `422` from an Inertia form submission.
- Use browser-only APIs during SSR without a guard.
- Add Inertia pages to an API application or Blade pages to an Inertia application.

## Workflow

1. Add the route and controller action.
2. Build the props from resources or explicit arrays.
3. Create or update the page component and its TypeScript props.
4. Add the form or link behavior with Inertia primitives.
5. Add an Inertia feature test for component and props, plus a failure path.
6. Run the verification commands.

## Verification

```shell
php artisan test
./vendor/bin/pint --dirty
npm run build
# run the project's type-check script if it defines one
```

If SSR is enabled:

```shell
npm run build:ssr
php artisan inertia:start-ssr
```

## Handoff

Report the page, props contract, changed files, commands run, anything not verified, and any SSR or asset build step.

## References

- Pattern: `../../rules/patterns/inertia.md`
- Stack: `../../stacks/php-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Inertia docs: `inertia-js/laravel-inertia/the-basics/`, `data-props/`, `advanced/server-side-rendering.mdx`, `advanced/testing.mdx`
- Laravel docs: `laravel/frontend.md`, `starter-kits.md`, `vite.md`, `validation.md`, `authorization.md`
