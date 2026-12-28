#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
minimum=${1:?minimum percent required}
cd "${root}"
command -v kcov >/dev/null 2>&1 || {
  printf 'coverage: kcov is not installed, and it runs on Linux only\n' >&2
  exit 1
}
bats_bin=$(command -v bats)
rm -rf coverage
kcov "--include-path=${root}/src" coverage "${bats_bin}" --recursive test/ >/dev/null
report=coverage/kcov-merged/coverage.json
[ -f "${report}" ] || report="coverage/${bats_bin##*/}/coverage.json"
percent=$(jq -r '.percent_covered' "${report}")
printf 'line coverage: %s%%, minimum %s%%\n' "${percent}" "${minimum}"
awk -v percent="${percent}" -v minimum="${minimum}" 'BEGIN { exit !(percent + 0 >= minimum + 0) }'
