#!/bin/sh
set -eu

changes=${1:?changelog required}
if [ ! -f "${changes}" ]; then
  printf 'changelog-headings: no changelog at %s\n' "${changes}" >&2
  exit 1
fi

tmp=$(mktemp "${changes}.XXXXXX")
awk '{ sub(/^# \[/, "## [") } NF || !blank { print } { blank = !NF }' "${changes}" >"${tmp}"
mv -f "${tmp}" "${changes}"
