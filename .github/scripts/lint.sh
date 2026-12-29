#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "${root}"
zizmor=ghcr.io/zizmorcore/zizmor:1.30.1@sha256:a2eb396d886c053073405c7a980f2139ba2248ec172243cfa3841e57196e8101
work=$(mktemp -d "${TMPDIR:-/tmp}/lint.XXXXXX")
trap 'rm -rf "${work}"' EXIT
list="${work}/list"

for entry in bin/*; do
  tool=${entry#bin/}
done

collect() {
  git ls-files -z --cached --others --exclude-standard -- "$@" >"${list}"
}

lib_users() {
  git ls-files -z --cached --others --exclude-standard -- 'bin/*' '*.tmux' '.github/scripts/*.sh' 'test/*.sh' 'test/bin/*' 'screens/*.sh' 'lib/*.sh' >"${work}/sources"
  xargs -0 grep -lF "source=SCRIPTDIR/../lib/${1#lib/}" <"${work}/sources" >"${work}/users" || :
  grep -cvxF "$1" "${work}/users" || :
}

lint_lib_alone() {
  git ls-files --cached --others --exclude-standard -- 'lib/*.sh' >"${work}/libs"
  while IFS= read -r lib; do
    users=$(lib_users "${lib}")
    [ "${users}" != 0 ] || shellcheck -x -o all -s sh "${lib}"
  done <"${work}/libs"
}

lint_ruby_syntax() {
  git ls-files --cached --others --exclude-standard -- '*.rb' >"${work}/ruby"
  while IFS= read -r script; do
    found=$(ruby -wc "${script}" 2>&1 >/dev/null)
    [ -z "${found}" ] || {
      printf '%s: %s\n' "${script}" "${found}"
      exit 1
    }
  done <"${work}/ruby"
}

collect '*.sh' '*.bash' '*.bats' '*.tmux' 'bin/*' 'test/bin/*'
xargs -0 -r shfmt -i 2 -d <"${list}"
collect 'bin/*' '*.tmux' '.github/scripts/*.sh' 'test/*.sh' 'test/bin/*' 'screens/*.sh'
xargs -0 -r shellcheck -x -a -o all -s sh <"${list}"
lint_lib_alone
collect 'test/*.bash' 'test/*.bats' "completions/${tool}.bash"
xargs -0 -r shellcheck -x -o all <"${list}"
zsh -n "completions/_${tool}"
fish -n "completions/${tool}.fish"
mandoc -T lint -W warning "man/${tool}.1"
yamllint -s -c .yamllint.yml .github .yamllint.yml
actionlint
collect '*.py'
xargs -0 -r ruff check --no-cache <"${list}"
xargs -0 -r ruff format --no-cache --check <"${list}"
lint_ruby_syntax
collect '*.rb'
xargs -0 -r rubocop --format simple <"${list}"
collect '*.json'
xargs -0 -r -n 1 jq empty <"${list}"
collect '*.awk'
xargs -0 -r -n 1 gawk --lint=fatal --pretty-print=/dev/null -f <"${list}"
collect '*.md'
xargs -0 -r markdownlint-cli2 <"${list}"
checkmake Makefile
cd screens
collect '*.tape'
xargs -0 -r vhs validate <"${list}"
docker run --rm -v "${root}:/w:ro" "${zizmor}" --offline --persona=auditor --format=plain /w/.github/workflows
