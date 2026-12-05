# Core Rules

**Load this file first.** It applies to every profile in this library, regardless of language or architecture.

`AGENTS.md` files in this repository are intentionally short entry points. This file holds the working agreement that would otherwise be repeated in every one of them.

---

## 1. What this rule set is for

The profiles describe five application shapes:

1. Server-rendered monolith without Inertia.
2. JSON API backend.
3. Monolith with Inertia.
4. One service in a microservice system.
5. An application that communicates with other applications.

Each profile is combined with exactly one stack document:

- `stacks/php-laravel.md`
- `stacks/go-laravel.md`
- `stacks/rust-laravel.md`

Load order:

```text
AGENTS.md (profile entry point)
  -> rules/core.md                 (this file)
  -> rules/patterns/<profile>.md   (architecture rules)
  -> stacks/<stack>.md             (commands, layout, idioms)
  -> rules/security.md             (when touching auth, data, input, secrets)
  -> rules/testing.md              (when writing or changing tests)
  -> rules/delivery.md             (when changing build, deploy, schema, config)
```

If two documents disagree, the more specific document wins:

```text
explicit user request
  > repository conventions and existing code
  > profile AGENTS.md
  > pattern rules
  > stack rules
  > core rules
  > general framework knowledge
```

The user request never overrides a security or data-loss warning silently. Raise the conflict before acting.

---

## 2. Operating principles

### Do the smallest correct change

- Read the surrounding code before writing.
- Follow existing naming, folder, and test conventions even if you would choose differently.
- Do not mix a refactor with a feature unless the refactor is required for correctness.
- Do not reformat files you did not need to touch.
- Do not add dependencies for something the framework already provides.
- Do not invent framework APIs. Verify against the docs for the installed version.

### Prefer boring, explicit code

- Clear names over clever abstractions.
- One reason to change per class or function.
- Explicit data flow over hidden magic.
- Early returns over deep nesting.
- Errors handled where they can be handled meaningfully.
- Comments explain why, not what.

### Respect existing boundaries

- Controllers/handlers do HTTP work.
- Domain actions/services do business work.
- Models persist data.
- Views/components render.
- Jobs do background work.
- Events describe facts.
- Listeners react to facts.

If a change crosses a boundary, say why in the handoff.

### Work from evidence

- Use the framework's inspection tools (`route:list`, test client, logs, schema) instead of guessing.
- Reproduce a bug with a failing test before fixing it when practical.
- Read the installed package version and its docs before using an API you are unsure about.
- Never claim something works without running the relevant check, or state clearly that it was not run.

---

## 3. Task protocol

For every non-trivial task, follow this sequence:

1. **Classify the application.** Identify the profile and stack from the repository, not from assumptions.
2. **Read the relevant docs.** Load the profile, pattern, stack, and any concerned cross-cutting rules.
3. **Map the change.** List the files you expect to touch and the data that flows through them.
4. **Implement in small slices.** Keep the application runnable after each slice.
5. **Verify.** Run the stack's test, format, and static checks. Add a regression test for bugs.
6. **Report.** State what changed, what was verified, what was not verified, and what remains risky.

For a small change, steps 1 to 6 can be seconds. Do not skip verification because the change is small.

---

## 4. Change discipline

### Before adding a file

- Search for an existing class, component, action, job, or test that already covers the need.
- Put the file where the stack document says it belongs.
- If you must create a new top-level folder, explain why in the handoff.

### Before changing a public surface

A public surface includes routes, JSON fields, event names, webhook payloads, CLI commands, config keys, environment variables, and database columns consumed by others.

- Prefer additive changes.
- Keep old fields/endpoints working during a deprecation window.
- Version breaking API changes.
- Never rename an event or column without a migration and a compatibility plan.
- Never change a webhook payload silently.

### Before changing the database

- Never edit an applied migration.
- Add a new migration.
- Make migrations safe for rolling deploys: add nullable columns or defaults first, backfill, then enforce.
- Do not drop or rename columns in the same deploy that stops using them.
- Test migrations against a database with existing data when the change is non-trivial.

### Before changing configuration

- Add new keys to the example environment file.
- Read config through the framework's config layer, not directly from the process environment in application code.
- Keep safe defaults for local development.
- Document production-only requirements.

### Before adding a dependency

- Check whether the framework or an existing dependency already solves it.
- Check maintenance status, license, and security posture.
- Prefer a small, focused package over a large meta-framework.
- Update the lock file and run the full verification suite.

---

## 5. Security and data safety

Read `rules/security.md` before touching any of these:

- Authentication, sessions, tokens, passwords, MFA.
- Authorization, roles, ownership, tenancy.
- Payment, billing, invoices, refunds.
- Personal data, exports, deletion, retention.
- File uploads, downloads, signed URLs.
- Webhooks, callbacks, third-party integrations.
- Admin panels and impersonation.
- AI tools or MCP tools that can read or mutate data.

Hard stops:

- Never commit secrets, private keys, tokens, or production data.
- Never log passwords, tokens, authorization headers, or full personal records.
- Never run destructive database or filesystem commands on shared or production data.
- Never send mass email, push notifications, or external side effects from a test.
- Never disable CSRF, authorization, signature verification, or rate limits to make a test pass.
- Never trust a client-supplied role, tenant, owner, price, total, or status.

If a request requires one of these, stop and ask for explicit confirmation.

---

## 6. Testing and verification

Read `rules/testing.md` for the full strategy. The minimum bar:

- Every bug fix gets a regression test.
- Every new behavior gets at least one happy-path test and one failure-path test.
- Authorization changes get guest, allowed, and denied cases.
- Validation changes get missing, invalid, and boundary cases.
- Database changes get a migration test or a feature test that exercises the new schema.
- External services are faked in tests.
- The full relevant suite passes before handoff.

Do not report "tests pass" if you did not run them. Do not report "should work" as if it were verified.

---

## 7. Delivery and operations

Read `rules/delivery.md` before changing build, deploy, schema, queue, cache, or observability.

Minimum expectations:

- The application boots with the production configuration shape.
- Health and readiness endpoints remain meaningful.
- Queue workers and schedulers are updated when new jobs or scheduled tasks are added.
- Logs are structured enough to debug a request across boundaries.
- A failed deploy has a rollback path.
- Migrations are forward-only and safe for the deploy strategy.

---

## 8. Definition of done

A change is done when all of these are true:

- [ ] It matches the selected profile and stack.
- [ ] The smallest correct diff was made.
- [ ] New behavior is covered by tests.
- [ ] Security, authorization, and tenancy were considered.
- [ ] Validation and error paths are handled.
- [ ] The relevant formatter, linter, and test suite were run.
- [ ] No secrets, debug output, or temporary code remain.
- [ ] Documentation, config examples, and migration notes are updated when needed.
- [ ] The handoff states what was verified and what was not.

---

## 9. Handoff format

Use this structure in the final message:

```text
Changed:
- <file or area>: <what and why>

Verified:
- <command>: <result>

Not verified / risks:
- <what could not be checked, and why>

Follow-ups:
- <optional next steps>
```

Keep it short. Do not paste full diffs unless asked.

---

## 10. Universal anti-patterns

- Copying a tutorial from a different stack or architecture.
- Adding an abstraction before the second use case exists.
- Hiding a failure instead of surfacing it.
- Catching broad exceptions and returning success.
- Using production data in tests.
- Making a route public because authorization was inconvenient.
- Treating the frontend as a security boundary.
- Assuming the database is shared between services.
- Retrying non-idempotent requests blindly.
- Adding logs that contain secrets or personal data.
- Declaring completion without running the checks.
