# Working in this repository

This repository is a Markdown instruction library, not an application. It has no build step.

Read `AGENTS.md` first. It is the router that maps an application shape to a profile.

## Validate

```shell
./bin/check.sh
```

The check verifies the 3 x 5 profile matrix, the required headings in every profile, and the relative paths in each profile's read order.

## Test the installer

```shell
tmp="$(mktemp -d)"
./bin/install.sh --target "$tmp/app" --profile php/api
./bin/install.sh --target "$tmp/app" --profile php/inertia
cat "$tmp/app/AGENTS.md"
rm -rf "$tmp"
```

The second run must replace the managed block instead of appending a duplicate.

## Conventions

- `AGENTS.md` files are short entry points. Detailed rules live in `rules/` and `stacks/`.
- Keep every relative path valid from the file that uses it.
- Do not duplicate a rule in several files. Link to it.
- Plain Markdown, no em dashes, no decorative characters that break copy-paste.
- Every rule must be actionable and verifiable.
