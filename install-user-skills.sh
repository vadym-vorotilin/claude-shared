#!/usr/bin/env bash
# Install explicitly named user skills. Defaults to this checkout's skills tree.
set -euo pipefail

usage() {
  echo "Usage: $0 [--dry-run] [--source DIR] {claude|codex|agy} SKILL..." >&2
  exit 2
}

source_dir="$(dirname "${BASH_SOURCE[0]}")/skills"
dry_run=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) dry_run=1; shift ;;
    --source)
      [ "$#" -ge 2 ] || usage
      source_dir=$2
      shift 2 ;;
    *) break ;;
  esac
done

[ "$#" -ge 2 ] || usage
case "$1" in
  claude) destination="$HOME/.claude/skills" ;;
  codex) destination="$HOME/.agents/skills" ;;
  agy) destination="$HOME/.gemini/config/skills" ;;
  *) usage ;;
esac
shift
source_dir=$(cd -- "$source_dir" && pwd -P)

# A missing directory can be created only if the first existing ancestor is a directory.
dir="$destination"
while [ ! -d "$dir" ]; do
  if [ -e "$dir" ] || [ -L "$dir" ]; then
    printf 'Conflict: %s cannot be used as a directory\n' "$dir" >&2
    exit 1
  fi
  dir=$(dirname "$dir")
done

destination_state() {
  local link="$destination/$1" target="$source_dir/$1"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    printf 'installed'
  elif [ -e "$link" ] || [ -L "$link" ]; then
    printf 'conflict'
  else
    printf 'missing'
  fi
}

status=0
for name in "$@"; do
  case "$name" in ""|[!a-z0-9]*|*[!a-z0-9-]*) usage ;; esac
  if [ ! -f "$source_dir/$name/SKILL.md" ]; then
    printf 'Missing skill: %s\n' "$source_dir/$name/SKILL.md" >&2
    status=1
  fi
  if [ "$(destination_state "$name")" = conflict ]; then
    printf 'Conflict: %s already exists\n' "$destination/$name" >&2
    status=1
  fi
done
[ "$status" -eq 0 ] || exit "$status"

for name in "$@"; do
  target="$source_dir/$name"
  link="$destination/$name"
  state=$(destination_state "$name")
  if [ "$state" = installed ]; then
    printf 'Installed: %s\n' "$link"
  elif [ "$state" = conflict ]; then
    printf 'Conflict: %s already exists\n' "$link" >&2
    status=1
  elif [ "$dry_run" -eq 1 ]; then
    printf 'Would link %s -> %s\n' "$link" "$target"
  else
    mkdir -p "$destination"
    ln -s "$target" "$destination/" || {
      if [ -e "$link" ] || [ -L "$link" ]; then
        printf 'Conflict: %s already exists\n' "$link" >&2
        status=1
        continue
      fi
      exit 1
    }
    printf 'Linked %s -> %s\n' "$link" "$target"
  fi
done
exit "$status"
