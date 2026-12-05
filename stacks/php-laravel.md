# Stack: Laravel PHP 13

**Use with:** `rules/core.md`, one file from `rules/patterns/`, and the cross-cutting rule files that apply.

Docs baseline: Laravel 13, PHP 8.3 to 8.5. Source docs: `laravel/` in this repository.

---

## 1. Versions and creation

- Laravel 13 requires PHP 8.3 or higher.
- New applications: `laravel new my-app`.
- The installer asks for a starter kit. Choose:
  - React, Vue, or Svelte for Inertia.
  - Livewire for a Blade-first monolith.
  - None for a bare Laravel application.
- Without the CLI: `composer create-project laravel/laravel my-app`.
- Add a JSON API later with `php artisan install:api` (installs Sanctum and `routes/api.php`).
- Add broadcasting with `php artisan install:broadcasting`.

---

## 2. Daily commands

```shell
composer run dev          # server + queue + logs + Vite
php artisan serve         # server only
npm run dev               # Vite only
php artisan route:list
php artisan migrate
php artisan test
./vendor/bin/pint --dirty
```

Production:

```shell
composer install --no-dev --optimize-autoloader
npm ci && npm run build
php artisan migrate --force
php artisan config:cache
php artisan route:cache
php artisan event:cache
php artisan view:cache
```

Inertia SSR:

```shell
npm run build:ssr
php artisan inertia:start-ssr
```

Set `INERTIA_SSR=true` and build `bootstrap/ssr` before starting the application.

---

## 3. Layout

```text
app/
  Actions/                     # Optional use-case classes
  Broadcasting/
  Console/Commands/
  Events/
  Exceptions/
  Http/
    Controllers/
    Middleware/
    Requests/                  # FormRequest
    Resources/                 # API/Inertia transformation
  Jobs/
  Listeners/
  Models/
  Notifications/
  Policies/
  Providers/
  Rules/                       # Custom validation rules
bootstrap/app.php              # routing, middleware, exceptions, health
config/
database/
  factories/
  migrations/
  seeders/
public/
resources/
  css/
  js/
    pages/                     # Inertia page components (starter kit)
    components/
    layouts/
  views/                       # Blade views, components, app.blade.php
routes/
  web.php
  api.php                      # only if API installed
  console.php
  channels.php                 # only if broadcasting installed
storage/
tests/
  Feature/
  Unit/
```

---

## 4. Routing

```php
Route::get('/posts', [PostController::class, 'index'])->name('posts.index');
Route::post('/posts', [PostController::class, 'store'])->name('posts.store');
Route::resource('posts', PostController::class);
Route::middleware('auth')->group(function () { /* ... */ });
Route::middleware('auth:sanctum')->get('/user', fn (Request $r) => $r->user());
```

- Browser routes: `routes/web.php` (session, CSRF, cookies).
- API routes: `routes/api.php` (stateless, `/api` prefix, JSON errors).
- Use named routes and `route()`.
- Use route model binding.
- Use `Route::resource` for CRUD and `--api` for API-only controllers.
- Use `php artisan route:list --path=api -v` to inspect middleware.

---

## 5. Controllers and requests

```php
final class PostController extends Controller
{
    public function store(StorePostRequest $request): RedirectResponse
    {
        $post = Post::create($request->validated());

        return redirect()->route('posts.show', $post)
            ->with('status', 'Post created.');
    }
}
```

- `php artisan make:controller PostController --resource --model=Post --requests`
- `php artisan make:request StorePostRequest`
- `php artisan make:resource PostResource`
- `php artisan make:policy PostPolicy --model=Post`
- Use `authorize()` in the form request or `$this->authorize()` in the controller.
- Use `$request->validated()` only.
- Use `DB::transaction()` for multi-write actions.
- Use `app(Action::class)` or constructor injection for domain actions.

---

## 6. Models and migrations

```shell
php artisan make:model Post -mfsc
php artisan make:migration add_status_to_posts_table
php artisan migrate
```

- Define `$fillable` or `$guarded` deliberately.
- Use casts for dates, enums, encrypted values, and JSON.
- Use relationships and `with()` for eager loading.
- Use factories and seeders for tests.
- Migrations are forward-only. Never edit an applied migration.
- Use `foreignId(...)->constrained()` and indexes deliberately.
- Use `Model::query()` for new queries.

---

## 7. Validation

- `FormRequest` for HTTP input.
- `$request->validate([...])` only for tiny endpoints.
- Use `Rule::unique`, `Rule::exists`, `Password::defaults()`, and custom rules.
- Return validation errors automatically:
  - Web: redirect back with errors and old input.
  - API: `422` JSON.
- Never use `$request->all()`.

---

## 8. Blade monolith

- `resources/views/layouts/app.blade.php` for the shell.
- `resources/views/components` for reusable UI.
- `@vite(['resources/css/app.css', 'resources/js/app.js'])`.
- `@csrf` in forms; `@method('PUT')` for spoofing.
- `{{ $value }}` escapes; `{!! !!}` only for trusted HTML.
- `@error`, `old()`, `@session('status')`.
- Pagination: `{{ $posts->links() }}`.
- Livewire is optional. Keep domain rules in actions so Livewire and HTTP share them.

---

## 9. API

