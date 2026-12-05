# Using the rules in a Laravel project

This library does not run code. It gives an AI coding agent one small entry point (`AGENTS.md`) that selects an architecture profile, and that profile lists the rules to read.

This guide wires the library into a new or existing Laravel project and into the agent CLIs that read `AGENTS.md`: Claude Code, Codex CLI, OpenCode, and Pi.

---

## 1. What the installation looks like

```text
my-app/
  AGENTS.md              # managed block, points to one profile
  CLAUDE.md              # @AGENTS.md, created only if missing
  agent/
    AGENTS.md            # router for the library
    php|go|rust/...      # the 15 profiles
    rules/               # cross-cutting and pattern rules
    stacks/              # language-specific commands and layout
    bin/install.sh       # re-run inside the project to switch profiles
    bin/check.sh         # validates the library
```

The agent reads the root `AGENTS.md` first. That file sends it to one profile, the profile sends it to the rule files, and only those files load. Nothing else is in context until the task needs it.

```text
my-app/AGENTS.md
  -> agent/<stack>/<pattern>/AGENTS.md
       -> agent/rules/core.md
       -> agent/rules/patterns/<pattern>.md
       -> agent/stacks/<stack>-laravel.md
       -> agent/rules/security.md, testing.md, delivery.md (when relevant)
```

---

## 2. Pick the profile

| The application is... | Profile |
| --- | --- |
| Blade or Livewire, server-rendered, no Inertia | `<stack>/monolith` |
| JSON only, consumed by a SPA, mobile app, CLI, or service | `<stack>/api` |
| Inertia + React, Vue, or Svelte | `<stack>/inertia` |
| One service in a larger system, owns its data | `<stack>/microservices` |
| Calls other apps or receives webhooks | `<stack>/interop` |

`<stack>` is `php`, `go`, or `rust`.

Detect the shape of an existing PHP application:

```shell
grep -E '"(inertiajs/inertia-laravel|laravel/sanctum|livewire/livewire)"' composer.json
ls routes/web.php routes/api.php resources/views resources/js 2>/dev/null
```

- `inertiajs/inertia-laravel` plus `resources/js/app.*` means `inertia`.
- `routes/api.php` with machine clients means `api`.
- Blade or Livewire pages mean `monolith`.
- Several deployables with their own databases mean `microservices`.

A project can need two profiles. Load both and let the route's audience decide: browser session routes use monolith or Inertia, machine routes use API, inbound webhooks use interop.

Do not load all five profiles. It adds noise and conflicting guidance.

---

## 3. Install

### Requirements

- bash 4 or later, `cp`, `git`, `awk`
- Linux, macOS, or WSL on Windows
- A Laravel, Laravel for Go, or Laravel for Rust project directory

### Fast path

Clone the library once, then install a profile into a project:

```shell
git clone https://github.com/STIFLEUR390/laravel-agent-rules.git ~/tools/laravel-agent-rules
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/my-app --profile php/api
```

From inside the project:

```shell
cd ~/code/my-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/api
```

The installer:

1. copies the library to `my-app/agent/`,
2. creates `my-app/AGENTS.md`, or appends a managed block if the file already exists,
3. creates `my-app/CLAUDE.md` containing `@AGENTS.md` if that file does not exist.

Everything between the `laravel-agent-rules:start` and `laravel-agent-rules:end` markers is owned by the installer. Notes above and below the block are preserved.

### Modes

| Mode | Command | Use when |
| --- | --- | --- |
| `copy` | `--mode copy` (default) | You want a self-contained, committed copy |
| `clone` | `--mode clone` | The project should vendor the library as a plain clone |
| `link` | `--mode link` | You develop the rules and want live changes; do not commit the symlink |

Clone mode:

```shell
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/my-app --profile php/api --mode clone
```

Link mode:

```shell
~/tools/laravel-agent-rules/bin/install.sh --target ~/code/my-app --profile php/api --mode link
```

### Without the installer

Git submodule:

