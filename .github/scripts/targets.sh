#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
printf '%s\n' 'targets:' \
  '  fmt         format every script with shfmt -i 2' \
  '  lint        shfmt, ShellCheck, zsh, fish, mandoc, yamllint, actionlint, ruff, ruby, rubocop, jq, gawk, markdownlint, checkmake, vhs and zizmor at zero findings' \
  '  test        the bats suites under the system sh' \
  '  test-all    the bats suites under every installed shell, both builds of bash and zsh on macOS' \
  '  test-linux  the bats suites in an Ubuntu container' \
  '  coverage    bashcov on this Mac and in the Ubuntu container, merged, gate 100%' \
  '  check       lint and test' \
  '  all         the same as check' \
  '  screens     the README screens, recorded from the real tool with VHS, on macOS' \
  '  install     the tool, its man page and completions under PREFIX, ~/.local by default'
if [ -f "${root}/.github/scripts/new-member.sh" ]; then
  printf '%s\n' '  new-member  a new member from this template, NAME=example, in DEST, ../tmux-NAME-revamped by default'
fi
printf '%s\n' '  clean       remove the coverage output'
