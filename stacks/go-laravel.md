# Stack: Laravel for Go

**Use with:** `rules/core.md`, one file from `rules/patterns/`, and the cross-cutting rule files that apply.

Docs baseline: Laravel for Go (beta), Go 1.27 or later. Source docs: `go/` in this repository.

> Laravel for Go is in beta. Releases before 1.0 may change APIs and configuration. Verify against the installed docs before using a feature you have not used in this exact version.

---

## 1. Versions and creation

- Go 1.27 or later.
- New application: `laravel new example-app --go`, or choose Go when prompted.
- The application module is always named `app`, so your imports start with `app/`, such as `app/models`.
- New applications come with Inertia, React, TypeScript, Tailwind, Vite Plus, the Inertia middleware, and `resources/views/app.html`.
- A server-rendered monolith uses the same skeleton but returns `web.View` instead of Inertia pages.
- A pure API uses the same skeleton and leaves the Inertia middleware and frontend out of the request path.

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
go run . route:list
go run . migrate
```

Verification:

```shell
go test ./...
gofmt -w .
go vet ./...
npm run types:check
npm run check
```

Build:

```shell
npm run build
go build -o app .
```

Cross-compile:

```shell
GOOS=linux GOARCH=amd64 go build -o app .
```

Inertia SSR:

```shell
npm run build:ssr
```

Set `INERTIA_SSR=true` before starting the binary.

---

## 3. Layout

```text
go.mod, go.sum
main.go                        # laravel.Run(bootstrap.Options())
bootstrap/app.go               # routes, middleware, views, services, error handling
routes/
  web.go                       # sessions, cookies, CSRF, Inertia
  api.go                       # stateless, /api prefix
  channels.go                  # broadcast authorization
  webhooks.go                  # optional bare routes
handlers/
  posts/posts.go               # one package per resource
models/
  user.go
services/
  services.go                  # Services struct, New, From
jobs/
  jobs.go                      # jobs.All
events/
listeners/
  listeners.go                 # listeners.All
workflows/
  workflows.go                 # workflows.All
commands/
  commands.go                  # commands.All
  schedule.go
database/
  migrations/                  # migrations.All
  factories/
  seeders/
resources/
  views/                       # html/template files
  resources.go                 # embeds views in the binary
  js/
    pages/                     # Inertia page components
    app.tsx
  css/
public/
storage/
tests/
  feature/                     # feature_test package
  tests.go                     # tests.New(t)
```

Rules:

- Most code lives in root-level packages, not `internal/`.
- Give each resource its own handler package, such as `handlers/posts`.
- Middleware lives in the package of the feature it belongs to, for example `billing.Subscribed`.
- Do not create a package named `middleware`; it collides with Laravel's package.
- Services live in `services/services.go`; integrations live in their own packages.

---

## 4. Routing and handlers

```go
package routes

import (
    "go.laravel.com/config"
    "go.laravel.com/routing"

    "app/handlers/posts"
)

func Web(route *routing.Router, cfg *config.Config) {
    route.Get("/posts", posts.Index)
    route.Get("/posts/{post}", posts.Show)
    route.Post("/posts", posts.Store)
}
```

Handler:

```go
func Show(r *web.Request) *web.Response {
    post, err := model.FromRoute[models.Post](r, "post")
    if err != nil {
        return web.Fail(err)
    }

    return inertia.Render("Posts/Show", inertia.Props{"post": post})
}
```

- `routes/web.go`: browser routes with session, cookies, CSRF, Inertia.
- `routes/api.go`: stateless routes under `/api`; set `APIPrefix` to version them.
- `Bare` routes: no session, no CSRF, no prefix. Use for webhooks with your own middleware.
- Register routes in `bootstrap/app.go`:
  - `Routes.Web`
  - `Routes.API`
  - `Routes.Bare`
  - `Routes.Channels`
  - `Routes.Health`
- Use `route.Inertia(uri, component)` for a page with no handler logic.
- Use `route.Handle` to mount a standard `http.Handler`.

---

## 5. Responses

- `web.Text("...")`
- `web.JSON(value)` and `web.JSON(value).WithStatus(...)`
- `web.View("posts.show", data)`
- `web.Redirect(...)`, `web.RedirectRoute(...)`
- `web.Fail(err)`
- `web.Invalid(...)` for validation responses
- `web.StreamJSON(...)` for large lists

Use `r.ExpectsJSON()` to choose between an HTML redirect and a JSON response in shared handlers.

---

## 6. Validation and input

```go
type NewPost struct {
    Title string `json:"title"`
    Body  string `json:"body"`
}

