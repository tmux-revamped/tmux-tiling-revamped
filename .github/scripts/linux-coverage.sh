#!/bin/sh
set -eu

work="${HOME}/repo"
rm -rf "${work:?}"
mkdir -p "${work}"
cp -R /repo/. "${work}/"
rm -rf "${work:?}/vendor" "${work:?}/.bundle" "${work:?}/coverage"
status=0
(cd "${work}" && bundle config set --local path vendor/bundle >/dev/null && bundle install --quiet && sh .github/scripts/coverage.sh) || status=$?
cp -f "${work}/coverage/.resultset.json" /repo/coverage-linux.json
cp -f "${work}/coverage/bashcov-warnings.log" /repo/coverage-linux-warnings.log
exit "${status}"
