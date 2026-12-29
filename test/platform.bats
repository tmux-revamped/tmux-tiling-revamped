#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"

setup() {
  harness_setup
  export REVAMPED_TEST_UNAME_LOG="${BATS_TEST_TMPDIR}/uname.log"
}

@test "platform.sh - os reports what uname -s says" {
  # Arrange
  local uname_s=Linux

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" lib_call platform revamped_platform_os

  # Assert
  [[ "${output}" == "Linux" ]]
}

@test "platform.sh - arch reports what uname -m says" {
  # Arrange
  local uname_m=aarch64

  # Act
  REVAMPED_TEST_UNAME_M="${uname_m}" lib_call platform revamped_platform_arch

  # Assert
  [[ "${output}" == "aarch64" ]]
}

@test "platform.sh - os reports unknown when uname fails" {
  # Arrange
  local uname_fail=1

  # Act
  REVAMPED_TEST_UNAME_FAIL="${uname_fail}" lib_call platform revamped_platform_os

  # Assert
  [[ "${output}" == "unknown" ]]
}

@test "platform.sh - macOS is Darwin and nothing else" {
  # Arrange
  local uname_s=Darwin

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" lib_run platform 'revamped_is_macos && ! revamped_is_linux && ! revamped_is_bsd'

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "platform.sh - Linux is Linux and nothing else" {
  # Arrange
  local uname_s=Linux

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" lib_run platform 'revamped_is_linux && ! revamped_is_macos && ! revamped_is_bsd'

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "platform.sh - FreeBSD counts as BSD" {
  # Arrange
  local uname_s=FreeBSD

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" lib_call platform revamped_is_bsd

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "platform.sh - DragonFly counts as BSD" {
  # Arrange
  local uname_s=DragonFly

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" lib_call platform revamped_is_bsd

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "platform.sh - Apple Silicon is Darwin on arm64" {
  # Arrange
  local uname_s=Darwin
  local uname_m=arm64

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" REVAMPED_TEST_UNAME_M="${uname_m}" lib_call platform revamped_is_apple_silicon

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "platform.sh - Intel Darwin is not Apple Silicon" {
  # Arrange
  local uname_s=Darwin
  local uname_m=x86_64

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" REVAMPED_TEST_UNAME_M="${uname_m}" lib_call platform revamped_is_apple_silicon

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "platform.sh - Linux on arm64 is not Apple Silicon" {
  # Arrange
  local uname_s=Linux
  local uname_m=aarch64

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" REVAMPED_TEST_UNAME_M="${uname_m}" lib_call platform revamped_is_apple_silicon

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "platform.sh - repeated checks run uname once per field" {
  # Arrange
  local uname_s=Linux
  local uname_m=x86_64

  # Act
  REVAMPED_TEST_UNAME_S="${uname_s}" REVAMPED_TEST_UNAME_M="${uname_m}" lib_run platform 'revamped_is_macos; revamped_is_linux; revamped_is_bsd; revamped_is_apple_silicon; revamped_platform_os'

  # Assert
  actual="$(count_matching '^-s$' "${REVAMPED_TEST_UNAME_LOG}")"
  [[ "${actual}" -eq 1 ]]
  actual="$(count_matching '^-m$' "${REVAMPED_TEST_UNAME_LOG}")"
  [[ "${actual}" -eq 1 ]]
}

@test "platform.sh - the comma and dot locales the suites switch to are installed" {
  # Arrange
  local comma='pt_br.utf8' dot='en_us.utf8'

  # Act
  run sh -c "locale -a | tr '[:upper:]' '[:lower:]' | sed 's/utf-8/utf8/'"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"${comma}"* ]]
  [[ "${output}" == *"${dot}"* ]]
}
