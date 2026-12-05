#!/usr/bin/env bash
# Install or update the Laravel Agent Rules library in a Laravel project.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
LIB_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"

DEFAULT_REPO="${LARAVEL_AGENT_RULES_REPO:-https://github.com/STIFLEUR390/laravel-agent-rules.git}"

BUNDLED=(AGENTS.md README.md README.fr.md LICENSE rules stacks php go rust bin docs)
PROFILES=(
  php/monolith php/api php/inertia php/microservices php/interop
  go/monolith go/api go/inertia go/microservices go/interop
  rust/monolith rust/api rust/inertia rust/microservices rust/interop
)

info() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Install the Laravel Agent Rules library in a Laravel project.

Usage:
  bin/install.sh --target DIR --profile STACK/PATTERN [options]

Required:
  -t, --target DIR     Project directory (created if missing)
  -p, --profile P      php/monolith, php/api, php/inertia,
                       php/microservices, php/interop,
                       go/monolith, go/api, go/inertia,
                       go/microservices, go/interop,
                       rust/monolith, rust/api, rust/inertia,
                       rust/microservices, rust/interop

Options:
  -m, --mode MODE      copy (default) copy the library to DIR/agent
                       link           symlink DIR/agent to this checkout
                       clone          git clone the public repo to DIR/agent
  -r, --repo URL       Repository used by --mode clone
                       (default: $LARAVEL_AGENT_RULES_REPO or the public repo)
  -f, --force          Replace DIR/agent even if it is not a managed copy
      --no-root        Do not create or update DIR/AGENTS.md
      --no-claude      Do not create DIR/CLAUDE.md
  -n, --dry-run        Print the plan without writing anything
  -h, --help           Show this help

Examples:
  bin/install.sh -t ../my-app -p php/api
  bin/install.sh -t ../my-app -p php/inertia --mode clone
  bin/install.sh -t ../my-app -p php/api --force

Re-run from inside a project with agent/bin/install.sh to switch profiles.
That refreshes DIR/AGENTS.md without copying the library onto itself.
EOF
}

target=""
profile=""
mode="copy"
repo="$DEFAULT_REPO"
force=0
no_root=0
no_claude=0
dry=0

while (($#)); do
  case "$1" in
    -t|--target)  target="${2:-}"; shift 2 ;;
    -p|--profile) profile="${2:-}"; shift 2 ;;
    -m|--mode)    mode="${2:-}"; shift 2 ;;
    -r|--repo)    repo="${2:-}"; shift 2 ;;
    -f|--force)   force=1; shift ;;
    --no-root)    no_root=1; shift ;;
    --no-claude)  no_claude=1; shift ;;
    -n|--dry-run) dry=1; shift ;;
    -h|--help)    usage; exit 0 ;;
    *)            die "unknown argument: $1 (try --help)" ;;
  esac
done

[[ -n "$target" ]] || die "missing --target (try --help)"
[[ -n "$profile" ]] || die "missing --profile (try --help)"

case "$mode" in
  copy|link|clone) ;;
  *) die "invalid --mode '$mode' (copy, link, or clone)" ;;
esac

valid_profile=0
for p in "${PROFILES[@]}"; do
  if [[ "$p" == "$profile" ]]; then valid_profile=1; break; fi
done
((valid_profile)) || die "invalid --profile '$profile' (try --help)"

