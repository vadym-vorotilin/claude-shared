#!/usr/bin/env bash
set -euo pipefail
log() { printf '  › %s\n' "$1"; }

# agy (the Antigravity CLI), when installed: point its custom status line at
# agy-statusline.sh. Only a missing statusLine, or one already running an
# installed copy (…/.claude/agy-statusline.sh), is set; any other command is
# left alone, the repo's own agy/agy-statusline.sh included. The file is
# rewritten through a
# temp copy that keeps its mode, and left as it was if jq cannot parse it
# (agy refuses to load a broken settings.json).
AGY_DIR="$HOME/.gemini/antigravity-cli"
case "$1" in
  *[!a-zA-Z0-9_./-]*)
    # Antigravity runs the command through sh -c.
    agy_path=${1//\'/\'\\\'\'}
    AGY_CMD="'$agy_path'"
    ;;
  *) AGY_CMD=$1 ;;
esac
if [ -d "$AGY_DIR" ]; then
  # A symlinked settings.json (say, into a dotfiles repo) is resolved first,
  # so the file it points to is rewritten and the link itself is kept.
  # Capped at 40 hops, so a link cycle is reported instead of hanging the sync.
  AGY_SETTINGS="$AGY_DIR/settings.json"
  agy_hops=0
  while [ -h "$AGY_SETTINGS" ] && [ "$agy_hops" -lt 40 ]; do
    d="$(cd -P "$(dirname "$AGY_SETTINGS")" >/dev/null 2>&1 && pwd)"
    AGY_SETTINGS="$(readlink "$AGY_SETTINGS")"
    case "$AGY_SETTINGS" in /*) ;; *) AGY_SETTINGS="$d/$AGY_SETTINGS" ;; esac
    agy_hops=$(( agy_hops + 1 ))
  done
  # ours: this command, or the same script deployed under another ~/.claude.
  # agy keeps "/statusline off" as "enabled": false beside the command; every
  # key other than type and command is carried over untouched.
  agy_state=new
  if [ -h "$AGY_SETTINGS" ]; then
    agy_state=loop
  elif [ -e "$AGY_SETTINGS" ]; then
    agy_state="$(jq -r --arg cmd "$AGY_CMD" '
        if (.statusLine | type) != "object" or (.statusLine.command // "") == "" then "set"
        elif .statusLine.command == $cmd or (.statusLine.command | test("(^|/)\\.claude/agy-statusline\\.sh\u0027?$"))
        then (if .statusLine.command == $cmd and .statusLine.type == "command" then "ok" else "set" end)
        else "other" end' "$AGY_SETTINGS" 2>/dev/null)" || agy_state=""
  fi
  case "$agy_state" in
    set|new)
      log "point agy's status line at agy-statusline.sh"
      # Stage on the same filesystem. Keep an existing file's mode and
      # publish a new file only if the destination is still missing.
      agy_staging="$(mktemp -d "$AGY_SETTINGS.XXXXXX" 2>/dev/null)" || agy_staging=""
      agy_tmp="$agy_staging/${AGY_SETTINGS##*/}"
      if [ -n "$agy_staging" ] \
         && { if [ "$agy_state" = new ]; then (umask 077; : > "$agy_tmp"); else cp -p "$AGY_SETTINGS" "$agy_tmp"; fi; } \
         && { if [ "$agy_state" = new ]; then printf '{}'; else cat "$AGY_SETTINGS"; fi; } \
            | jq --arg cmd "$AGY_CMD" '.statusLine = ((if (.statusLine | type) == "object" then .statusLine else {} end)
                                                    + {type: "command", command: $cmd})' > "$agy_tmp" \
         && { if [ "$agy_state" = new ]; then ln "$agy_tmp" "${AGY_SETTINGS%/*}/"; else mv "$agy_tmp" "$AGY_SETTINGS"; fi; }; then
        :
      else
        log "warning: could not write $AGY_SETTINGS; agy's status line was not set"
      fi
      if [ -n "$agy_staging" ]; then
        rm -f "$agy_tmp"
        rmdir "$agy_staging"
      fi
      ;;
    ok)    log "agy's status line already runs agy-statusline.sh" ;;
    other) log "skip agy: its settings.json runs another status line command; left as it is" ;;
    loop)  log "warning: could not resolve $AGY_DIR/settings.json (a symlink loop); agy's status line was not set" ;;
    *)     log "warning: could not parse $AGY_SETTINGS; agy's status line was not set" ;;
  esac
fi
