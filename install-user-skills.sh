#!/usr/bin/env bash
# Install explicitly named user skills. Defaults to this checkout's skills tree.
set -euo pipefail

usage() {
  echo "Usage: $0 [--dry-run] [--managed] [--source DIR] {claude|codex|agy} SKILL..." >&2
  exit 2
}

source_dir="$(dirname "${BASH_SOURCE[0]}")/skills"
dry_run=0
managed=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) dry_run=1; shift ;;
    --managed) managed=1; shift ;;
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

# Record each managed source independently so concurrent moves cannot
# overwrite the record for the source that wins link publication.
marker_dir="$(dirname "$destination")/.claude-shared-skill-sources"
has_source_record() {
  local marker recorded
  for marker in "$marker_dir/$1"/source.*; do
    [ -f "$marker" ] || continue
    if IFS= read -r -d '' recorded 2>/dev/null < "$marker" && [ "$recorded" = "$2" ]; then
      return 0
    fi
  done
  return 1
}

record_source() {
  local directory="$marker_dir/$1" staging
  has_source_record "$1" "$source_dir" && return 0
  mkdir -p "$directory" || return
  staging=$(mktemp "$directory/.source.XXXXXX") || return
  if printf '%s\0' "$source_dir" > "$staging" &&
     mv "$staging" "$directory/source.${staging##*.}"; then
    return 0
  fi
  rm -f "$staging"
  return 1
}

take_managed_link() {
  local link="$1" expected="$2" holding acquired
  holding=$(mktemp -d "$destination/.skill-move.XXXXXX") || return
  acquired="$holding/${link##*/}"
  if ! mv "$link" "$acquired"; then
    rmdir "$holding"
    return 1
  fi
  if [ -L "$acquired" ] && [ "$(readlink "$acquired")" = "$expected" ]; then
    rm "$acquired"
    rmdir "$holding"
    return 0
  fi
  # An intervening edit is owned by the user. Restore it if the path is
  # free, or retain it in the staging directory and report its location.
  mv -n "$acquired" "$destination/" || true
  if [ -e "$acquired" ] || [ -L "$acquired" ]; then
    printf 'Preserved the replaced entry at %s\n' "$acquired" >&2
  else
    rmdir "$holding"
  fi
  return 1
}

destination_state() {
  local link="$destination/$1" target="$source_dir/$1"
  local actual previous
  if [ -L "$link" ]; then
    actual=$(readlink "$link")
    if [ "$actual" = "$target" ]; then
      printf 'installed'
      return
    fi
    previous="${actual%/*}"
    if [ "$managed" -eq 1 ] && [[ "$previous" = /* && "$actual" = "$previous/$1" ]] &&
       has_source_record "$1" "$previous"; then
      printf 'move'
      return
    fi
  fi
  if [ -e "$link" ] || [ -L "$link" ]; then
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
  if [ "$state" = conflict ]; then
    printf 'Conflict: %s already exists\n' "$link" >&2
    status=1
    continue
  fi
  if [ "$dry_run" -eq 1 ]; then
    if [ "$state" = installed ]; then
      printf 'Installed: %s\n' "$link"
    else
      printf 'Would link %s -> %s\n' "$link" "$target"
    fi
    continue
  fi

  if [ "$state" = move ]; then
    previous_link=$(readlink "$link") || exit 1
    if [ "$(destination_state "$name")" != move ]; then
      printf 'Conflict: %s changed during sync\n' "$link" >&2
      status=1
      continue
    fi
  fi
  if [ "$managed" -eq 1 ] && ! record_source "$name"; then
    printf 'Could not record the managed source for %s\n' "$link" >&2
    status=1
    continue
  fi
  if [ "$state" = move ]; then
    # Publish with no clobber if another process creates a file after removal.
    if [ "$(readlink "$link")" != "$previous_link" ] || ! take_managed_link "$link" "$previous_link"; then
      printf 'Conflict: %s changed during sync\n' "$link" >&2
      status=1
      continue
    fi
  fi
  if [ "$state" != installed ]; then
    if ! { mkdir -p "$destination" && ln -s "$target" "$destination/"; }; then
      if [ -e "$link" ] || [ -L "$link" ]; then
        printf 'Conflict: %s already exists\n' "$link" >&2
      fi
      status=1
      continue
    fi
  fi
  case "$state" in
    installed) printf 'Installed: %s\n' "$link" ;;
    move) printf 'Moved %s -> %s\n' "$link" "$target" ;;
    missing) printf 'Linked %s -> %s\n' "$link" "$target" ;;
  esac
done
exit "$status"
