#!/usr/bin/env bats

setup() {
  SOURCE="$(cd "${BATS_TEST_DIRNAME:-.}/.." && pwd)/.github/scripts/changelog-headings.sh"
  WORK="$(mktemp -d "${BATS_TMPDIR:-/tmp}/changelog-headings.XXXXXX")"
  CHANGES="${WORK}/CHANGELOG.md"
}

teardown() {
  rm -rf "${WORK:?}"
}

@test "a version heading at level one moves to level two and every other line stays" {
  # Arrange
  printf '%s\n' '# Changelog' '' '# [1.3.0](https://github.com/tmux-revamped/tmux-plugin-template/compare/v1.2.3...v1.3.0) (2026-11-19)' '' '### Features' '' '* # [not a heading] in a body' '## [1.2.3](https://github.com/tmux-revamped/tmux-plugin-template/compare/v1.2.2...v1.2.3) (2026-11-18)' >"${CHANGES}"

  # Act
  run sh "${SOURCE}" "${CHANGES}"

  # Assert
  [[ "${status}" -eq 0 ]]
  expected="$(printf '%s\n' '# Changelog' '' '## [1.3.0](https://github.com/tmux-revamped/tmux-plugin-template/compare/v1.2.3...v1.3.0) (2026-11-19)' '' '### Features' '' '* # [not a heading] in a body' '## [1.2.3](https://github.com/tmux-revamped/tmux-plugin-template/compare/v1.2.2...v1.2.3) (2026-11-18)')"
  actual="$(cat "${CHANGES}")"
  [[ "${actual}" == "${expected}" ]]
}

@test "blank lines a release writes in a row become one" {
  # Arrange
  printf '%s\n' '# Changelog' '' '## [2.3.2](https://github.com/tmux-revamped/tmux-plugin-template/compare/v2.3.1...v2.3.2) (2026-12-17)' '' '' '### Bug Fixes' '' '' '' '* keep it' >"${CHANGES}"

  # Act
  run sh "${SOURCE}" "${CHANGES}"

  # Assert
  [[ "${status}" -eq 0 ]]
  expected="$(printf '%s\n' '# Changelog' '' '## [2.3.2](https://github.com/tmux-revamped/tmux-plugin-template/compare/v2.3.1...v2.3.2) (2026-12-17)' '' '### Bug Fixes' '' '* keep it')"
  actual="$(cat "${CHANGES}")"
  [[ "${actual}" == "${expected}" ]]
}

@test "a missing changelog is an error and nothing is written" {
  # Arrange
  missing="${WORK}/none/CHANGELOG.md"

  # Act
  run sh "${SOURCE}" "${missing}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "changelog-headings: no changelog at ${missing}" ]]
  [[ ! -e "${missing}" ]]
}
