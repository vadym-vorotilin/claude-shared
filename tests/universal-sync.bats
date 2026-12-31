#!/usr/bin/env bats

load 'helpers/setup'

setup() {
  common_setup
  unset CODEX_HOME
}
teardown() { common_teardown; }

@test "Codex alone installs portable skills and a fresh footer without Claude files" {
  export CODEX_HOME="$HOME/custom codex"
  run bash "$REPO/sync.sh" --client codex
  assert_equal "$status" 0
  cmp "$REPO/codex/statusline.toml" "$CODEX_HOME/config.toml"
  assert_symlink "$HOME/.agents/skills/migrate-repo-agents"
  assert_symlink "$HOME/.agents/skills/progress"
  assert_symlink "$HOME/.agents/skills/grill-review"
  for skill in agency boast research smart-compact; do
    assert_equal "$(readlink "$HOME/.agents/skills/$skill")" "$REPO/skills/$skill"
  done
  [ ! -e "$HOME/.agents/skills/cache-warmth" ]
  [ ! -e "$HOME/.claude" ]
  [ ! -e "$HOME/.gemini" ]
}

@test "Antigravity alone gets portable skills and an adapter without a Claude installation" {
  run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0
  assert_symlink "$HOME/.gemini/config/skills/short-brief"
  for skill in agency boast research smart-compact; do
    assert_equal "$(readlink "$HOME/.gemini/config/skills/$skill")" "$REPO/skills/$skill"
  done
  assert_executable "$(jq -r .statusLine.command "$HOME/.gemini/antigravity-cli/settings.json")"
  [ ! -e "$HOME/.claude" ]
}

@test "sync preserves existing config and skill links while installing other skills" {
  mkdir -p "$HOME/.codex" "$HOME/.agents/skills"
  printf '# personal config\n' > "$HOME/.codex/config.toml"
  ln -s "$HOME/personal-skill" "$HOME/.agents/skills/short-brief"
  run bash "$REPO/sync.sh" --client codex
  assert_equal "$status" 1
  assert_contains "$output" "Conflict:"
  assert_equal "$(cat "$HOME/.codex/config.toml")" "# personal config"
  assert_equal "$(readlink "$HOME/.agents/skills/short-brief")" "$HOME/personal-skill"
  assert_symlink "$HOME/.agents/skills/look"
}

@test "default sync detects a Codex executable without jq or Claude" {
  mkdir -p "$TEST_TMP/bin"
  for tool in bash dirname ln mkdir cat readlink mktemp rm mv rmdir; do
    ln -s "$(command -v "$tool")" "$TEST_TMP/bin/$tool"
  done
  ln -s "$TEST_TMP/bin/bash" "$TEST_TMP/bin/codex"
  PATH="$TEST_TMP/bin" run bash "$REPO/sync.sh"
  assert_equal "$status" 0
  assert_symlink "$HOME/.agents/skills/migrate-repo-agents"
  [ ! -e "$HOME/.claude" ]
}

@test "default sync detects all three clients and can run again" {
  mkdir -p "$HOME/.claude" "$HOME/.codex" "$HOME/.gemini/antigravity-cli"
  run bash "$REPO/sync.sh"
  assert_equal "$status" 0
  assert_symlink "$HOME/.claude/skills/cache-warmth"
  assert_symlink "$HOME/.agents/skills/short-brief"
  assert_symlink "$HOME/.gemini/config/skills/short-brief"
  assert_equal "$(jq -r .statusLine.command "$HOME/.gemini/antigravity-cli/settings.json")" \
    "$HOME/.claude/agy-statusline.sh"
  assert_executable "$HOME/.claude/agy-statusline.sh"
  run bash "$REPO/sync.sh"
  assert_equal "$status" 0
}

@test "a missing Codex preset leaves no config file and sync can retry" {
  mkdir -p "$TEST_TMP/checkout"
  cp -R "$REPO/skills" "$REPO/sync.sh" "$REPO/install-user-skills.sh" "$TEST_TMP/checkout/"
  run bash "$TEST_TMP/checkout/sync.sh" --client codex
  assert_equal "$status" 1
  [ ! -e "$HOME/.codex/config.toml" ]
  cp -R "$REPO/codex" "$TEST_TMP/checkout/"
  run bash "$TEST_TMP/checkout/sync.sh" --client codex
  assert_equal "$status" 0
  cmp "$REPO/codex/statusline.toml" "$HOME/.codex/config.toml"
}

