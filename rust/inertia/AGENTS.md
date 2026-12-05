# AGENTS.md - Laravel for Rust: Inertia Monolith

> **Scope:** one Laravel for Rust application that renders React, Vue, or Svelte page components through Inertia, with server-side routing and handlers. No separate SPA and no parallel JSON API for the same pages.

## Read order

1. `../../rules/core.md`
2. `../../rules/patterns/inertia.md`
3. `../../stacks/rust-laravel.md`
4. `../../rules/security.md`
5. `../../rules/testing.md`
6. `../../rules/delivery.md` when changing SSR, assets, queues, or deploy

## Project map

```text
src/routes/web.rs -> src/http/handlers/<resource> -> inertia::render("Page", props!)
                  -> src/models
                  -> resources/js/pages/Page.tsx
```

New applications come with Inertia, React, TypeScript, Tailwind, Vite, and `HandleInertiaRequests` already configured.

## Must

- One route and handler per page, as in a server-rendered monolith.
- Return `inertia::render("Posts/Show", props! { post })` from page handlers. Never return JSON or a full HTML template for an Inertia route.
- Keep page components under `resources/js/pages`; the component name must match the path.
- Pass minimal, explicit, serializable props. Never pass raw models with hidden fields.
- Use `HandleInertiaRequests::share` only for lean global data. Wrap expensive shared data in a lazy prop.
- Use deferred, optional, once, and merge props for expensive, below-the-fold, stable, or paginated data.
- Validate with `Valid<T>` or `request.parse::<T>()`; validation failures redirect back with shared errors. Never return `422` JSON for an Inertia form.
- Redirect after writes. `HandleInertiaRequests` converts `302` to `303` for non-GET requests.
- Use the Inertia `<Link>` component for internal navigation and `router.visit()` for programmatic visits.
- Use `<Form>` or `useForm`; disable submission while processing and show field errors.
- Authorize on the server before rendering or passing props. Hiding a component is not authorization.
- Keep layouts persistent for navigation and shell state.
- Type page props in TypeScript and keep them aligned with the server payload.
- If SSR is enabled, build `npm run build:ssr`, run `node bootstrap/ssr/app.js`, set `INERTIA_SSR=true`, and guard browser-only APIs.
- Add a fallback route so unmatched URLs render through the Inertia error component.
- Run `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, `npm run types:check`, and `npm run check` before handoff.

## Must not

- Add a second JSON API or fetch page data with `fetch()`/Axios after mount.
- Pass secrets, tokens, password hashes, internal notes, or other tenants' data in props.
- Use client-side authorization or client-only validation as the source of truth.
- Use plain `<a href>` for internal links.
- Add a client-side router or duplicate server props in a global store.
- Return `422` from an Inertia form submission.
- Call `inertia::render` from an API route.
- Use browser-only APIs during SSR without a guard.

## Workflow

1. Add the route and handler.
2. Build props from explicit structs or transformations.
3. Create or update the page component and its TypeScript props.
4. Add the form or link behavior with Inertia primitives.
5. Add an Inertia feature test with `assert_inertia().component(...)`, plus a failure path.
6. Run the verification commands.

## Verification

```shell
cargo test
cargo fmt
cargo clippy --all-targets
npm run types:check
npm run check
```

If SSR is enabled:

```shell
npm run build:ssr
node bootstrap/ssr/app.js
```

## Handoff

Report the page, props contract, changed files, commands run, anything not verified, and any SSR or asset build step.

## References

- Pattern: `../../rules/patterns/inertia.md`
- Stack: `../../stacks/rust-laravel.md`
- Security: `../../rules/security.md`
- Testing: `../../rules/testing.md`
- Delivery: `../../rules/delivery.md`
- Rust Inertia docs: `rust/inertia.md`, `vite.md`
- Inertia protocol: `inertia-js/laravel-inertia/core-concepts/the-protocol.mdx`
- Inertia data props: `inertia-js/laravel-inertia/data-props/`