func (f *NewPost) Rules() validation.Rules {
    return validation.For(f,
        rule.Field(&f.Title, rule.Required, rule.Max(255)),
        rule.Field(&f.Body, rule.Required),
    )
}

form, err := r.Validate[NewPost]()
if err != nil {
    return web.Fail(err)
}
```

- Use `r.Validate[T]()` for JSON/body input.
- Use `r.Bind` when you need manual control.
- Use `r.Query` / `r.QueryInto` for query parameters.
- Use `model.Unique`, `model.Exists`, and custom rules where needed.
- Validation failures redirect back for HTML and return `422` for JSON.
- Never read unvalidated fields from the request.

---

## 7. Models and migrations

- A model is a struct that reads and writes one table.
- Common helpers: `model.Query[T]()`, `model.FromRoute[T](r, "param")`, `model.Create(r, &v)`, `model.Update`, `model.Delete`.
- Use relationship tags and eager loading to avoid N+1 queries.
- Use `Latest`, `Where`, `Paginate`, and typed query helpers.
- Migrations live in `database/migrations` and are listed in `migrations.All`.
- `laravel make:migration create_posts_table` writes the file and appends it to `All`.
- Migrations are forward-only. Never edit or rename an applied migration.
- New applications include a `User` model, a `users` migration, and session middleware.

---

## 8. Services and configuration

```go
type Services struct {
    Billing *billing.Client
}

func New(env *config.Env, app *laravel.App) Services {
    return Services{
        Billing: billing.NewClient(env.String("STRIPE_KEY", "")),
    }
}

func From(ctx context.Context) *Services {
    return laravel.ServicesOf[*Services](ctx)
}
```

- `New` runs once while the application boots.
- Every request shares the same services, so services must be safe for concurrent use.
- Pass per-request values (user, tenant) as method arguments, not struct fields.
- Configuration comes from `.env`; add a `Configure` function in `bootstrap/app.go` when a setting is not expressible as an env var.
- `services` is its own package to avoid import cycles: `bootstrap` imports handlers and jobs, so handlers must not import `bootstrap`.

---

## 9. Auth and authorization

- Session auth: `auth.Session[models.User]{}` appended to the `web` middleware group.
- Current user: `models.CurrentUser(r)` or `auth.User(ctx)`.
- Policies: functions in a `policies` package that return `auth.Ability[models.User]`.
- Check with `auth.Authorize(r, policies.UpdatePost(&post))`.
- Stateless auth: write a request guard that reads a bearer token and returns the user or `nil`.
- Store a SHA-256 hash of API tokens, not the token itself.
- Jobs, commands, and scheduled tasks have no logged-in user. Pass the user ID in the job and use `auth.WithUser` only when a listener needs the actor.
- Use `auth.Ability` for roles and ownership checks.

---

## 10. Queues, events, workflows

- A job is a struct with `Handle(ctx context.Context) error`.
- Create with `laravel make:job ProcessPodcast`; it appends to `jobs.All`.
- Dispatch with `queue.Dispatch(ctx, jobs.ProcessPodcast{...})`; use `queue.OnQueue(...)`, `queue.OnConnection(...)`, and `queue.Delay(...)` to tune placement.
- `laravel queue:work` starts a worker; `laravel queue:work --queue=high,default` selects queues.
- Events are structs; listeners are functions listed in `listeners.All`.
- `event.Dispatch(ctx, event)` dispatches; queued listeners run on the queue.
- Register every job and listener. A missing job fails at dispatch; a missing listener is silently never called.
- Workflows are durable multi-step processes:
  - Struct with `Handle(run *workflow.Run) error`.
  - `run.Do`, `run.Step`, `run.Sleep`, waits, and resumes.
  - Register each workflow in `workflows.All`.
  - Use workflows for multi-day or multi-service processes; use jobs for short background work.
- Schedule tasks in `commands/schedule.go`; run `laravel schedule:run` from cron or `laravel schedule:work` locally.

---

## 11. Inertia

```go
return inertia.Render("Posts/Show", inertia.Props{"post": post})
```

- New applications register `inertia.Middleware` on the `web` group in `bootstrap/app.go`.
- Root view: `resources/views/app.html`.
- Page components: `resources/js/pages`.
- Shared data: the `Share` function on `inertia.Middleware`.
- Lazy: `inertia.Lazy(...)`; deferred: `inertia.Defer(...)`; optional: `inertia.Optional(...)`; scroll/merge helpers exist for paginators.
- Inertia works only on routes that run the middleware. Calling `inertia.Render` from an API route is an error.
- Use `PreserveBigIntegers` when props contain IDs larger than JavaScript's safe integer range.
- Validation errors are shared automatically by `r.Validate`.
- Redirect after writes with `web.RedirectRoute`.
- SSR: build with `npm run build:ssr`, set `INERTIA_SSR=true`, ship `bootstrap/ssr`.

---

## 12. Testing

```go
package feature_test

