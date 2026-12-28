#!/bin/sh
set -eu

printf '%s\n' 'targets:' \
  '  lint        ShellCheck, the plugin checks, yamllint, actionlint, jq, markdownlint, checkmake and zizmor at zero findings' \
  '  test        the bats suites' \
  '  test-unit   the unit tests under test/lib' \
  '  test-linux  the bats suites in an Ubuntu container' \
  '  coverage    kcov line coverage, gate 95%, on Linux only' \
  '  check       lint and test' \
  '  all         the same as check' \
  '  clean       remove the coverage output'
