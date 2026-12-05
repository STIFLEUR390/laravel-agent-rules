# Pattern: Inertia Monolith

**Use when:** one server application renders JavaScript page components (React, Vue, or Svelte) through Inertia, with server-side routing and controllers. No separate JSON API is maintained for the same pages.

**Do not use when:** the UI is server-rendered templates (use `monolith.md`) or the product is a standalone API (use `api.md`).

Reference: `inertia-js/laravel-inertia/` in this repository, especially `core-concepts/how-it-works.mdx`, `core-concepts/the-protocol.mdx`, `the-basics/`, `data-props/`, and `advanced/`.

---

## 1. Shape

```text
first visit      -> server returns HTML shell + serialized page object
Inertia visit    -> X-Inertia request -> server returns JSON page object
client           -> swaps page component, updates history, keeps layout state
```

Inertia replaces the view layer. It does not replace routing, controllers, validation, authorization, sessions, or the database.

---

## 2. Rules

### Routes and controllers

- One route and controller/handler per page, as with server-rendered views.
- Return an Inertia response (`Inertia::render`, `inertia.Render`, `inertia::render`), not JSON and not a full Blade/template page.
- Do not call Inertia render from API routes or routes outside the Inertia middleware group.
- Use route model binding and named routes exactly as in a server-rendered monolith.
- Redirect after writes. Inertia follows the redirect and refreshes the page.

### Page components

- Keep page components under `resources/js/pages` (or the starter kit's `resources/js/Pages`).
- The component name in the server response must match the file path.
- Use a persistent layout for navigation, sidebar, and shell.
- Keep page components focused on rendering and interaction, not on business rules.
- Type the props in TypeScript and keep them aligned with the server payload.
- Use the adapter's `Head` component for title/meta.
- Do not add a client-side router, a global store for server data, or a second data-fetching layer.

### Props

- Pass only the data the page needs.
- Use resources/transformers or explicit arrays, not raw models with accidental fields.
- Never pass secrets, tokens, password hashes, internal notes, or other tenants' data.
- Keep prop names stable; the client contract is the page component's props.
- Use lazy/deferred props for expensive data that should not block first render.
- Use optional/load-when-visible props for below-the-fold data.
- Use merging/infinite-scroll props for paginated lists.
- Use once props for data that should not be re-sent on every partial reload.
- Use shared data for truly global values (authenticated user summary, app name, flash status). Keep it lean.
- Avoid passing large collections without pagination.

### Shared data

- Put global props in the Inertia middleware (`HandleInertiaRequests` in PHP/Rust, `Share` in Go).
- Do not query expensive data on every request; wrap it in a lazy prop.
- Do not share authorization decisions that can become stale; re-check on the server.
- Share flash messages and validation errors through the adapter's conventions.

### Forms and validation

- Use the adapter's `<Form>` component or `useForm` helper.
- Let the server validate. Do not duplicate the full rule set on the client.
- On validation failure, redirect back with errors in the session. Inertia shares them as the `errors` prop.
- Do not return `422` JSON for an Inertia form submission. Inertia expects a redirect with shared errors.
- Use `onError`/`onSuccess` or the form component's error state.
- Disable the submit button while processing; preserve user input.
- Use `router.post`, `router.put`, etc. for manual visits.
- For file uploads, use `FormData` or the adapter's file handling; do not JSON-encode files.
- Redirect to a GET page after a successful non-GET request. The adapter converts redirects to `303` where required.

### Links and navigation

- Use the Inertia `<Link>` component for internal navigation, not a plain `<a>`.
- Use `router.visit()` for programmatic visits.
- Use prefetch intentionally; do not prefetch every link.
- Preserve scroll and state when appropriate; reset when the page is a new context.
- Use partial reloads (`only`, `except`, `reset`) to refresh a subset of props.
- Do not manually manipulate history outside the adapter.

### Authorization

- Authorize on the server before rendering the page or passing props.
- Do not rely on hiding a component or button.
- If a user loses access, the next Inertia request must fail with the correct redirect or error page.
- For error pages, use the adapter's error component so 404/403/500 match the app shell.

### SSR

- SSR is optional. Enable it only when SEO or first-paint justifies the operational cost.
- Build the SSR bundle (`npm run build:ssr`) and run the SSR server when enabled.
- Set `INERTIA_SSR=true` in the environment.
- Do not use browser-only APIs during SSR without guarding them.
- Hydration must match the server render. Do not generate random or time-dependent markup on the client only.
- Keep the SSR server healthy and monitored like the application server.

---

## 3. Props decision table

| Need | Prop type |
| --- | --- |
| Small, always needed | Eager prop |
| Expensive, not needed for first paint | Deferred/lazy prop |
| Below the fold | Optional / load when visible |
| Paginated list | Merge / infinite scroll |
| Stable data, avoid re-sending | Once prop |
| Global auth/app data | Shared prop |
| User-specific, permission-sensitive | Server-authorized eager prop |

---

## 4. Testing

- Assert the Inertia component name.
- Assert the props the page depends on.
- Assert sensitive props are absent.
- Assert validation errors are shared and the response is a redirect.
- Assert authorization redirects or error pages.
- Test the page component with a component test for rendering and interaction.
- Use an end-to-end test for critical multi-step journeys.
- Test a partial reload if the page depends on it.
- Test SSR rendering if SSR is enabled.

---

## 5. Anti-patterns

- Building a parallel JSON API for the same page.
- Fetching page data with `fetch()`/Axios after mount.
- Passing whole models with hidden fields.
- Client-side authorization.
- Returning `422` JSON from an Inertia form.
- Using `<a href>` for internal links.
- A global client store that duplicates server props.
- Unbounded collections in props.
- Using browser APIs during SSR.
- Adding a client-side router.
- Hiding errors instead of displaying them.

---

## 6. Definition of done

- [ ] The page renders through an Inertia response.
- [ ] The component name matches the file path.
- [ ] Props are minimal, typed, and free of sensitive fields.
- [ ] Shared data is lean and lazy where expensive.
- [ ] Forms use Inertia and handle server validation errors.
- [ ] Writes redirect to a GET page.
- [ ] Internal links use `<Link>`.
- [ ] Authorization is server-side and tested.
- [ ] Inertia tests assert component and props.
- [ ] SSR is either disabled or built, served, and guarded correctly.