import (
    "testing"

    "app/tests"
)

func TestTheWelcomePageRenders(t *testing.T) {
    client := tests.New(t)

    client.Get("/").AssertOK()
}
```

- Tests live in `tests/feature`, package `feature_test`.
- `tests.New(t)` builds the application with test overrides and `laraveltest.RefreshDatabase`.
- Use `client.Get`, `client.Post`, `client.ActingAs`, `client.FollowRedirects`.
- Assert status, redirects, headers, content, validation errors, and JSON with the fluent helpers.
- Use `laraveltest.Fake` / the framework's fakes for HTTP, queues, events, mail, and storage.
- Test Inertia pages with `AssertInertia("Component")` and `AssertInertiaMatches`.
- Test jobs, listeners, and scheduled logic directly with `client.Context()`.
- Run `go test ./...`; use `-count=1` after changing `.env` or external state.

---

## 13. Configuration and deployment

- Production binary: `npm run build && go build -o app .`.
- Ship `public/`, `storage/`, and `bootstrap/ssr/` when SSR is enabled.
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
- Run migrations with `./app migrate` or `laravel migrate`.
- Run `queue:work` and `schedule:run` as separate processes.
- Logs go to standard error by default; `storage/logs` is used by the `daily` channel.

---

## 14. Common pitfalls

- Forgetting to add a job to `jobs.All`, a listener to `listeners.All`, a workflow to `workflows.All`, a command to `commands.All`, or a migration to `migrations.All`.
- Importing `bootstrap` from a job or handler, which creates an import cycle.
- Storing request-specific data in a shared service.
- Starting a goroutine with `go` and using the request context after the response. Use `r.Background` for work that outlives the response.
- Calling `inertia.Render` from an API route.
- Assuming Go can discover files at runtime; registration lists are explicit.
- Using a package named `middleware`.
- Forgetting `gofmt` and `go vet`.
- Forgetting `npm run types:check` after changing page props.

---

## 15. Source docs

- Installation, structure, development: `go/installation.md`, `structure.md`, `development.md`
- Routing, handlers, requests, responses: `routing.md`, `handlers.md`, `requests.md`, `responses.md`
- Views and templates: `views.md`, `templates.md`
- Models and database: `models.md`, `model-relationships.md`, `queries.md`, `migrations.md`
- Validation: `validation.md`
- Auth: `authentication.md`, `authorization.md`
- Services: `services.md`, `container.md`, `configuration.md`
- Queues, events, workflows: `queues.md`, `events.md`, `workflows.md`, `scheduling.md`
- Inertia: `inertia.md`, `vite.md`
- Broadcasting: `broadcasting.md`, `websockets.md`
- Testing: `testing.md`
- Deployment: `deployment.md`
- Interop: `http-client.md`, `webhooks` sections in `csrf.md` and `routing.md`
- AI tooling: `development.md`