```shell
cd ~/code/my-app
git submodule add https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Plain clone:

```shell
cd ~/code/my-app
git clone --depth 1 https://github.com/STIFLEUR390/laravel-agent-rules.git agent
```

Then add the entry point to the root `AGENTS.md` yourself:

```markdown
Before any task, read `agent/php/api/AGENTS.md` and follow its read order.
Report changed files, commands run, tests run, and anything not verified.
```

And for Claude Code, create `CLAUDE.md` with:

```markdown
@AGENTS.md
```

### Switch profile later

From inside the project:

```shell
./agent/bin/install.sh --target . --profile php/inertia
```

This rewrites the managed block and leaves the rest of `AGENTS.md` alone.

### Update the rules

| Mode | Update |
| --- | --- |
| `copy` | Re-run the installer from a fresh checkout with the same profile |
| `clone` | `git -C agent pull --ff-only` |
| submodule | `git submodule update --remote agent` |
| `link` | `git -C ~/tools/laravel-agent-rules pull --ff-only` |

Do not edit files inside an installed `agent/` directory. Change the upstream library, or fork it.

---

## 4. New Laravel project

### PHP

```shell
laravel new my-app
cd my-app
```

Choose the starter kit that matches the profile:

| Starter kit | Profile |
| --- | --- |
| React, Vue, or Svelte | `php/inertia` |
| Livewire | `php/monolith` |
| None | `php/api` or `php/monolith` |

Then install and commit:

```shell
~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/inertia
git add agent AGENTS.md CLAUDE.md
git commit -m "chore: add Laravel agent rules"
```

### Laravel for Go

```shell
laravel new my-app --go
cd my-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile go/inertia
```

### Laravel for Rust

```shell
laravel new my-app --rust
cd my-app
~/tools/laravel-agent-rules/bin/install.sh --target . --profile rust/inertia
```

### First prompt

Open the agent in the project directory and send:

```text
Read agent/php/inertia/AGENTS.md and follow its read order.
Before changing code, list the profile and rule files you loaded, and the commands you will run to verify the change.
```

The answer should name the profile, `rules/core.md`, the pattern file, and the stack file. If it does not, see section 8.

---

## 5. Existing Laravel project

1. Detect the shape with the commands in section 2.
2. Check what already exists:

   ```shell
   ls AGENTS.md CLAUDE.md .cursor/rules .claude .opencode .pi 2>/dev/null
   ```

3. Install:

   ```shell
   ~/tools/laravel-agent-rules/bin/install.sh --target . --profile php/api
   ```

4. Read the resulting root `AGENTS.md`. The installer appends to existing content and preserves it.
5. Commit the rules separately from your feature work:

   ```shell
   git add agent AGENTS.md CLAUDE.md
   git commit -m "chore: add Laravel agent rules"
   ```

Notes for existing repositories:

- If `CLAUDE.md` already exists, the installer does not modify it. Add `@AGENTS.md` near the top so Claude Code imports the root instructions.
- If another tool already uses `AGENTS.md`, keep both sets of instructions. The managed block is short and sits after your own content.
- If the project has generated or vendor directories, the rules already tell the agent to stay in scope. Add a short note to your own content if the project has additional protected paths.

---

## 6. Per-agent setup

### Claude Code

Claude Code reads `CLAUDE.md`. The installer creates this bridge when the file is missing:

```markdown
@AGENTS.md
```

Claude Code also reads `~/.claude/CLAUDE.md` for user-level instructions. Keep project architecture rules in the project, not in the global file.

A project subagent keeps API work in a tighter context. Create `.claude/agents/laravel-api.md`:

```markdown
---
name: laravel-api
description: Laravel PHP API work: routes, FormRequests, API Resources, Sanctum, and Pest tests. Use for JSON endpoints and contracts.
tools: Read, Grep, Glob, Edit, Bash
model: inherit
---

Read `agent/php/api/AGENTS.md` first and follow its read order.
Do not edit files outside the requested endpoint, its tests, and the routes it needs.
Report changed files, commands run, and anything not verified.
```

Manage subagents with `/agents`, or ask for it directly:

```text
Use the laravel-api subagent to add the invoice index endpoint.
```

If your Claude Code version reads `AGENTS.md` directly, the `CLAUDE.md` bridge is still harmless.

### Codex CLI

Codex builds an instruction chain at startup:

1. `~/.codex/AGENTS.override.md`, or `~/.codex/AGENTS.md` if no override exists,
2. `AGENTS.override.md` or `AGENTS.md` from the project root down to the current directory.

The root `AGENTS.md` created by the installer is enough. Nested files such as `agent/php/api/AGENTS.md` are not auto-loaded, which is intentional: the profile is read when the root file tells the agent to read it.

Codex caps the combined instruction files at 32 KiB (`project_doc_max_bytes`). The root file is a few hundred bytes, so the cap is not a concern unless you add a lot of your own content.

```shell
cd ~/code/my-app
codex
# or non-interactive
codex exec "Read agent/php/api/AGENTS.md, then list the rules you will follow for this task."
# or a review
codex review
```

Use `~/.codex/AGENTS.md` for machine-wide preferences and keep project architecture rules in the project file.

### OpenCode

OpenCode reads `AGENTS.md` from the global config directory and from the project. In a directory without `AGENTS.md`, it falls back to `CLAUDE.md`. Do not maintain both: the project `AGENTS.md` wins.

Project subagent, `.opencode/agents/laravel-api.md`:

```markdown
---
description: Laravel PHP API work with routes, FormRequests, Resources, and tests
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

