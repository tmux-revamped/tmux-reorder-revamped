#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"

setup() {
  harness_setup
  unset KODOUGU_THEME KODOUGU_ACCENT NO_COLOR REORDER_REVAMPED_THEME REORDER_REVAMPED_ACCENT
  export REVAMPED_TEST_GUM_LOG="${BATS_TEST_TMPDIR}/gum.log"
  : >"${REVAMPED_TEST_GUM_LOG}"
}

tool() {
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  run "${shell[@]}" "${REVAMPED_TESTS_DIR}/../bin/reorder-revamped" "$@"
}

tool_by_name() {
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  run "${shell[@]}" reorder-revamped version
}

on_tty() {
  local shell_words
  read -r -a shell_words <<<"${REVAMPED_TEST_SHELL:-sh}"
  run python3 "${REVAMPED_TESTS_DIR}/on_tty.py" "${shell_words[@]}" "${REVAMPED_TESTS_DIR}/../bin/reorder-revamped"
}

answers() {
  export REVAMPED_TEST_GUM_ANSWERS="${BATS_TEST_TMPDIR}/answers"
  printf '%s\n' "$@" >"${REVAMPED_TEST_GUM_ANSWERS}"
}

@test "cli - version prints the name and version, then the tmux version" {
  # Arrange
  local tmux_version=3.8

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool version

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" =~ ^reorder-revamped\ [0-9]+\.[0-9]+\.[0-9]+$ ]]
  [[ "${lines[1]}" == "tmux: 3.8" ]]
}

@test "cli - version says tmux is missing when it cannot run" {
  # Arrange
  export REVAMPED_TEST_TMUX_FAIL=1

  # Act
  tool --version

  # Assert
  [[ "${lines[1]}" == "tmux: missing" ]]
}

@test "cli - -V is the version too" {
  # Arrange
  local flag=-V

  # Act
  tool "${flag}"

  # Assert
  [[ "${lines[0]}" == reorder-revamped\ * ]]
}

@test "cli - help prints the plain page" {
  # Arrange
  local command=help

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == "reorder-revamped - drag a window tab along the tmux status line to move it" ]]
  [[ "${output}" == *"tmux options:"* ]]
}

@test "cli - help is drawn with gum format where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool --help

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format --theme pink' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - doctor names a setting whose value it does not know" {
  # Arrange
  local tmux_version=3.6
  export REORDER_REVAMPED_EDGES=yes

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" run grep '^settings' <<<"${output}"
  [[ "${output}" == "settings           warn     unknown values: edges=yes" ]]
}

@test "cli - doctor lists every tool and exits 0" {
  # Arrange
  local tmux_version=3.6

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" =~ ^tmux\ +ok\ +.*,\ 3\.6$ ]]
  [[ "${output}" == *"gum "* ]]
  [[ "${output}" =~ awk\ +ok ]]
}

@test "cli - doctor exits 1 when a required tool is missing" {
  # Arrange
  harness_hide tr

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" =~ tr\ +missing\ +required ]]
}

@test "cli - doctor reports the core tools after gum" {
  # Arrange
  harness_hide gum

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ awk\ +ok ]]
}

@test "cli - doctor names the tmux version" {
  # Arrange
  local tmux_version=3.5

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ tmux\ +ok\ +.*,\ 3\.5 ]]
}

@test "cli - doctor draws a table and a closing sentence where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"Ready. Every tool reorder-revamped needs is here."* ]]
}

@test "cli - doctor names the missing tools where gum draws" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" harness_hide tr

  # Act
  REVAMPED_TEST_GUM="${gum}" tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"1 required tool(s) missing"* ]]
}

@test "cli - an unknown command is a usage error" {
  # Arrange
  local command=bogus

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: unknown command 'bogus'. run 'reorder-revamped help' for usage." ]]
}

@test "cli - an unknown option is a usage error" {
  # Arrange
  local option=--bogus

  # Act
  tool "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: unknown option '--bogus'. run 'reorder-revamped help' for usage." ]]
}

@test "cli - --theme without a value is a usage error" {
  # Arrange
  local option=--theme

  # Act
  tool "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: option '--theme' needs a value. run 'reorder-revamped help' for usage." ]]
}

