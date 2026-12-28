#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "${root}"
work=$(mktemp -d "${TMPDIR:-/tmp}/plugin-checks.XXXXXX")
trap 'rm -rf "${work}"' EXIT
failed=0

report() {
  printf 'plugin-checks: %s\n' "$1" >&2
  failed=1
}

found_some() {
  [ -s "$1" ] || report "$2 found nothing to check"
}

check_shebangs() {
  find src -name '*.sh' >"${work}/scripts"
  found_some "${work}/scripts" "the shebang check"
  while IFS= read -r script; do
    first=$(head -n 1 "${script}")
    [ "${first}" = '#!/usr/bin/env bash' ] || report "${script} has no bash shebang"
  done <"${work}/scripts"
}

check_source_guards() {
  grep -rhoE '^_[A-Z_]+_LOADED=1' src >"${work}/set" || :
  sed 's/=1$//' "${work}/set" >"${work}/set-names"
  sort -u "${work}/set-names" >"${work}/guards"
  grep -rhoE 'unset _[A-Z_]+_LOADED' test >"${work}/unset" || :
  sed 's/^unset //' "${work}/unset" >"${work}/unset-names"
  sort -u "${work}/unset-names" >"${work}/resets"
  found_some "${work}/guards" "the source guard check"
  comm -23 "${work}/guards" "${work}/resets" >"${work}/missing"
  while IFS= read -r guard; do
    report "${guard} is never unset in the test helpers"
  done <"${work}/missing"
}

check_options_are_constants() {
  grep -rhoE '@tiling_revamped_[a-z_]*' src/lib >"${work}/used" || :
  sort -u "${work}/used" >"${work}/options"
  found_some "${work}/options" "the option check"
  while IFS= read -r option; do
    grep -qF -- "${option}" src/lib/utils/constants.sh || report "${option} is not in constants.sh"
  done <"${work}/options"
}

check_preview_widths() {
  python3 - <<'PYTHON' || failed=1
import glob
import sys

box = {chr(code) for code in range(0x2500, 0x2580)}
drawn = 0
failed = False
for name in sorted(glob.glob("src/lib/layouts/*.sh")):
    with open(name, encoding="utf-8") as handle:
        widths = {len(line.rstrip("\n")) for line in handle if line[:1] in box}
    drawn += len(widths)
    if len(widths) > 1:
        print(f"plugin-checks: {name} draws lines of widths {sorted(widths)}", file=sys.stderr)
        failed = True
if not drawn:
    print("plugin-checks: the preview check found nothing to check", file=sys.stderr)
sys.exit(1 if failed or not drawn else 0)
PYTHON
}

check_readme_commands() {
  for command in balance equalize rotate flip promote circulate autosplit focus-resize resize-master sync swap cycle \
    pick undo workspace move-to-workspace project swap-pick validate info doctor restore-layouts help; do
    grep -qE "tiling\.sh ${command}( |$)|\`${command}[\` ]" README.md || report "README.md does not name the ${command} command"
  done
}

check_help_commands() {
  sed -n '/^  layout /,/^HELP$/p' src/tiling.sh >"${work}/help"
  awk '/^[[:space:]]/ { print $1 }' "${work}/help" >"${work}/listed"
  found_some "${work}/listed" "the help check"
  while IFS= read -r command; do
    grep -qE "^    ${command}\)" src/tiling.sh || report "help lists ${command}, which the dispatcher does not handle"
  done <"${work}/listed"
}

check_shebangs
check_source_guards
check_options_are_constants
check_preview_widths
check_readme_commands
check_help_commands
exit "${failed}"
