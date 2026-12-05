# Stack: Laravel for Rust

**Use with:** `rules/core.md`, one file from `rules/patterns/`, and the cross-cutting rule files that apply.

Docs baseline: Laravel for Rust (beta), Rust 1.99 or later. Source docs: `rust/` in this repository.

> Laravel for Rust is in beta. Releases before 1.0 may change APIs and configuration. Verify against the installed docs before using a feature you have not used in this exact version.

---

## 1. Versions and creation

- Rust 1.99 or later, installed with `rustup`.
- New application: `laravel new example-app --rust`, or choose Rust when prompted.
- The library target must stay named `app`; tests and framework code import your modules through it, as in `use app::models::User`.
- New applications come with Inertia, React, TypeScript, Tailwind, Vite Plus, `HandleInertiaRequests`, and `resources/views/app.html`.
- A server-rendered monolith uses the same skeleton but returns `view(...)` instead of Inertia pages.
- A pure API uses the same skeleton and leaves Inertia out of the middleware stack.

---

## 2. Daily commands

```shell
laravel dev                 # server + queue worker + Vite
npm run dev:server
npm run dev:queue
npm run dev:vite
laravel migrate
laravel route:list
laravel queue:work
laravel reverb:start
```

Without the CLI:

```shell
cargo run -- route:list
cargo run -- migrate
```

Verification:

```shell
cargo test
cargo fmt
cargo clippy --all-targets
npm run types:check
npm run check
```

Build:

```shell
cargo build --release
npm run build
```

Binary: `target/release/<your-project-name>`.

Inertia SSR:

```shell
npm run build:ssr
node bootstrap/ssr/app.js
```

Set `INERTIA_SSR=true` before starting the binary.

---

## 3. Layout

```text
Cargo.toml
build.rs                       # rebuilds when migrations change
src/
  main.rs                      # serves or runs a console command
  app.rs                       # configure services, auth, routes, middleware
  lib.rs                       # declares every module
  routes/
    web.rs                     # sessions, cookies, CSRF, Inertia
    api.rs                     # stateless, /api prefix
    channels.rs                # broadcast authorization
    webhooks.rs                # optional bare routes
  http/
    handlers/                  # one module per resource
    middleware/                # HandleInertiaRequests and custom middleware
  models/
  config/
    database.rs
    cors.rs
    services.rs
  console/
    mod.rs                     # commands and schedule
  events/
  listeners/
  jobs/
  services/
  policies/
  actions/                     # optional reusable operations
  features.rs
database/
  migrations/
  seeders/
  factories/
resources/
  views/                       # MiniJinja templates and app.html
  js/
    pages/                     # Inertia page components
    app.tsx
  css/
public/
storage/
bootstrap/ssr/
tests/
```

Rules:

- Declare every module in `src/lib.rs`. Rust does not discover files.
- Declare every file in its module's `mod.rs`.
- Keep `lib` named `app` even if the package name changes.
- Handlers live in `src/http/handlers/<resource>.rs`.
- Middleware lives in `src/http/middleware`.
- Group a larger feature in its own module when that keeps the client, config, middleware, and jobs together.

---

## 4. Routing and handlers

```rust
use laravel::prelude::*;

use crate::http::handlers::posts;

pub fn routes(route: &mut Router) {
    route.get("/posts", posts::index);
    route.get("/posts/{post}", posts::show);
    route.post("/posts", posts::store);
}
```

Register route files in `src/app.rs`:

```rust
Application::configure()
    .with_routing(|routing, _| {
        routing
            .web(routes::web::routes)
            .api(routes::api::routes);
    })
```

- `web`: session, encrypted cookies, CSRF, Inertia.
- `api`: stateless, `/api` prefix, JSON errors.
- `routes(...)`: no session, no CSRF, no prefix. Use for webhooks with your own middleware.
- `route.middleware(...).group(...)` for groups.
- `without_middleware::<T>()` for exceptions.
- `route!` and `redirect!` generate URLs and redirects from handlers.

Handlers extract arguments:

```rust
pub async fn show(post: Post) -> Page {
    inertia::render("Posts/Show", props! { post })
}
```

Extractors include `Request`, route models, `Inject<T>`, `Auth<User>`, `Authenticated<User>`, `Valid<T>`, `Query<T>`, and `Section<T>`.

---

## 5. Responses

