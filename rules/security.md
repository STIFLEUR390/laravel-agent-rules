# Security Rules

**Load this file when** a change touches authentication, authorization, sessions, tokens, passwords, personal data, files, payments, admin features, webhooks, third-party integrations, or AI/MCP tools.

This file is stack-neutral. The stack documents map each rule to the framework API.

---

## 1. Default posture

- Deny by default.
- Authenticate first, authorize second, validate third, act last.
- Treat every request field as untrusted, including hidden fields, headers, cookies, and route parameters.
- Treat the browser as a rendering surface, never as a security boundary.
- Keep authorization decisions on the server, close to the data they protect.
- Prefer framework security features over custom cryptography or custom auth flows.

---

## 2. Authentication

### Sessions (browser applications)

- Use the framework's session authentication. Do not build a custom cookie format.
- Regenerate the session ID on login and privilege change.
- Invalidate the session on logout and on password change.
- Use secure, HTTP-only, same-site cookies in production.
- Set an idle and absolute session lifetime appropriate to the risk.
- Protect login, registration, password reset, and verification endpoints with rate limits.
- Require email verification when the product depends on verified identity.
- Support "log out other devices" for account-security changes.
- Do not reveal whether an email exists during login or password reset.

### Tokens (APIs and service-to-service)

- Issue opaque random tokens or signed short-lived credentials. Do not invent a token format.
- Store only a hash of a bearer token. A long random token may be hashed with SHA-256; passwords must use a password hash.
- Give tokens a name, scopes/abilities, expiry, and last-used metadata.
- Support revocation and rotation.
- Never put tokens in URLs, logs, analytics, or error messages.
- Never use a first-party SPA token where cookie-based SPA authentication is available.
- For service-to-service calls, prefer short-lived credentials, mTLS, or signed assertions over long-lived shared secrets.

### Passwords

- Use the framework's password hashing and verification.
- Never store, log, email, or return a plaintext password.
- Enforce a minimum length and check breached-password lists when available.
- Do not impose composition rules that encourage weak, reused passwords.
- Require the current password for sensitive account changes.

### Multi-factor authentication

- Treat MFA as a server-side state, not a UI flag.
- Store recovery codes hashed.
- Rate-limit MFA verification.
- Require re-authentication for high-risk actions.

---

## 3. Authorization

- Every state-changing action must have an explicit authorization check.
- Every read of another user's or tenant's data must be scoped by ownership or membership.
- Prefer policies/abilities over ad-hoc role checks scattered through controllers.
- Check authorization in the layer that owns the data, not only in the route.
- Re-check authorization in queued jobs, console commands, exports, and background workflows.
- Hidden UI is not authorization. A disabled button is not authorization.
- Do not trust a client-supplied `user_id`, `tenant_id`, `role`, `status`, `price`, `total`, or `owner_id`.
- Use a super-admin path sparingly and log every use.
- For impersonation, require an explicit reason, audit it, and make it read-only unless the product requires otherwise.

### Multi-tenancy

- Resolve the tenant from the authenticated identity, not from a request parameter alone.
- Apply a global tenant scope or equivalent mandatory filter to every tenant-owned query.
- Include the tenant in unique constraints.
- Test cross-tenant access explicitly: a user from tenant A must receive `404` or `403` for tenant B records.
- Do not share tenant data through caches, queues, logs, or file paths without a tenant key.

---

## 4. Input and output

### Input

- Validate on the server with the framework's validator or typed request object.
- Validate type, shape, length, range, format, and allowed values.
- Read only validated data. Never pass the whole request to a model, query, or shell.
- Normalize emails, URLs, slugs, and identifiers before use.
- Bound arrays and nested payloads to prevent memory exhaustion.
- Reject unknown fields where the contract is strict.
- For file uploads, validate size, MIME type, extension, and content. Store outside the web root or in object storage. Generate safe filenames. Never trust the client filename.
- For URLs fetched by the server, protect against SSRF: allowlist schemes/hosts, block private IP ranges, set timeouts, and do not follow redirects blindly.

### Output

