#!/usr/bin/env bats

load "${BATS_TEST_DIRNAME:-.}/tmux_helpers.bash"

@test "tmux_helpers - the test server starts without the user's tmux.conf" {
  # Arrange
  local log="${BATS_TEST_TMPDIR:?}/tmux-args"
  command() { printf '%s\n' "$*" >>"${log}"; }

  # Act
  setup_tmux_server

  # Assert
  actual="$(cat "${log}")"
  [[ "${actual}" == *"-f /dev/null new-session"* ]]
}

@test "tmux_helpers - the test server never takes fast keys for pasted text" {
  # Arrange
  setup_tmux_server

  # Act
  run tmux show-option -gv assume-paste-time

  # Assert
  teardown_tmux_server
  [[ "${output}" == "0" ]]
}

@test "tmux_helpers - a test never sees the tmux it was started from" {
  # Arrange
  local name=TMUX

  # Act
  run printenv "${name}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ -z "${output}" ]]
}

@test "tmux_helpers - teardown stops the test server when tmux is off the PATH" {
  # Arrange
  setup_tmux_server
  local server_pid
  server_pid="$(tmux display-message -p '#{pid}')"
  local bare="${BATS_TEST_TMPDIR}/bare"
  mkdir -p "${bare}"

  # Act
  PATH="${bare}" teardown_tmux_server

  # Assert
  run ps -p "${server_pid}"
  [[ "${status}" -eq 1 ]]
}