- Return `String`, `&'static str`, or `Html` for text.
- Return `Json(value)` for JSON.
- Return `view("posts.show", data! { post })` for server-rendered templates.
- Return `Redirect::to(...)`, `Redirect::back()`, or `redirect!(handler)`.
- Return `laravel::Result<T>` and use `?`.
- Use `StatusCode` or `(StatusCode, body)` when needed.
- Use `JsonStream` for large lists.
- Use `laravel::abort(404)` for missing resources when not using model binding.

---

## 6. Validation and input

```rust
use laravel::prelude::*;

#[laravel::input]
pub struct StorePost {
    pub title: String,
    pub body: String,
}

pub async fn store(request: Request) -> laravel::Result<Redirect> {
    let input = request.parse::<StorePost>()?;
    // ...
    Ok(Redirect::to("/posts"))
}
```

- Use `#[laravel::input]` for typed validated input.
- Use `Valid<T>` as a handler argument to validate before the handler runs.
- Use `request.parse::<T>()` when you need to validate inside the handler.
- Use `#[laravel::query]` and `Query<T>` for query parameters.
- Use `Rule::unique` and `Rule::exists` for database rules.
- Use `invalid!` or `request.validate::<T>()` when you need custom error handling.
- Validation failures redirect back for HTML and return `422` for JSON.
- Use lenient input filters only for display or search, never for writes.

---

## 7. Models and migrations

- Define models with `#[model]`.
- Use typed column queries and relationships.
- Use eager loading with `.with(...)` and `.load(...)` from the prelude.
- Use `#[derive(Authenticatable)]` for the user model and skip password/token fields with `#[serde(skip)]`.
- Use `#[policy]` for authorization.
- Migrations live in `database/migrations` and compile into the binary.
- `laravel make:migration create_posts_table` writes a migration.
- `build.rs` rebuilds when a migration is added.
- Migrations are forward-only. Never edit or rename an applied migration.
- New applications include `src/models/user.rs`, a `users` migration, and the session guard.

---

## 8. Services and configuration

- Register services in `src/app.rs` with `singleton`, `bind`, `singleton_as`, or `instance`.
- Use `#[singleton]` or `#[bind]` next to the service code to avoid a growing `app.rs`.
- `singleton` builds once and shares; `bind` builds a fresh instance per request.
- Use `bind` for services that read request context (tenant, user).
- Handlers ask for `Inject<T>`.
- Use trait contracts (`Inject<dyn Trait>`) when the implementation may be swapped.
- Keep stateless domain logic as plain `pub async fn` functions, not container services.
- Configuration lives in `src/config` and `.env`; use `Section<T>` for typed sections.
- Use `laravel::config()` only where dependency injection is not practical.

---

## 9. Auth and authorization

- Session guard is registered in `src/app.rs`.
- `Authenticated<User>` for routes that require login.
- `Auth<User>` for routes that allow guests.
- `request.authenticated()` when only a boolean is needed.
- `request.user().await?` to load the user.
- Stateless auth: implement `RequestGuard` on a service, register it, and read a bearer token or signature.
- Store a SHA-256 hash of API tokens, not the token.
- Policies are `#[policy]` structs with compile-time-checked abilities.
- Use `user.authorize(...)`, `request.authorize(...)`, or `can`/`authorize` from the prelude.
- Jobs and commands have no logged-in user; carry the actor ID explicitly.
- Use `#[laravel::auth::page(...)]` attributes to mark login-required pages.

---

## 10. Queues, events, tasks

- A job is a struct with `#[derive(Queueable)]` and a `#[job]` impl with `async fn handle(self)`.
- Dispatch with `ProcessPodcast { ... }.dispatch().await?`.
- Queue options: connection, queue, delay, `on_group` for SQS FIFO, `deduplication_id`.
- `laravel queue:work` starts a worker.
- Register jobs by declaring their module in `src/lib.rs` and `src/jobs/mod.rs`; Laravel discovers attributes in declared modules.
- Events are structs with `#[derive(Event)]`; listeners are `#[listener]` functions.
- Use queued listeners for slow side effects.
- Use `event::dispatch` and `event::dispatch_background` where appropriate.
- Use `laravel::task` helpers rather than `tokio::spawn` so context and tracing propagate.
- `task::try_join!` runs operations concurrently.
- Use `task::background` for work that outlives the response.
- Use blocking helpers for CPU-bound work instead of blocking the async runtime.
- Workflows are not a separate first-class feature in the Rust docs; use queued job chains, persisted status, or an external workflow engine.

---

## 11. Inertia

```rust
use laravel::inertia::{self, Page, props};

pub async fn show(post: Post) -> Page {
    inertia::render("Posts/Show", props! { post })
}
```

