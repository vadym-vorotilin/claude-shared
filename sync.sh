#!/usr/bin/env bash
# Sync skills and native settings for installed clients.
set -euo pipefail

source_path="${BASH_SOURCE[0]}"
while [ -L "$source_path" ]; do
  source_parent=$(cd -P "$(dirname "$source_path")" && pwd)
  source_path=$(readlink "$source_path")
  case "$source_path" in /*) ;; *) source_path="$source_parent/$source_path" ;; esac
done
repo=$(cd -P "$(dirname "$source_path")" && pwd)

usage() {
  echo "Usage: $0 [--pull] [--client claude|codex|agy]..." >&2
  exit 2
}

pull=0
claude=0
codex=0
agy=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --pull) pull=1; shift ;;
    --client)
      [ "$#" -ge 2 ] || usage
      case "$2" in
        claude) claude=1 ;;
        codex) codex=1 ;;
        agy) agy=1 ;;
        *) usage ;;
      esac
      shift 2 ;;
    *) usage ;;
  esac
done

if [ "$pull" = 1 ]; then
  git -C "$repo" pull --ff-only
  args=()
  [ "$claude" = 0 ] || args+=(--client claude)
  [ "$codex" = 0 ] || args+=(--client codex)
  [ "$agy" = 0 ] || args+=(--client agy)
  if [ "${#args[@]}" -eq 0 ]; then exec bash "$repo/sync.sh"; fi
  exec bash "$repo/sync.sh" "${args[@]}"
fi

codex_home=${CODEX_HOME:-"$HOME/.codex"}
agy_home="$HOME/.gemini/antigravity-cli"
if [ "$claude$codex$agy" = 000 ]; then
  if command -v claude >/dev/null || [ -d "$HOME/.claude" ]; then claude=1; fi
  if command -v codex >/dev/null || [ -d "$codex_home" ]; then codex=1; fi
  if command -v agy >/dev/null || command -v antigravity >/dev/null || [ -d "$agy_home" ]; then agy=1; fi
  # Preserve first-run behavior on machines where no client is detectable yet.
  if [ "$claude$codex$agy" = 000 ]; then claude=1; fi
fi

if [ "$agy" = 1 ] && ! command -v jq >/dev/null; then
  echo "error: jq is required for Antigravity status-line settings." >&2
  exit 1
fi

# Run Claude setup in this process so its cleanup traps handle signals
# sent to the sync command, including during a combined sync.
if [ "$claude" = 1 ]; then
  source "$repo/claude/sync.sh"
fi

# List only skills that work with the native tools of both portable clients.
portable_skills=(agency boast disk-cleanup grill-review look migrate-repo-agents progress research review-pr short-brief smart-compact)
sync_portable_skills() {
  local client=$1 skill failed=0
  for skill in "${portable_skills[@]}"; do
    # Install individually so an existing user skill does not block the rest.
    if ! bash "$repo/install-user-skills.sh" --managed "$client" "$skill"; then
      failed=1
    fi
  done
  return "$failed"
}

install_codex_config() (
  local staging
  umask 077
  mkdir -p "$codex_home" || return
  staging=$(mktemp -d "$codex_home/.sync-config.XXXXXX") || return
  trap 'rm -rf -- "$staging"' EXIT
  cat "$repo/codex/statusline.toml" > "$staging/config.toml" || return
  # Publish the complete file without replacing a config created concurrently.
  ln "$staging/config.toml" "$codex_home/"
)

result=0
if [ "$codex" = 1 ]; then
  sync_portable_skills codex || result=1
  config="$codex_home/config.toml"
  if [ -e "$config" ] || [ -L "$config" ]; then
    printf 'Codex config already exists. See codex/statusline.toml for the optional preset.\n'
  elif ! install_codex_config; then
    printf 'Could not install Codex status-line preset at %s\n' "$config" >&2
    result=1
  fi
fi
if [ "$agy" = 1 ]; then
  sync_portable_skills agy || result=1
  agy_statusline="$repo/agy/agy-statusline.sh"
  if [ "$claude" = 1 ]; then agy_statusline="$HOME/.claude/agy-statusline.sh"; fi
  mkdir -p "$agy_home"
  bash "$repo/agy/sync-statusline.sh" "$agy_statusline"
fi
exit "$result"
