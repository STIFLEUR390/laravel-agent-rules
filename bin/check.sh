#!/usr/bin/env bash
# Validate the library: profile matrix, headings, and read-order paths.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
failures=0
checked=0

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  failures=$((failures + 1))
}

HEADINGS=(
  "Read order"
  "Project map"
  "Must"
  "Must not"
  "Workflow"
  "Verification"
  "Handoff"
  "References"
)

for stack in php go rust; do
  for pattern in monolith api inertia microservices interop; do
    file="$ROOT/$stack/$pattern/AGENTS.md"
    checked=$((checked + 1))

    if [[ ! -f "$file" ]]; then
      fail "missing profile $stack/$pattern/AGENTS.md"
      continue
    fi

    for heading in "${HEADINGS[@]}"; do
      if ! grep -qxF -- "## $heading" "$file"; then
        fail "$stack/$pattern/AGENTS.md is missing heading: ## $heading"
      fi
    done

    refs_file="$(mktemp)"
    awk '
      /^## Read order[[:space:]]*$/ { in_order = 1; next }
      /^## / { in_order = 0 }
      in_order { print }
    ' "$file" > "$refs_file"

    while IFS= read -r ref; do
      ref="${ref#"${ref%%[![:space:]]*}"}"
      ref="${ref%"${ref##*[![:space:]]}"}"
      [[ -n "$ref" ]] || continue
      [[ "$ref" == http* ]] && continue
      [[ "$ref" == *"<"* ]] && continue
      if [[ ! -f "$ROOT/$stack/$pattern/$ref" ]]; then
        fail "$stack/$pattern/AGENTS.md read order points to missing file: $ref"
      fi
    done < <(grep -oE '`[^`]+\.md`' "$refs_file" | tr -d '`')

    rm -f -- "$refs_file"
  done
done

if [[ ! -f "$ROOT/AGENTS.md" ]]; then
  fail "missing root AGENTS.md router"
fi

for rule in core security testing delivery; do
  [[ -f "$ROOT/rules/$rule.md" ]] || fail "missing rules/$rule.md"
done

for pattern in monolith api inertia microservices interop; do
  [[ -f "$ROOT/rules/patterns/$pattern.md" ]] || fail "missing rules/patterns/$pattern.md"
done

for stack in php-laravel go-laravel rust-laravel; do
  [[ -f "$ROOT/stacks/$stack.md" ]] || fail "missing stacks/$stack.md"
done

if ((failures > 0)); then
  printf '\n%d failure(s) across %d profiles.\n' "$failures" "$checked" >&2
  exit 1
fi

printf 'OK: %d profiles, %d rule files, %d stack files, all read-order paths resolve.\n' \
  "$checked" 4 3