@test "Claude sync moves old managed skill links and preserves custom links" {
  mkdir -p "$HOME/.claude/skills"
  printf '%s\n' "$TEST_TMP/old-checkout" > "$HOME/.claude/claude-shared-repo"
  ln -s "$TEST_TMP/old-checkout/skills/progress" "$HOME/.claude/skills/progress"
  ln -s "$TEST_TMP/personal-skills/look" "$HOME/.claude/skills/look"
  run bash "$REPO/sync.sh" --client claude
  assert_equal "$status" 0
  assert_equal "$(readlink "$HOME/.claude/skills/progress")" "$REPO/skills/progress"
  assert_equal "$(readlink "$HOME/.claude/skills/look")" "$TEST_TMP/personal-skills/look"
  assert_equal "$(cat "$HOME/.claude/claude-shared-repo")" "$REPO"
}

@test "Antigravity settings created during sync are preserved" {
  mkdir -p "$TEST_TMP/bin"
  export TEST_JQ="$(command -v jq)"
  cat > "$TEST_TMP/bin/jq" <<'SH'
#!/bin/bash
printf '%s\n' '{"model":"local"}' > "$HOME/.gemini/antigravity-cli/settings.json"
exec "$TEST_JQ" "$@"
SH
  chmod +x "$TEST_TMP/bin/jq"
  PATH="$TEST_TMP/bin:$PATH" run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0
  assert_contains "$output" "could not write"
  assert_equal "$(cat "$HOME/.gemini/antigravity-cli/settings.json")" '{"model":"local"}'
}

@test "Antigravity can execute the adapter from a checkout with a space and apostrophe" {
  checkout="$TEST_TMP/agent's config"
  mkdir -p "$checkout"
  cp -R "$REPO/agy" "$REPO/claude" "$REPO/skills" "$REPO/sync.sh" \
    "$REPO/install-user-skills.sh" "$checkout/"
  run bash "$checkout/sync.sh" --client agy
  assert_equal "$status" 0
  command=$(jq -r .statusLine.command "$HOME/.gemini/antigravity-cli/settings.json")
  run sh -c "$command" <<<'{"model":{"display_name":"Test"}}'
  assert_equal "$status" 0
  assert_contains "$output" "Test"
}

@test "Antigravity refreshes a managed command after changing clients or moving the checkout" {
  checkout="$TEST_TMP/new checkout"
  settings="$HOME/.gemini/antigravity-cli/settings.json"
  run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0
  assert_equal "$(jq -r .statusLine.command "$settings")" "$REPO/agy/agy-statusline.sh"
  run bash "$REPO/sync.sh" --client claude --client agy
  assert_equal "$status" 0
  assert_equal "$(jq -r .statusLine.command "$settings")" "$HOME/.claude/agy-statusline.sh"
  run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0

  mkdir -p "$checkout"
  cp -R "$REPO/agy" "$REPO/skills" "$REPO/sync.sh" "$REPO/install-user-skills.sh" "$checkout/"
  run bash "$checkout/sync.sh" --client agy
  assert_equal "$status" 0
  assert_equal "$(jq -r .statusLine.command "$settings")" "'$checkout/agy/agy-statusline.sh'"

  printf '%s\n' '{"statusLine":{"type":"command","command":"/opt/custom/agy/agy-statusline.sh"}}' > "$settings"
  run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0
  assert_equal "$(jq -r .statusLine.command "$settings")" "/opt/custom/agy/agy-statusline.sh"
}

@test "an unreadable Antigravity marker does not block a fresh settings file" {
  [ "$(id -u)" != 0 ] || skip "root can read the marker"
  agy_home="$HOME/.gemini/antigravity-cli"
  mkdir -p "$agy_home"
  touch "$agy_home/claude-shared-statusline-command"
  chmod 000 "$agy_home/claude-shared-statusline-command"
  run bash "$REPO/sync.sh" --client agy
  assert_equal "$status" 0
  assert_equal "$(jq -r .statusLine.command "$agy_home/settings.json")" "$REPO/agy/agy-statusline.sh"
}

@test "portable skill links follow checkout moves even when another link conflicts" {
  run bash "$REPO/sync.sh" --client codex --client agy
  assert_equal "$status" 0
  rm "$HOME/.agents/skills/short-brief"
  ln -s "$TEST_TMP/personal/short-brief" "$HOME/.agents/skills/short-brief"
  for checkout in "$TEST_TMP/second checkout" "$TEST_TMP/third checkout"; do
    mkdir -p "$checkout"
    cp -R "$REPO/agy" "$REPO/skills" "$REPO/sync.sh" "$REPO/install-user-skills.sh" "$checkout/"
    run bash "$checkout/sync.sh" --client codex --client agy
    assert_equal "$status" 1
    assert_contains "$output" "Conflict:"
    assert_equal "$(readlink "$HOME/.agents/skills/short-brief")" "$TEST_TMP/personal/short-brief"
    assert_equal "$(readlink "$HOME/.agents/skills/progress")" "$checkout/skills/progress"
    assert_equal "$(readlink "$HOME/.gemini/config/skills/short-brief")" "$checkout/skills/short-brief"
  done
}