@test "cli - an unknown theme names the themes" {
  # Arrange
  local theme=solarized

  # Act
  tool --theme "${theme}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: --theme must be one of kodougu, catppuccin-mocha, catppuccin-latte, dracula, nord, gruvbox, tokyo-night, mono, got: solarized" ]]
}

@test "cli - --theme=NAME picks the theme" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool --theme=nord help

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format --theme dark' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tool's environment variable picks the theme" {
  # Arrange
  local gum=1
  export REORDER_REVAMPED_THEME=catppuccin-latte

  # Act
  REVAMPED_TEST_GUM="${gum}" tool help

  # Assert
  grep -q '^format --theme light' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - KODOUGU_THEME picks the theme when the tool's variable is unset" {
  # Arrange
  local gum=1
  export KODOUGU_THEME=dracula

  # Act
  REVAMPED_TEST_GUM="${gum}" tool help

  # Assert
  grep -q '^format --theme dracula' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tmux option picks the theme when nothing else does" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" tmux set-option -gq @revamped_theme tokyo-night

  # Act
  REVAMPED_TEST_GUM="${gum}" tool help

  # Assert
  grep -q '^format --theme tokyo-night' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a bare run without a terminal is a usage error" {
  # Arrange
  local stdin=/dev/null

  # Act
  tool <"${stdin}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: no command given. run 'reorder-revamped help' for usage." ]]
}

@test "cli - the gum menu runs doctor" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers "Check this machine"

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"Ready. Every tool reorder-revamped needs is here."* ]]
}

@test "cli - the gum menu shows help" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format ' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a cancelled gum menu exits 1" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers '<cancel>'

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "cli - the plain menu on a terminal takes a numbered choice" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"4"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"What would you like to do?"* ]]
  [[ "${output}" == *"reorder-revamped - drag a window tab"* ]]
}

@test "cli - the plain menu refuses a number it does not list" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"9"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"unknown choice '9'"* ]]
}

@test "cli - the plain menu refuses a word" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"two"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"unknown choice 'two'"* ]]
}

@test "cli - the plain menu takes the first choice on Enter" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<""

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"set-option -g @reorder_revamped_hit #{window_id}"* ]]
}

@test "cli - a usage error is a log line where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool bogus

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "ERROR reorder-revamped: unknown command 'bogus'. run 'reorder-revamped help' for usage." ]]
  grep -q -- '--bold -- ERROR$' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tool runs from PATH by its bare name" {
  # Arrange
  local bin="${REVAMPED_TESTS_DIR}/../bin"
  PATH="${bin}:${PATH}"
  cd "${bin}"

  # Act
  tool_by_name

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == reorder-revamped\ * ]]
}

@test "cli - an inherited internal variable is ignored" {
  # Arrange
  export REVAMPED_UI_THEME=solarized
  export REVAMPED_UI_NAME=impostor

  # Act
  tool version

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == reorder-revamped\ * ]]
}

@test "cli - the tool's accent variable colours the header" {
  # Arrange
  local gum=1
  local reorder_revamped_accent="#112233"
  local kodougu_accent="#445566"
  REVAMPED_TEST_GUM="${gum}" REORDER_REVAMPED_ACCENT="${reorder_revamped_accent}" KODOUGU_ACCENT="${kodougu_accent}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" REORDER_REVAMPED_ACCENT="${reorder_revamped_accent}" KODOUGU_ACCENT="${kodougu_accent}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q -- '--foreground #112233 --bold -- reorder-revamped' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - KODOUGU_ACCENT colours the header when the tool's accent is unset" {
  # Arrange
  local gum=1
  local kodougu_accent="#445566"
  REVAMPED_TEST_GUM="${gum}" KODOUGU_ACCENT="${kodougu_accent}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" KODOUGU_ACCENT="${kodougu_accent}" tool

  # Assert
  grep -q -- '--foreground #445566 --bold -- reorder-revamped' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a malformed accent is a bad value" {
  # Arrange
  local reorder_revamped_accent=purple

  # Act
  REORDER_REVAMPED_ACCENT="${reorder_revamped_accent}" tool version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "reorder-revamped: REORDER_REVAMPED_ACCENT must be a colour such as #CBA6F7, got: purple" ]]
}
