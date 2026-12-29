#!/usr/bin/env bats

setup() {
  SOURCE="$(cd "${BATS_TEST_DIRNAME:-.}/.." && pwd)/.github/scripts/coverage-gate.py"
  WORK="$(mktemp -d "${BATS_TMPDIR:-/tmp}/coverage-gate.XXXXXX")"
  PATTERN='/(lib/[a-z]+\.sh|bin/[a-z-]+)\Z'
  mkdir -p "${WORK}/bin"
  printf '%s\n' 'printf x' 'printf y' >"${WORK}/bin/tool"
}

teardown() {
  rm -rf "${WORK:?}"
}

write_resultset() {
  printf '{"run": {"coverage": {%s}}}\n' "$1" >"${WORK}/resultset.json"
}

@test "a script under node_modules never reaches the gate" {
  # Arrange
  write_resultset '"/repo/bin/tool": {"lines": [1, 1]}, "/repo/node_modules/.pnpm/npm@11.21.1/node_modules/npm/bin/npm": {"lines": [0, 0]}'

  # Act
  run sh -c 'cd "$1" && python3 "$2" "$3" 100 resultset.json' gate "${WORK}" "${SOURCE}" "${PATTERN}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "covered 2 of 2 lines (100.00%), gate 100.00%" ]]
}

@test "a line no run reached fails the gate and is named" {
  # Arrange
  write_resultset '"/repo/bin/tool": {"lines": [1, 0]}'

  # Act
  run sh -c 'cd "$1" && python3 "$2" "$3" 100 resultset.json' gate "${WORK}" "${SOURCE}" "${PATTERN}"

  # Assert
  [[ "${status}" -eq 1 ]]
  expected="$(printf '%s\n' 'bin/tool:2: printf y' 'covered 1 of 2 lines (50.00%), gate 100.00%')"
  [[ "${output}" == "${expected}" ]]
}
