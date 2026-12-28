#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "${root}"
zizmor=ghcr.io/zizmorcore/zizmor:1.30.1@sha256:a2eb396d886c053073405c7a980f2139ba2248ec172243cfa3841e57196e8101
work=$(mktemp -d "${TMPDIR:-/tmp}/lint.XXXXXX")
trap 'rm -rf "${work}"' EXIT
list="${work}/list"

collect() {
  git ls-files -z --cached --others --exclude-standard -- "$@" >"${list}"
}

collect '.github/scripts/*.sh' test/linux-container.sh test/ci-state.bats test/recover.bats test/changelog-headings.bats
xargs -0 -r shfmt -i 2 -d <"${list}"
collect '.github/scripts/*.sh' test/linux-container.sh
xargs -0 -r shellcheck -x -a -o all -s sh <"${list}"
collect test/ci-state.bats test/recover.bats test/changelog-headings.bats
xargs -0 -r shellcheck -x -o all <"${list}"
collect 'src/*.sh' 'test/*.sh' '*.bash' '*.tmux'
xargs -0 -r shellcheck --severity=warning --shell=bash <"${list}"
sh .github/scripts/plugin-checks.sh
yamllint -s -c .yamllint.yml .github .yamllint.yml
actionlint
collect '*.json'
xargs -0 -r -n 1 jq empty <"${list}"
collect '*.md'
xargs -0 -r markdownlint-cli2 <"${list}"
checkmake Makefile
docker run --rm -v "${root}:/w:ro" "${zizmor}" --offline --persona=auditor --format=plain /w/.github/workflows
