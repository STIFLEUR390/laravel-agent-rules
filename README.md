# Architecture Agent Library

A modular set of `AGENTS.md` profiles and supporting rules for Laravel-style applications in three stacks:

- Laravel PHP 13
- Laravel for Go (beta)
- Laravel for Rust (beta)

The library covers five application shapes:

1. Server-rendered monolith without Inertia.
2. JSON API backend.
3. Monolith with Inertia.
4. One service in a microservice system.
5. An application that communicates with other applications.

The source material is the documentation in this repository:

- `laravel/` for Laravel PHP 13
- `go/` for Laravel for Go
- `rust/` for Laravel for Rust
- `inertia-js/laravel-inertia/` for Inertia v3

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

## How to use it

### As repository instructions

Copy or symlink the relevant profile to the root of the application as `AGENTS.md`.

Example for a Laravel PHP API:

```shell
cp agent/php/api/AGENTS.md /path/to/app/AGENTS.md
```

The profile uses relative paths such as `../../rules/core.md`. If you copy only the profile, those links break.

Prefer one of these instead:

1. Keep the `agent/` directory in the repository and add a short root `AGENTS.md` that points to `agent/php/api/AGENTS.md`.
2. Copy the whole `agent/` tree and keep the relative structure.
3. Inline the referenced files if your agent tool cannot follow relative paths.

### As an OpenCode agent

OpenCode reads `AGENTS.md` as project instructions and supports Markdown agents under `.opencode/agents/`.

A minimal wrapper that points to a profile:

```markdown
---
description: Laravel PHP API conventions, contracts, auth, pagination, and tests
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: allow
  - action: shell
    resource: "php artisan test*"
    effect: allow
  - action: shell
    resource: "composer *"
    effect: ask
---

You are working on a Laravel PHP JSON API.

Read and follow, in order:

1. `agent/rules/core.md`
2. `agent/rules/patterns/api.md`
3. `agent/stacks/php-laravel.md`
4. `agent/rules/security.md`
5. `agent/rules/testing.md`

Do not modify files outside the task scope.
Report changed files, commands run, and anything not verified.
```

A primary coding agent:

```markdown
---
description: Laravel PHP monolith with Blade, no Inertia
mode: primary
---

Read `agent/php/monolith/AGENTS.md` and follow its read order.
```

A review-only agent:

```markdown
---
description: Reviews Laravel PHP changes for correctness, security, and regressions
mode: subagent
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
---

Review the current changes. Read `agent/php/api/AGENTS.md` and the rules it references.
List findings by severity with file and line references. Do not modify files.
```

### As an OpenCode command

Create `.opencode/commands/laravel-api.md`:

```markdown
---
description: Implement or review a Laravel API change
agent: build
---

Use the Laravel PHP API profile.

Read:
- `agent/php/api/AGENTS.md`
- `agent/rules/core.md`
- `agent/rules/patterns/api.md`
- `agent/stacks/php-laravel.md`
- `agent/rules/security.md`
- `agent/rules/testing.md`

Task: $ARGUMENTS

Implement the smallest correct change, add tests, run the verification commands,
and report what was verified and what was not.
```

### As a CLAUDE.md bridge

If your tool reads `CLAUDE.md` instead of `AGENTS.md`, make it import the router:

```markdown
@agent/AGENTS.md
```

Keep one source of truth.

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
- [ ] No em dashes or decorative text that makes copy-paste harder.

---

## Source document map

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
