#!/usr/bin/env bats

load 'helpers/setup'

setup() { common_setup; }
teardown() { common_teardown; }

install_skills() { run "$REPO/install-user-skills.sh" "$@"; }

@test "dry run previews all client locations without writing to the home directory" {
  for client in claude codex agy; do
    install_skills --dry-run "$client" short-brief
    assert_equal "$status" 0
    assert_contains "$output" "Would link"
  done
  assert_equal "$(ls -A "$HOME")" ""
}

@test "installs in each native directory and recognizes matching links" {
  for entry in "claude .claude/skills" "codex .agents/skills" "agy .gemini/config/skills"; do
    read -r client dir <<< "$entry"
    install_skills "$client" short-brief
    assert_equal "$status" 0
    assert_equal "$(readlink "$HOME/$dir/short-brief")" "$(cd "$REPO/skills" && pwd -P)/short-brief"
    install_skills "$client" short-brief
    assert_equal "$status" 0
    assert_contains "$output" "Installed:"
  done
}

@test "preflights real directories and dangling links before linking any skill" {
  dir="$HOME/.agents/skills"
  mkdir -p "$dir/look"
  ln -s "$HOME/absent" "$dir/progress"
  install_skills codex short-brief look progress
  assert_equal "$status" 1
  assert_contains "$output" "Conflict: $dir/look"
  assert_contains "$output" "Conflict: $dir/progress"
  [ -d "$dir/look" ]
  [ -L "$dir/progress" ]
  [ ! -L "$dir/short-brief" ]
}

@test "invalid and missing skill names fail before linking" {
  install_skills codex short-brief ../escape
  assert_equal "$status" 2
  install_skills codex short-brief does-not-exist
  assert_equal "$status" 1
  assert_contains "$output" "Missing skill:"
  [ ! -e "$HOME/.agents" ]
}

@test "accepts an alternate source directory with spaces" {
  source="$TEST_TMP/other skills"
  mkdir -p "$source/example"
  printf '# Example\n' > "$source/example/SKILL.md"
  install_skills --source "$source" agy example
  assert_equal "$status" 0
  assert_equal "$(readlink "$HOME/.gemini/config/skills/example")" "$source/example"
}

@test "dry run and install both refuse obstructed destination directories" {
  touch "$HOME/.agents"
  ln -s "$HOME/absent" "$HOME/.gemini"
  for client in codex agy; do
    install_skills --dry-run "$client" short-brief
    assert_equal "$status" 1
    assert_contains "$output" "cannot be used as a directory"
    install_skills "$client" short-brief
    assert_equal "$status" 1
    assert_contains "$output" "cannot be used as a directory"
  done
  [ -f "$HOME/.agents" ]
  [ -L "$HOME/.gemini" ]
}

@test "a copied installer works with an explicit source" {
  cp "$REPO/install-user-skills.sh" "$TEST_TMP/installer"
  run "$TEST_TMP/installer" --source "$REPO/skills" --dry-run codex short-brief
  assert_equal "$status" 0
  assert_contains "$output" "Would link"
  assert_equal "$(ls -A "$HOME")" ""
}
