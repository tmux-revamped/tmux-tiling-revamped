#!/bin/sh
set -eu

repo="$(cd "$(dirname "$0")/.." && pwd)"
image="${REVAMPED_TEST_IMAGE:-ubuntu:26.04}"
uid="$(id -u)"

docker run --rm \
  -v "${repo}:/repo" \
  -w /repo \
  -e REVAMPED_TEST_SHELLS="${REVAMPED_TEST_SHELLS:-}" \
  -e REVAMPED_TEST_JOBS="${REVAMPED_TEST_JOBS:-}" \
  -e REVAMPED_TEST_RECORD="${REVAMPED_TEST_RECORD:-}" \
  -e REVAMPED_TEST_PACKAGES="${REVAMPED_TEST_PACKAGES:-}" \
  -e REVAMPED_TEST_UID="${uid}" \
  "${image}" \
  sh -c '
    set -eu
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq >/dev/null
    apt-get install -y -qq --no-install-recommends \
      bats dash zsh fish tmux git python3 make ca-certificates locales ${REVAMPED_TEST_PACKAGES} >/dev/null
    locale-gen pt_BR.UTF-8 en_US.UTF-8 >/dev/null
    git config --system --add safe.directory /repo
    useradd -m -o -K UID_MIN=1 -u "${REVAMPED_TEST_UID}" tester
    exec setpriv --reuid=tester --regid=tester --init-groups env HOME=/home/tester "$@"
  ' sh "$@"