- `php artisan install:api` installs Sanctum and `routes/api.php`.
- Use `PostResource` / `PostCollection` for output.
- Use `->middleware('auth:sanctum')` and token abilities.
- Hash tokens at rest (Sanctum does this).
- Use `RateLimiter::for()` and `throttle:`.
- Use `JsonResource` pagination and `->additional([...])` for meta.
- Use `Route::apiResource`.
- Return `201`, `204`, `404`, `409`, `422`, `429` deliberately.
- Use `Http::fake()` in tests.

JSON:API:

- `php artisan make:resource PostResource --json-api`
- Follow the JSON:API resource conventions if the project uses them.

---

## 10. Inertia

Server:

```php
use Inertia\Inertia;

return Inertia::render('Posts/Show', [
    'post' => new PostResource($post),
]);
```

- Install: `composer require inertiajs/inertia-laravel`.
- Middleware: `php artisan inertia:middleware`, then register `HandleInertiaRequests` in the `web` group.
- Root view: `resources/views/app.blade.php` with `@vite` and `<x-inertia::app />`.
- Page components: `resources/js/pages`.
- Shared data: `HandleInertiaRequests::share()`.
- Lazy props: closures; deferred props: `Inertia::defer()`; optional: `Inertia::optional()`; once: `Inertia::once()`; merge: `Inertia::merge()`.
- Validation: normal Laravel validation redirects back with errors. Do not return `422` JSON.
- Redirects: `redirect()->route(...)`; the adapter converts to `303` where needed.
- SSR: `npm run build:ssr`, `php artisan inertia:start-ssr`, `INERTIA_SSR=true`.
- Starter kits: React, Vue, Svelte (Inertia 3, Tailwind 4, shadcn).

---

## 11. Auth and authorization

- Session auth: `Auth::attempt()`, `auth` middleware, `auth:sanctum` for API tokens.
- Starter kits and Fortify provide login, registration, reset, verification, 2FA.
- Policies: `php artisan make:policy PostPolicy --model=Post`.
- Gates for non-model abilities.
- Sanctum for API tokens and first-party SPA cookie auth.
- Passport for full OAuth2 when needed.
- Rate-limit login and reset.
- Use `Password::defaults()` and hashed passwords.
- Use signed URLs for private files.

---

## 12. Queues, events, broadcasting

- `php artisan make:job ProcessPodcast`; dispatch with `ProcessPodcast::dispatch()`.
- Use `ShouldQueue` on listeners and mailables.
- Use `Bus::batch()` for batches and `Bus::chain()` for sequences.
- Use `DB::afterCommit()` or `afterCommit` when side effects must wait for commit.
- `php artisan queue:work` runs a worker. Deploy workers with the app.
- `php artisan make:event`, `make:listener`; register listeners in `EventServiceProvider` or use discovery.
- Broadcasting: `php artisan install:broadcasting`, Reverb, `broadcastOn()`, `routes/channels.php`.
- Horizon for Redis queues and monitoring.

---

## 13. Testing

```php
it('creates a post', function () {
    $user = User::factory()->create();

    $this->actingAs($user)
        ->post(route('posts.store'), ['title' => 'Hello'])
        ->assertRedirect(route('posts.index'));

    $this->assertDatabaseHas('posts', ['title' => 'Hello']);
});
```

Commands:

```shell
php artisan test
./vendor/bin/pest
./vendor/bin/phpunit
```

Tools:

- `RefreshDatabase` for database tests.
- Factories and seeders.
- `Http::fake()`, `Queue::fake()`, `Event::fake()`, `Notification::fake()`, `Storage::fake()`.
- `assertViewIs`, `assertSee`, `assertSessionHasErrors`, `assertRedirect`.
- Dusk for browser tests when needed.

---

## 14. Configuration and deployment

- `.env` is not committed. Keep `.env.example` current.
- `env()` only in `config/`; use `config('...')` elsewhere.
- `APP_KEY` encrypts cookies, sessions, and signed URLs.
- `APP_DEBUG=false` in production.
- Point the web server to `public/`.
- `/up` is the health route; configure `withRouting(health: '/up')`.
- Queue workers and the scheduler are part of the deployment.
- Use `php artisan migrate --force` in deploy.
- Use `php artisan optimize` or the individual cache commands.

---

## 15. Common pitfalls

- `$request->all()` instead of validated data.
- Querying in Blade.
- N+1 queries in lists.
- Editing applied migrations.
- Forgetting `@csrf`.
- Returning a view from a POST.
- Using `env()` outside config.
- Disabling middleware to make a test pass.
- Adding Inertia to a Blade app or Blade pages to an Inertia app.
- Returning `422` from an Inertia form.
- Forgetting to deploy queue workers.
- Running `migrate:fresh` outside local/testing.

---

## 16. Source docs

- Installation, structure, routing: `laravel/installation.md`, `structure.md`, `routing.md`
- Controllers, requests, validation: `controllers.md`, `requests.md`, `validation.md`
- Views and frontend: `views.md`, `blade.md`, `frontend.md`, `vite.md`
- Models and database: `eloquent.md`, `migrations.md`, `queries.md`
- API: `eloquent-resources.md`, `sanctum.md`, `routing.md`
- Auth: `authentication.md`, `authorization.md`, `fortify.md`, `passport.md`
- Queues and events: `queues.md`, `events.md`, `broadcasting.md`, `horizon.md`
- Testing: `testing.md`, `http-tests.md`, `database-testing.md`, `console-tests.md`, `dusk.md`
- Deployment: `deployment.md`, `octane.md`, `sail.md`, `envoy.md`
- AI tooling: `ai.md`, `boost.md`, `mcp.md`
- Inertia: `inertia-js/laravel-inertia/`
