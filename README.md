# Laravel Agent Rules

English | [Français](README.fr.md)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Profiles](https://img.shields.io/badge/profiles-15-informational)](#matrix)
[![Agents](https://img.shields.io/badge/agents-Claude%20Code%20%7C%20Codex%20%7C%20OpenCode%20%7C%20Pi-black)](#supported-agents)

Modular `AGENTS.md` profiles and supporting rules for AI coding agents working on Laravel-style applications.

- Laravel PHP 13
- Laravel for Go (beta)
- Laravel for Rust (beta)

The library covers five application shapes:

1. Server-rendered monolith without Inertia.
2. JSON API backend.
3. Monolith with Inertia.
4. One service in a microservice system.
5. An application that communicates with other applications.

Works with Claude Code, Codex CLI, OpenCode, Pi, and any tool that reads `AGENTS.md`.

---

## Quick start

Clone the library once, then install a profile into a project:

```shell
git clone https://github.com/STIFLEUR390/laravel-agent-rules.git ~/tools/laravel-agent-rules
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/my-app --profile php/api
```

The installer copies the library to `my-app/agent/`, adds a short managed block to `my-app/AGENTS.md`, and creates `CLAUDE.md` with `@AGENTS.md` when that file is missing.

From inside the project:

```shell
cd ~/code/my-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/inertia
```

Switch profile later, without touching the rest of `AGENTS.md`:

```shell
./agent/bin/install.sh --target . --profile php/monolith
```

Full setup for new and existing projects, plus per-agent configuration:

- [Usage guide (English)](docs/usage.md)
- [Guide d'utilisation (français)](docs/usage.fr.md)

---

## Supported stacks

| Stack | Create | Verify |
| --- | --- | --- |
| PHP | `laravel new my-app` | `php artisan test`, `./vendor/bin/pint --dirty` |
| Go | `laravel new my-app --go` | `go test ./...`, `gofmt -w .`, `go vet ./...`, `npm run check` |
| Rust | `laravel new my-app --rust` | `cargo test`, `cargo fmt`, `cargo clippy --all-targets`, `npm run check` |

Details, layout, and idioms: `stacks/php-laravel.md`, `stacks/go-laravel.md`, `stacks/rust-laravel.md`.

---

## Supported agents

| Agent | Entry point | Notes |
| --- | --- | --- |
| Claude Code | `CLAUDE.md` importing `@AGENTS.md` | Optional subagents under `.claude/agents/` |
| Codex CLI | `AGENTS.md` from the project root | Nested files are read on demand; 32 KiB instruction cap |
| OpenCode | `AGENTS.md`, `CLAUDE.md` fallback | Optional subagents in `.opencode/agents/` and commands in `.opencode/commands/` |
| Pi | `AGENTS.md` from the working directory upward | Project config in `.pi/`, skills in `.pi/skills/` |

Each tool only needs the entry point. The profile and rule files load on demand, so the root file stays small.

---

## Matrix

| | PHP | Go | Rust |
| --- | --- | --- | --- |
| Monolith, no Inertia | `php/monolith/AGENTS.md` | `go/monolith/AGENTS.md` | `rust/monolith/AGENTS.md` |
| JSON API | `php/api/AGENTS.md` | `go/api/AGENTS.md` | `rust/api/AGENTS.md` |
| Inertia | `php/inertia/AGENTS.md` | `go/inertia/AGENTS.md` | `rust/inertia/AGENTS.md` |
| Microservice | `php/microservices/AGENTS.md` | `go/microservices/AGENTS.md` | `rust/microservices/AGENTS.md` |
| Inter-application | `php/interop/AGENTS.md` | `go/interop/AGENTS.md` | `rust/interop/AGENTS.md` |

Router: `AGENTS.md` at the root of this directory.

---

## Why the files are split

A single `AGENTS.md` per profile becomes long, repeated, and hard to maintain. This library separates:

| Layer | Purpose | Example |
| --- | --- | --- |
| Profile entry point | "Which rules apply here?" | `php/api/AGENTS.md` |
| Pattern rules | Architecture-level behavior | `rules/patterns/api.md` |
| Stack reference | Commands, layout, idioms | `stacks/php-laravel.md` |
| Cross-cutting rules | Security, testing, delivery | `rules/security.md` |

Each profile is about 80 to 95 lines. The detailed material loads only when the task needs it.

---

## Usage

### Choose one profile

| The application is... | Profile |
| --- | --- |
| Blade or Livewire, server-rendered, no Inertia | `<stack>/monolith` |
| JSON only, consumed by a SPA, mobile app, CLI, or service | `<stack>/api` |
| Inertia + React, Vue, or Svelte | `<stack>/inertia` |
| One service in a larger system, owns its data | `<stack>/microservices` |
| Calls other apps or receives webhooks | `<stack>/interop` |

A project can need two profiles. Load both and let the route's audience decide. Do not load all five.

### Install modes

| Mode | Use when |
| --- | --- |
| `copy` (default) | Self-contained, committed copy of the rules |
| `clone` | The project vendors the library as a git clone |
| `link` | You edit the rules and want live changes; do not commit the symlink |

```shell
~/tools/laravel-agent-rules/bin/install.sh -t ~/code/my-app -p php/api --mode clone
```

### Manual install

```shell
cd ~/code/my-app
git submodule add https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Then add the entry point to the root `AGENTS.md`:

```markdown
Before any task, read `agent/php/api/AGENTS.md` and follow its read order.
Report changed files, commands run, tests run, and anything not verified.
```

For Claude Code, create `CLAUDE.md` with `@AGENTS.md`.

### Update the rules

| Mode | Update |
| --- | --- |
| `copy` | Re-run the installer from a fresh checkout |
| `clone` | `git -C agent pull --ff-only` |
| submodule | `git submodule update --remote agent` |
| `link` | `git -C ~/tools/laravel-agent-rules pull --ff-only` |

Do not edit an installed `agent/` directory in place. Change the upstream library, or fork it.

### OpenCode example

A project subagent, `.opencode/agents/laravel-api.md`:

```markdown
---
description: Laravel PHP API work with routes, FormRequests, Resources, and tests
mode: subagent
---

You are working on a Laravel PHP JSON API.

Read `agent/php/api/AGENTS.md` and follow its read order.
Do not modify files outside the task scope.
Report changed files, commands run, and anything not verified.
```

A project command, `.opencode/commands/laravel-task.md`:

```markdown
---
description: Implement or review a Laravel change with the project profile
agent: build
---

Use the profile at `agent/php/api/AGENTS.md` and follow its read order.

Task: $ARGUMENTS

Implement the smallest correct change, add tests, run the verification commands,
and report what was verified and what was not.
```

The guide has the equivalent setup for Claude Code, Codex CLI, and Pi.

---

## Repository layout

```text
agent/                      # install this directory at the root of a project
  AGENTS.md                 # router: profile selection and load order
  README.md                 # human guide
  README.fr.md              # French guide
  CLAUDE.md                 # maintenance notes for this repository
  LICENSE
  bin/
    install.sh              # install or update the rules in a project
    check.sh                # validate the matrix, headings, and paths
  docs/
    usage.md                # installation and per-agent guide
    usage.fr.md             # French version
  rules/
    core.md                 # working agreement, change discipline, DoD
    security.md             # authn/authz, input, secrets, webhooks, tenancy
    testing.md              # test strategy, fakes, matrices, contracts
    delivery.md             # build, deploy, migrations, observability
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
  go/ ...                   # same five profiles
  rust/ ...                 # same five profiles
```

---

## Design rules for these files

- Stack-neutral behavior goes in `rules/`.
- Architecture behavior goes in `rules/patterns/`.
- Syntax, commands, and layout go in `stacks/`.
- Profile files only select and summarize.
- Every rule must be actionable and testable.
- Prefer MUST and MUST NOT over vague guidance.
- Do not duplicate a rule in three places. Link instead.
- Keep security, data ownership, and verification non-negotiable.

---

## Maintenance

When the framework docs change:

1. Update the relevant `stacks/*.md` first. Commands and APIs change most often.
2. Update the pattern file if the architecture rule changed.
3. Update the profile `AGENTS.md` only if the summary or read order changed.
4. Check every relative link after moving a file.
5. Keep the root `AGENTS.md` matrix in sync.

When adding a new pattern:

1. Add `rules/patterns/<name>.md`.
2. Add one profile per stack under `<stack>/<name>/AGENTS.md`.
3. Add the row to the root matrix and this README.
4. Add the route to the selection table in `AGENTS.md`.

When adding a new stack:

1. Add `stacks/<stack>.md` with create, verify, build, layout, idioms, pitfalls, and source docs.
2. Add five profiles under `<stack>/`.
3. Update both matrices.

Validate before committing:

```shell
./bin/check.sh
```

---

## Verification checklist for these files

- [ ] Every profile links to existing files.
- [ ] Every profile states when to use and when not to use it.
- [ ] Every profile has a project map, must/must-not rules, workflow, verification, handoff, and references.
- [ ] Every stack document has correct create, dev, test, format, and build commands.
- [ ] Every pattern document covers happy path, failure path, security, testing, and anti-patterns.
- [ ] No profile contains another profile's full rule set.
- [ ] The root router covers combinations, not just single profiles.
- [ ] The README explains how to use the files with AGENTS.md, OpenCode agents, and OpenCode commands.
- [ ] The installer is idempotent and preserves existing `AGENTS.md` content.
- [ ] `bin/check.sh` passes.
- [ ] No em dashes or decorative text that makes copy-paste harder.

---

## Upstream documentation used

The rules were distilled from the official Laravel documentation. Those source documents are not bundled in this repository:

- Laravel PHP 13: installation, structure, routing, controllers, validation, Eloquent, migrations, authentication, authorization, queues, events, HTTP client, testing, deployment.
- Laravel for Go: same topics, plus Inertia.
- Laravel for Rust: same topics, plus Inertia.
- Inertia v3 for Laravel: protocol, pages, props, forms, partial reloads, and advanced behavior.

Source map:

| Topic | PHP | Go | Rust |
| --- | --- | --- | --- |
| Installation | `laravel/installation.md` | `go/installation.md` | `rust/installation.md` |
| Structure | `laravel/structure.md` | `go/structure.md` | `rust/structure.md` |
| Routing | `laravel/routing.md` | `go/routing.md` | `rust/routing.md` |
| Handlers/controllers | `laravel/controllers.md` | `go/handlers.md` | `rust/handlers.md` |
| Validation | `laravel/validation.md` | `go/validation.md` | `rust/validation.md` |
| Models | `laravel/eloquent.md` | `go/models.md` | `rust/models.md` |
| Migrations | `laravel/migrations.md` | `go/migrations.md` | `rust/migrations.md` |
| Auth | `laravel/authentication.md` | `go/authentication.md` | `rust/authentication.md` |
| Authorization | `laravel/authorization.md` | `go/authorization.md` | `rust/authorization.md` |
| Queues | `laravel/queues.md` | `go/queues.md` | `rust/queues.md` |
| Events | `laravel/events.md` | `go/events.md` | `rust/events.md` |
| HTTP client | `laravel/http-client.md` | `go/http-client.md` | `rust/http-client.md` |
| Testing | `laravel/testing.md` | `go/testing.md` | `rust/testing.md` |
| Deployment | `laravel/deployment.md` | `go/deployment.md` | `rust/deployment.md` |
| Inertia | `inertia-js/laravel-inertia/` | `go/inertia.md` | `rust/inertia.md` |

For Inertia itself, the shared protocol and client behavior live in:

- `inertia-js/laravel-inertia/core-concepts/`
- `inertia-js/laravel-inertia/the-basics/`
- `inertia-js/laravel-inertia/data-props/`
- `inertia-js/laravel-inertia/advanced/`

---

## License

MIT. See [LICENSE](LICENSE).
