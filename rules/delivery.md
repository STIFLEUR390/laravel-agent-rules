# Delivery Rules

**Load this file when** changing the build, deployment, environment configuration, database schema, queues, schedulers, caching, health checks, or observability.

The application is not the code alone. It is the code, its configuration, its workers, its migrations, and its operational visibility.

---

## 1. Environments

- Keep local, test, staging, and production separate.
- Use separate credentials and data stores per environment.
- Never copy production data into a lower environment without anonymization.
- Make production configuration explicit in the environment, not in committed files.
- Keep `.env.example` (or equivalent) complete enough to boot a new environment.
- Fail fast at boot if a required secret or setting is missing.

---

## 2. Build artifacts

### PHP

- Install production dependencies with `composer install --no-dev --optimize-autoloader`.
- Build frontend assets with `npm ci && npm run build`.
- Cache config, routes, events, and views in production.
- Point the web server at `public/`, never the project root.
- Keep `storage/` and `bootstrap/cache/` writable by the runtime user.

### Go

- Build the frontend, then the binary: `npm run build && go build -o app .`.
- Cross-compile for the server when needed (`GOOS`, `GOARCH`).
- Ship the binary with `public/`, `storage/`, and `bootstrap/ssr/` when SSR is enabled.
- Start the binary from the application directory, or set `APP_BASE_PATH`.
- Build with `npm run build:ssr` and set `INERTIA_SSR=true` when SSR is enabled.

### Rust

- Build in release mode: `cargo build --release`.
- Ship the binary with `public/`, `resources/views/`, `storage/`, and `bootstrap/ssr/` when SSR is enabled.
- Start the binary from the application directory, or set `APP_BASE_PATH`.
- Build with `npm run build:ssr` and set `INERTIA_SSR=true` when SSR is enabled.

### All stacks

- Build once, deploy the same artifact to every instance.
- Do not build on production servers.
- Record the version/commit in the artifact or environment.
- Keep the build reproducible from the lock file.

---

## 3. Database migrations

- Migrations are forward-only. Never edit an applied migration.
- Prefer additive, backward-compatible changes.
- Use the expand/contract pattern for renames and removals:
  1. Add the new column/table.
  2. Write to both, backfill.
  3. Read from the new one.
  4. Stop writing to the old one.
  5. Remove the old one in a later release.
- Add nullable columns or safe defaults before backfilling large tables.
- Backfill in batches, not one large transaction.
- Add indexes concurrently where the database supports it.
- Do not run long locks during peak traffic.
- Test migrations against a production-like dataset when the change is risky.
- Have a rollback plan for data migrations. Schema rollback alone may lose data.

---

## 4. Deploy order

A safe default:

1. Back up or snapshot when the change is destructive.
2. Run additive migrations.
3. Deploy the new application version.
4. Run backfills or one-off commands.
5. Enable the new feature flag.
6. Verify health, errors, latency, and queue depth.
7. Remove old code paths in a later release.

Never deploy code that requires a column before the column exists. Never drop a column still used by the running version.

---

## 5. Health and readiness

- Keep a liveness endpoint that reports whether the process is alive.
- Keep a readiness endpoint that checks critical dependencies: database, cache, queue, and required downstream services.
- Keep health checks fast, read-only, and unauthenticated only when necessary.
- Do not put secrets or internal topology in health responses.
- Return `503` when the application cannot serve traffic.
- Ensure the load balancer removes unhealthy instances before shutdown.

---

## 6. Queues and schedulers

- A feature is not deployed until its workers are deployed.
- Add new queues to the worker configuration and the deployment manifest.
- Give each queue an explicit concurrency and timeout.
- Make jobs idempotent and safe to retry.
- Use unique jobs or locks when duplicate execution is harmful.
- Set retry and backoff policies deliberately.
- Send exhausted jobs to a failed-job store and alert on growth.
- Deploy schedule changes with the code; do not rely on a manually edited crontab.
- Ensure only one scheduler instance runs, or use a distributed lock.

---

## 7. Caching

- Use a shared cache (Redis or equivalent) in multi-instance deployments.
- Namespace keys by application, environment, and tenant where relevant.
- Set TTLs deliberately; do not cache forever by accident.
- Invalidate on write, or use versioned keys.
- Do not cache authorization decisions longer than the underlying permission can safely be stale.
- Warm critical caches after deploy when a cold cache would overwhelm the database.
- Treat cache misses as normal, not as errors.

---

## 8. Sessions and cookies

- Use a shared session store when running more than one instance.
- Set secure, HTTP-only, same-site cookies in production.
- Set an appropriate session lifetime.
- Regenerate sessions on login.
- Do not store large or sensitive payloads in cookies.
- Ensure logout works across instances.

---

## 9. Observability

### Logs

- Log structured key/value data, not free-form paragraphs.
- Include timestamp, level, environment, service, request/correlation ID, actor ID, route or job name, and outcome.
- Do not log secrets, tokens, passwords, authorization headers, or full personal records.
- Use one line per event.
- Send logs to a central store with retention.

### Metrics

Track at minimum:

- Request rate, error rate, and latency (p50, p95, p99).
- Queue depth, job failures, and job latency.
- Database connection usage and slow queries.
- Cache hit rate.
- External dependency latency and error rate.
- Business-critical counters (signups, orders, payments) where relevant.

### Traces

- Propagate a correlation ID or trace ID across HTTP calls, jobs, and events.
- Include the ID in logs and error reports.
- Sample deliberately in high-volume systems.
- Do not put personal data in span names or attributes.

### Alerts

- Alert on symptoms users feel: error rate, latency, queue backlog, failed payments, failed webhooks.
- Every alert needs an owner and a runbook.
- Avoid alerts that fire on a single transient error.
- Test the alerting path.

---

## 10. Rollback

- Every deploy must have a rollback path.
- Prefer deploying the previous artifact over reverting migrations.
- Keep backward compatibility for at least one release when the schema changes.
- Know which migrations are reversible and which are not.
- Document data rollback steps separately.
- Practice a rollback in staging for high-risk changes.
- After rollback, verify health, queues, and data integrity.

---

## 11. Feature flags

- Use flags for risky or long-running rollouts.
- Default to off in production until verified.
- Keep flag evaluation cheap and available when dependencies are down.
- Remove flags after rollout; stale flags are debt.
- Do not use flags as a substitute for authorization.
- Log flag changes and who made them.

---

## 12. Runbooks

For each critical integration or background process, document:

- What it does and why it matters.
- How to tell it is healthy.
- Common failure modes.
- How to retry, replay, pause, or drain it.
- How to roll back.
- Who owns it.

---

## 13. Deployment checklist

- [ ] Build is reproducible from the lock file.
- [ ] Frontend assets are built and versioned.
- [ ] Production config and secrets are present.
- [ ] `APP_DEBUG` is false and error pages do not leak internals.
- [ ] Migrations are additive and safe for the current version.
- [ ] Queue workers and schedulers are updated.
- [ ] Cache and session stores are shared where needed.
- [ ] Health and readiness endpoints are meaningful.
- [ ] Logs, metrics, and traces include correlation IDs.
- [ ] Alerts and runbooks exist for new failure modes.
- [ ] Rollback path is known.
- [ ] Post-deploy smoke test is defined.