Read `agent/php/api/AGENTS.md` and follow its read order.
Do not modify files outside the task scope.
Report changed files, commands run, and anything not verified.
```

Project command, `.opencode/commands/laravel-task.md`:

```markdown
---
description: Implement or review a Laravel change with the project profile
agent: build
---

Use the profile at `agent/php/api/AGENTS.md` and follow its read order.

Task: $ARGUMENTS

Implement the smallest correct change, add or update tests, run the verification commands,
and report what was verified and what was not.
```

Run it as `/laravel-task add pagination to the invoices endpoint`.

To add extra instruction files instead, use the `instructions` array in `opencode.json` or `opencode.jsonc`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": ["agent/rules/core.md"]
}
```

Prefer the profile entry point. Listing rule files directly skips the profile's selection logic.

### Pi

Pi (pi.dev) loads context files named `AGENTS.md` or `CLAUDE.md` from the working directory and its parents, plus the agent directory (`~/.pi/agent/AGENTS.md`). No extra project file is needed.

```shell
cd ~/code/my-app
pi
# or one-shot
pi -p "Read agent/php/monolith/AGENTS.md and summarize the rules before any change."
```

Pi also supports project configuration in `.pi/` and reusable skills in `.pi/skills/`. Use a skill when the same workflow repeats, for example a release checklist. Keep architecture rules in `agent/`; do not copy them into a skill.

Do not run Pi with `--no-context-files` unless you intentionally want to ignore `AGENTS.md`.

---

## 7. Prompt recipes

Verification prompt, run once after installation:

```text
List the instruction files you loaded for this session and the read order you will follow.
Do not change any file yet.
```

Feature prompt:

```text
Implement <feature> in this Laravel application.
Follow agent/php/api/AGENTS.md and the rules it references.
Add or update tests for the change.
Run the verification commands from the profile.
Report changed files, commands run, test results, and anything not verified.
```

Review prompt:

```text
Review the current diff against agent/php/api/AGENTS.md and the rules it references.
Report findings by severity with file and line references.
Do not modify files.
```

---

## 8. Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Agent cannot find the profile | Only one profile file was copied | Reinstall the whole `agent/` tree |
| Claude Code ignores everything | No `CLAUDE.md`, or it does not import the root file | Add `@AGENTS.md` to `CLAUDE.md` |
| Codex ignores the rules | Codex was started outside the project root | Start it in the project, or add `AGENTS.md` at the parent that owns the repository |
| Codex truncates instructions | Combined files exceed 32 KiB | Trim your own root instructions or raise `project_doc_max_bytes` |
| OpenCode loads the wrong file | A `CLAUDE.md` exists without `AGENTS.md` | Add the project `AGENTS.md`; it takes precedence |
| Pi ignores the rules | `--no-context-files` is set | Remove the flag |
| Rules contradict each other | Two profiles were pasted into the same file | Keep one profile entry point, or split the entry points by directory |
| Relative links break | A profile was copied alone | Keep the library structure intact |

Monorepos: place an `AGENTS.md` at each application root and install the matching profile there. Do not put one profile at the monorepo root and expect it to fit every app.

---

## 9. Continuous integration

The library ships its own validator. Run it after updating the rules:

```shell
./agent/bin/check.sh
```

GitHub Actions example:

```yaml
name: agent-rules

on:
  push:
  pull_request:

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - run: ./agent/bin/check.sh
```

---

## 10. What not to do

- Do not load every profile. One profile per application, plus a second only for a second audience.
- Do not paste rule text into `AGENTS.md`. Keep the entry point short and let the agent read the referenced files.
- Do not edit an installed copy in place. Fix the upstream library or fork it.
- Do not commit a `link` mode symlink to a shared repository.
- Do not treat these files as a substitute for the framework documentation. They point to the exact docs to read.
