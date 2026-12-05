# AGENTS.md - Architecture Profile Router

This directory is a modular instruction library for AI coding agents working on Laravel-style applications in PHP, Go, or Rust.

Each profile is a short entry point. The detailed rules live in `rules/` and `stacks/`, so no single `AGENTS.md` becomes a wall of text.

---

## 1. Pick the profile

| The repository is... | Load |
| --- | --- |
| One app, server-rendered HTML, no Inertia | `<stack>/monolith/AGENTS.md` |
| One app, JSON only, no HTML | `<stack>/api/AGENTS.md` |
| One app, Inertia + React/Vue/Svelte | `<stack>/inertia/AGENTS.md` |
| One service in a larger system, owns its data | `<stack>/microservices/AGENTS.md` |
| An app that calls or is called by other apps | `<stack>/interop/AGENTS.md` |

`<stack>` is one of:

- `php/` for Laravel PHP 13
- `go/` for Laravel for Go
- `rust/` for Laravel for Rust

Full matrix:

| Pattern | PHP | Go | Rust |
| --- | --- | --- | --- |
| Monolith, no Inertia | `php/monolith/AGENTS.md` | `go/monolith/AGENTS.md` | `rust/monolith/AGENTS.md` |
| JSON API | `php/api/AGENTS.md` | `go/api/AGENTS.md` | `rust/api/AGENTS.md` |
| Inertia | `php/inertia/AGENTS.md` | `go/inertia/AGENTS.md` | `rust/inertia/AGENTS.md` |
| Microservice | `php/microservices/AGENTS.md` | `go/microservices/AGENTS.md` | `rust/microservices/AGENTS.md` |
| Inter-application | `php/interop/AGENTS.md` | `go/interop/AGENTS.md` | `rust/interop/AGENTS.md` |

If the repository combines shapes, load more than one profile:

| Combination | Load |
| --- | --- |
| HTML pages plus a public API | monolith or Inertia **and** API |
| Inertia pages plus webhooks/integrations | Inertia **and** interop |
| A microservice with its own public API | microservices **and** API **and** interop |
| A monolith that will be split later | monolith first; do not pre-split without a concrete reason |

When two profiles overlap, the route's audience decides:

- Browser session route -> monolith or Inertia rules.
- Machine/token route -> API rules.
- Inbound webhook -> interop rules.
- Cross-service call -> microservices plus interop rules.

---

## 2. Load order

Always load:

1. The selected profile `AGENTS.md`.
2. `rules/core.md`.
3. The pattern file it references in `rules/patterns/`.
4. The stack file it references in `stacks/`.

Then load what the task touches:

- Auth, data, input, secrets, files, payments -> `rules/security.md`
- Tests or bug fixes -> `rules/testing.md`
- Build, deploy, schema, queues, cache, observability -> `rules/delivery.md`

Precedence:

```text
explicit user request
  > repository conventions and existing code
  > profile AGENTS.md
  > pattern rules
  > stack rules
  > core rules
  > general framework knowledge
```

A user request never silently overrides a security or data-loss warning. Raise the conflict.

---

## 3. Global non-negotiables

These apply to every profile and stack:

- Do the smallest correct change. Do not refactor unrelated code.
- Read the surrounding code and the installed framework docs before using an API.
- Never invent framework methods or configuration.
- Never commit secrets, production data, or generated credentials.
- Never disable authorization, CSRF, signature verification, or rate limits to make a test pass.
- Never run destructive database or filesystem commands on shared data without explicit confirmation.
- Add a regression test for every bug fix.
- Run the stack's formatter, static checks, and relevant tests before handoff.
- Report what changed, what was verified, what was not, and what remains risky.

---

## 4. Stack quick reference

| Stack | Create | Verify |
| --- | --- | --- |
| PHP | `laravel new my-app` | `php artisan test`, `./vendor/bin/pint --dirty` |
| Go | `laravel new my-app --go` | `go test ./...`, `gofmt -w .`, `go vet ./...`, `npm run check` |
| Rust | `laravel new my-app --rust` | `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, `npm run check` |

Details, layout, and idioms: `stacks/php-laravel.md`, `stacks/go-laravel.md`, `stacks/rust-laravel.md`.

---

## 5. What not to do

- Do not load every profile. Pick the ones that match the repository.
- Do not apply Inertia rules to a Blade monolith or Blade rules to an Inertia app.
- Do not apply microservice rules to a single deployable app. A modular monolith is usually the right default.
- Do not copy a Go or Rust example into a PHP app without translating the stack idioms.
- Do not treat these files as a substitute for the framework docs. They point to the exact docs to read.

---

## 6. File map

```text
agent/
  AGENTS.md                     # this router
  README.md                     # human guide and maintenance notes
  README.fr.md                  # French guide
  LICENSE
  bin/
    install.sh                  # install or update a profile in a project
    check.sh                    # validate profiles, headings, and paths
  docs/
    usage.md                    # new and existing project guide
    usage.fr.md                 # French version
  rules/
    core.md                     # working agreement, change discipline, DoD
    security.md                 # authn/authz, input, secrets, webhooks, tenancy
    testing.md                  # test strategy, fakes, matrices, contracts
    delivery.md                 # build, deploy, migrations, observability
    patterns/
      monolith.md
      api.md
      inertia.md
      microservices.md
      interop.md
  stacks/
    php-laravel.md
    go-laravel.md
    rust-laravel.md
  php/
    monolith/AGENTS.md
    api/AGENTS.md
    inertia/AGENTS.md
    microservices/AGENTS.md
    interop/AGENTS.md
  go/...                        # same five profiles
  rust/...                      # same five profiles
```

Start with the profile. Follow its read order. Stop when the task is covered.