- Escape by default in HTML, attributes, JavaScript, JSON, and URLs.
- Use raw HTML output only for trusted, sanitized markup.
- Set a Content Security Policy appropriate to the application.
- Set `X-Content-Type-Options: nosniff`, a frame policy, and a referrer policy.
- Do not expose stack traces, SQL, file paths, or internal identifiers in production errors.
- Return consistent not-found/forbidden responses so attackers cannot enumerate resources.

### CORS

- Allowlist origins. Do not use `*` with credentials.
- Limit methods and headers.
- Do not treat CORS as authentication. It is a browser policy, not an access control.

---

## 5. CSRF and state-changing requests

- Browser session routes need CSRF protection on every non-GET request.
- API routes authenticated by bearer token do not use CSRF, but must not also rely on ambient cookies.
- Webhook routes must not use CSRF; verify the provider's signature instead.
- Never disable CSRF globally to fix one endpoint. Exempt the specific route or move it to the correct route group.
- Use POST/PUT/PATCH/DELETE for state changes. Do not mutate state on GET.
- Use method spoofing only in HTML forms, with a CSRF token.

---

## 6. Webhooks and callbacks

- Verify the signature using the provider's documented algorithm and a constant-time comparison.
- Reject stale timestamps outside a small tolerance window.
- Protect against replay with an idempotency key or event ID store.
- Respond quickly with `2xx` after persisting the event, then process asynchronously.
- Make handlers idempotent. Providers retry.
- Return `4xx` for invalid signatures and malformed payloads; return `5xx` only when you want a retry.
- Store the raw body only if needed for audit, and protect it as sensitive data.
- Never trust the event type, amount, customer, or status without verifying the signature and, when needed, fetching the current state from the provider.

---

## 7. Secrets and configuration

- Keep secrets in environment variables or a secret manager.
- Never commit `.env`, keys, certificates, tokens, or production credentials.
- Never log secrets or include them in error reports.
- Rotate credentials after exposure.
- Use separate credentials per environment and per integration.
- Use the least-privileged credential available.
- Do not use production secrets in local development or tests.
- Do not expose secret values through debug pages, health checks, or admin screens.

---

## 8. Rate limiting and abuse

- Rate-limit authentication, registration, password reset, verification, search, export, and expensive writes.
- Key rate limits by the most specific stable identity available: user, token, IP, tenant, or API key.
- Return `429` with a retry hint.
- Protect expensive operations with quotas, pagination limits, and timeouts.
- Do not let an unauthenticated endpoint trigger unbounded database work or third-party calls.

---

## 9. Logging and privacy

- Log identifiers and outcomes, not full payloads.
- Redact passwords, tokens, cookies, authorization headers, and personal data.
- Do not log request bodies by default.
- Set a retention period and delete logs that are no longer needed.
- Keep audit logs for authentication, authorization changes, admin actions, impersonation, exports, and destructive operations.
- Make audit logs append-only and access-controlled.

---

## 10. AI and MCP tools

When exposing application capabilities to an AI agent or MCP client:

- Authenticate the client and authorize every tool call.
- Scope tools to the minimum data and actions needed.
- Validate tool arguments with the same rules as HTTP input.
- Require explicit confirmation for destructive, financial, or external side effects.
- Do not let a tool bypass policies, tenancy, or rate limits.
- Log tool calls with actor, arguments summary, and result status, without secrets.
- Treat model output as untrusted input.

---

## 11. Security review checklist

- [ ] Authentication is required where it should be.
- [ ] Authorization is checked on every object and action.
- [ ] Tenant boundaries are enforced and tested.
- [ ] All input is validated and only validated data is used.
- [ ] Output is escaped for its context.
- [ ] CSRF is correct for the route type.
- [ ] Webhooks verify signatures, timestamps, and replay.
- [ ] Secrets are not in code, logs, errors, or URLs.
- [ ] Rate limits protect abuse-prone endpoints.
- [ ] File uploads and server-side fetches are constrained.
- [ ] Errors do not leak internals.
- [ ] Security-relevant actions are audited.
- [ ] Tests cover allowed, denied, and cross-boundary cases.