- `HandleInertiaRequests` lives in `src/http/middleware` and is registered on the `web` group in `src/app.rs`.
- Root view: `resources/views/app.html` by default; override `root_view` to change it.
- Page components: `resources/js/pages`.
- Shared data: `HandleInertiaRequests::share`.
- Prop helpers: `props!`, lazy/deferred/optional props, merge helpers.
- `inertia::render` only works on routes that run the Inertia middleware.
- Validation errors are shared automatically by `Valid<T>` and `request.validate`.
- Redirect after writes; `HandleInertiaRequests` converts `302` to `303` for non-GET requests.
- Error pages: return a component name from `error_page`; add a fallback route so unmatched URLs render through Inertia.
- History encryption: configure it when logged-out users could see private pages via the back button.
- SSR: `npm run build:ssr`, set `INERTIA_SSR=true`, run `node bootstrap/ssr/app.js`.
- Do not use browser-only APIs during SSR.

---

## 12. Testing

```rust
use laravel::testing::prelude::*;

#[laravel::test]
async fn the_welcome_page_renders(app: Application) {
    app.get("/").await.assert_ok();
}
```

- Integration tests live in `tests/` and use `#[laravel::test]`.
- A test with no parameters runs as a lightweight unit test without booting an application.
- An `Application` parameter gives the test an isolated application.
- `src/testing.rs` starts from the same `configure` function as production.
- Use `.refresh_database()` for database tests.
- Use `acting_as(&user)`, `.token("...")`, `with_cookies_from(&response)`.
- Assert with `assert_ok`, `assert_status`, `assert_see`, `assert_redirect`, `assert_json`, `assert_validation_errors`, and Inertia assertions such as `assert_inertia().component("...")`.
- Use fakes for HTTP, queues, events, mail, storage.
- Swap services with the container in tests.
- Run `cargo test`; `cargo nextest run` is supported.

---

## 13. Configuration and deployment

- Release binary: `cargo build --release`.
- Ship `public/`, `resources/views/`, `storage/`, and `bootstrap/ssr/` when SSR is enabled.
- Start the binary from the application directory, or set `APP_BASE_PATH`.
- Required environment:
  - `APP_ENV=production`
  - `APP_DEBUG=false`
  - `APP_KEY=base64:...`
  - `APP_URL=https://example.com`
  - `DATABASE_URL=...`
- Listen on `0.0.0.0` in a container: `SERVER_HOST=0.0.0.0`, `SERVER_PORT=8000`.
- Graceful shutdown: `SERVER_SHUTDOWN_TIMEOUT` defaults to 20 seconds.
- Health route: `/up`.
- Run migrations with `./example-app migrate` or `laravel migrate`.
- Run `queue:work` and `schedule:run` as separate processes.
- Logs go to standard error by default; `storage/logs` is used by the `daily` channel.
- Cargo build artifacts can be large. Use `.cargo/config.toml` shared build cache and avoid local release builds unless needed.

---

## 14. Common pitfalls

- Forgetting a `mod` declaration. Rust silently skips the file and nothing in it runs.
- Renaming the `[lib]` target away from `app`.
- Using `tokio::spawn` instead of `laravel::task` helpers.
- Blocking the async runtime with CPU or synchronous I/O.
- Calling `inertia::render` from an API route.
- Using `safe` on untrusted HTML.
- Editing an applied migration; migrations compile into the binary.
- Forgetting `cargo fmt` and `cargo clippy --all-targets`.
- Forgetting `npm run types:check` after changing page props.
- Assuming the framework discovers files; declared modules and attributes matter.

---

## 15. Source docs

- Installation, structure, development: `rust/installation.md`, `structure.md`, `development.md`
- Prelude and routing: `prelude.md`, `routing.md`
- Handlers, requests, responses: `handlers.md`, `requests.md`, `responses.md`
- Views and templates: `views.md`, `templates.md`
- Models and database: `models.md`, `model-relationships.md`, `queries.md`, `migrations.md`
- Validation: `validation.md`
- Services and container: `container.md`, `configuration.md`
- Auth: `authentication.md`, `authorization.md`
- Queues, events, tasks: `queues.md`, `events.md`, `tasks.md`, `scheduling.md`
- Inertia: `inertia.md`, `vite.md`
- Broadcasting: `broadcasting.md`, `websockets.md`
- Testing: `testing.md`
- Deployment: `deployment.md`
- Interop: `http-client.md`, `csrf.md`, `routing.md`
- AI tooling: `development.md`