if [[ "$mode" == "clone" && ! "$repo" =~ ^(https://|git@|ssh://) ]]; then
  die "--repo must be a git URL"
fi

install_dir="$target/agent"

if ((dry)); then
  info "dry run"
  info "  library: $LIB_ROOT"
  info "  target:  $target"
  info "  profile: $profile"
  info "  mode:    $mode"
  info "  install: $install_dir"
  if [[ "$mode" == "clone" ]]; then info "  repo:    $repo"; fi
  if ((!no_root)); then info "  updates: $target/AGENTS.md"; fi
  if ((!no_claude)); then info "  claude:  $target/CLAUDE.md (created only if missing)"; fi
  exit 0
fi

mkdir -p -- "$target"
target="$(cd -- "$target" && pwd -P)"
install_dir="$target/agent"
resolved_install="$(realpath -m -- "$install_dir" 2>/dev/null || printf '%s' "$install_dir")"
resolved_lib="$(realpath -m -- "$LIB_ROOT" 2>/dev/null || printf '%s' "$LIB_ROOT")"

if [[ ! -e "$target/artisan" && ! -e "$target/composer.json" && ! -e "$target/go.mod" && ! -e "$target/Cargo.toml" ]]; then
  warn "no artisan, composer.json, go.mod, or Cargo.toml in $target; installing anyway"
fi

case "$mode" in
  copy)
    if [[ "$resolved_install" == "$resolved_lib" ]]; then
      info "library already present at $install_dir; updating project instructions only"
    else
      if [[ -e "$install_dir" || -L "$install_dir" ]]; then
        if [[ -L "$install_dir" ]]; then
          die "$install_dir is a symlink; remove it before using --mode copy"
        fi
        if [[ ! -f "$install_dir/AGENTS.md" || ! -f "$install_dir/rules/core.md" ]]; then
          ((force)) || die "$install_dir exists and is not a managed copy; rerun with --force"
        fi
      fi
      rm -rf -- "$install_dir"
      mkdir -p -- "$install_dir"
      for item in "${BUNDLED[@]}"; do
        [[ -e "$LIB_ROOT/$item" ]] || continue
        cp -R -- "$LIB_ROOT/$item" "$install_dir/"
      done
      info "copied library to $install_dir"
    fi
    ;;
  link)
    if [[ -L "$install_dir" ]]; then
      current="$(readlink -f -- "$install_dir" 2>/dev/null || true)"
      if [[ "$current" != "$LIB_ROOT" ]]; then
        ((force)) || die "$install_dir points to $current, not $LIB_ROOT; rerun with --force"
        rm -f -- "$install_dir"
        ln -s -- "$LIB_ROOT" "$install_dir"
      fi
    elif [[ -e "$install_dir" ]]; then
      ((force)) || die "$install_dir exists; rerun with --force to replace it with a symlink"
      rm -rf -- "$install_dir"
      ln -s -- "$LIB_ROOT" "$install_dir"
    else
      ln -s -- "$LIB_ROOT" "$install_dir"
    fi
    info "linked $install_dir -> $LIB_ROOT"
    warn "a symlink is machine-specific; do not commit it. Use --mode copy or clone for shared repositories."
    ;;
  clone)
    if [[ -d "$install_dir/.git" ]]; then
      git -C "$install_dir" pull --ff-only
      info "updated $install_dir"
    else
      if [[ -e "$install_dir" || -L "$install_dir" ]]; then
        ((force)) || die "$install_dir exists; rerun with --force to replace it"
        rm -rf -- "$install_dir"
      fi
      git clone --depth 1 -- "$repo" "$install_dir"
      info "cloned $repo to $install_dir"
    fi
    ;;
esac

block_file="$(mktemp)"
trap 'rm -f -- "$block_file"' EXIT

render_block() {
  cat <<EOF
<!-- laravel-agent-rules:start -->
## Laravel agent rules

This project uses the Laravel Agent Rules library in \`agent/\`.

Before any task, read \`agent/$profile/AGENTS.md\` and follow its read order.
Load only the files it references; do not load every profile.

Report changed files, commands run, tests run, and anything not verified.
<!-- laravel-agent-rules:end -->
EOF
}

merge_block() {
  local file="$1"
  local begin='<!-- laravel-agent-rules:start -->'
  local end='<!-- laravel-agent-rules:end -->'

  if [[ ! -f "$file" ]]; then
    cp -- "$block_file" "$file"
    info "created $file"
    return
  fi

  if grep -qF -- "$begin" "$file"; then
    if ! grep -qF -- "$end" "$file"; then
      die "$file has a start marker but no end marker; fix it by hand"
    fi
    awk -v blockfile="$block_file" -v begin="$begin" -v end="$end" '
      $0 == begin {
        while ((getline line < blockfile) > 0) print line
        skip = 1
        next
      }
      $0 == end { skip = 0; next }
      skip != 1 { print }
    ' "$file" > "$file.laravel-agent-rules.tmp"
    mv -- "$file.laravel-agent-rules.tmp" "$file"
    info "updated $file"
  else
    if [[ -s "$file" ]]; then printf '\n' >> "$file"; fi
    cat -- "$block_file" >> "$file"
    info "appended the rules block to $file"
  fi
}

render_block > "$block_file"

if ((!no_root)); then
  merge_block "$target/AGENTS.md"
fi

if ((!no_claude)); then
  if [[ ! -e "$target/CLAUDE.md" ]]; then
    printf '%s\n' '@AGENTS.md' > "$target/CLAUDE.md"
    info "created $target/CLAUDE.md (imports AGENTS.md for Claude Code)"
  elif ! grep -qxF -- '@AGENTS.md' "$target/CLAUDE.md"; then
    warn "$target/CLAUDE.md exists; add a line containing @AGENTS.md so Claude Code loads the rules"
  fi
fi

info ""
info "Installed profile: agent/$profile/AGENTS.md"
info "Next: cd $target && git status"
info "Then ask your agent: \"Read agent/$profile/AGENTS.md and summarize the read order before touching code.\""
