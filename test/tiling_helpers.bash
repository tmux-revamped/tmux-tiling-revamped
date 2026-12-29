#!/usr/bin/env bash

# shellcheck source=test/tmux_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tmux_helpers.bash"

export DWINDLE='0,0,99x50 100,0,100x24 100,25,49x25 150,25,50x12 150,38,24x12 175,38,25x5 175,44,12x6 188,44,12x6'
export SPIRAL='0,0,99x50 100,0,100x24 100,25,24x12 125,25,24x5 125,31,11x6 137,31,12x6 100,38,49x12 150,25,50x25'
export GRID='0,0,66x16 67,0,66x16 134,0,66x16 0,17,66x16 67,17,66x16 134,17,66x16 0,34,66x16 67,34,133x16'
export MAIN_VERTICAL='0,0,120x50 121,0,79x7 121,8,79x7 121,16,79x6 121,23,79x6 121,30,79x6 121,37,79x6 121,44,79x6'
export MAIN_HORIZONTAL='0,0,200x30 0,31,28x19 29,31,28x19 58,31,28x19 87,31,28x19 116,31,28x19 145,31,27x19 173,31,27x19'
export MAIN_CENTER='0,0,39x16 0,17,39x16 0,34,39x16 40,0,120x50 161,0,39x12 161,13,39x12 161,26,39x12 161,39,39x11'
export DECK='0,0,25x50 26,0,24x50 51,0,24x50 76,0,24x50 101,0,24x50 126,0,24x50 151,0,24x50 176,0,24x50'

tiling_setup() {
  ROOT="$(cd "${BATS_TEST_DIRNAME:?}/.." && pwd)"
  export ROOT
  export HOME="${BATS_TEST_TMPDIR:?}/home"
  STUBS="${BATS_TEST_TMPDIR}/stubs"
  export STUBS
  mkdir -p "${HOME}" "${STUBS}"
  unset KODOUGU_THEME KODOUGU_ACCENT NO_COLOR TILING_REVAMPED_THEME TILING_REVAMPED_ACCENT REVAMPED_TEST_GUM
  PATH="${STUBS}:${PATH}"
  export PATH
  HOST="${TMUX_SOCKET}-host"
  setup_tmux_server
  tmux set-option -g default-command 'exec /bin/sleep 600'
  tmux respawn-pane -k -t test:0.0 'exec /bin/sleep 600'
  export TMUX="${TMUX_SOCKET},1,0"
}

tiling_teardown() {
  command tmux -S "${HOST:?}" kill-server 2>/dev/null || :
  rm -f "${HOST}"
  teardown_tmux_server
}

tool() {
  # shellcheck disable=SC2086
  run ${REVAMPED_TEST_SHELL:-sh} "${ROOT}/bin/tiling-revamped" "$@"
}

panes() {
  local i
  for ((i = 1; i < $1; i++)); do
    tmux split-window
    tmux select-layout tiled >/dev/null
  done
  tmux select-pane -t test:0.0
}

geometry() {
  local rows
  rows=$(tmux list-panes -F '#{pane_left},#{pane_top},#{pane_width}x#{pane_height}')
  paste -sd ' ' - <<<"${rows}"
}

order() {
  local rows
  rows=$(tmux list-panes -F '#{pane_id}')
  paste -sd ' ' - <<<"${rows}"
}

window_option() {
  tmux show-option -wqv "@tiling_revamped_$1"
}

value() {
  tmux display-message -p "$@"
}

use_stubs() {
  export PATH="${STUBS}:${PATH}"
}

stub_fzf() {
  printf '%s\n' "$2" >"${STUBS}/fzf.answer"
  cat >"${STUBS}/fzf" <<STUB
#!/bin/sh
{ set +x; } 2>/dev/null
if [ "\$1" = --version ]; then echo "$1 (stub)"; exit 0; fi
printf '%s\n' "\$@" >"${STUBS}/fzf.args"
cat >"${STUBS}/fzf.input"
grep . "${STUBS}/fzf.answer" || exit 130
STUB
  chmod +x "${STUBS}/fzf"
}

spy_tmux() {
  local real
  unset -f tmux
  real=$(type -P tmux)
  cat >"${STUBS}/tmux" <<STUB
#!/bin/sh
{ set +x; } 2>/dev/null
case "\$1:\${2:-}" in
-V:*) [ -z "${1:-}" ] || { echo "tmux ${1:-}"; exit 0; } ;;
display-popup:*)
  printf '%s\\n' "\$@" >>"${STUBS}/popup"
  exit 0
  ;;
display-message:tiling-revamped:*)
  printf '%s\\n' "\$2" >>"${STUBS}/said"
  exit 0
  ;;
esac
exec "${real}" "\$@"
STUB
  chmod +x "${STUBS}/tmux"
  hash -r
}

hide() {
  local farm="${BATS_TEST_TMPDIR}/farm" dir name
  local -a dirs
  IFS=: read -r -a dirs <<<"${PATH}"
  mkdir -p "${farm}"
  for dir in "${dirs[@]}"; do
    [[ -d "${dir}" ]] || continue
    ln -s "${dir}"/* "${farm}/" 2>/dev/null || :
  done
  for name in "$@"; do
    rm -f "${farm:?}/${name}"
  done
  PATH="${farm}"
}

wait_for() {
  local delay
  for delay in 0.02 0.05 0.1 0.2 0.2 0.5 0.5 1 1 1 2 2; do
    "$@" && return 0
    sleep "${delay}"
  done
  "$@" && return 0
  printf 'timed out: %s\n' "$*"
  geometry || :
  command tmux -S "${HOST}" capture-pane -p -t host 2>/dev/null || :
  return 1
}

is() {
  local now
  now=$(tmux display-message -p "$1" 2>/dev/null)
  [[ "${now}" == "$2" ]]
}

geometry_is() {
  local now
  now=$(geometry)
  [[ "${now}" == "$1" ]]
}

order_is() {
  local now
  now=$(order)
  [[ "${now}" == "$1" ]]
}

attach_client() {
  command tmux -S "${HOST}" -f /dev/null new-session -d -s host -x 200 -y 51 \
    "env -u TMUX TERM=xterm-256color tmux -S '${TMUX_SOCKET}' attach-session -t test"
  wait_for attached
}

attached() {
  local clients
  clients=$(tmux list-clients -F x 2>/dev/null)
  [[ -n "${clients}" ]]
}

host_shows() {
  local screen
  screen=$(command tmux -S "${HOST}" capture-pane -p -t host)
  [[ "${screen}" == *"$1"* ]]
}

press() {
  command tmux -S "${HOST}" send-keys -t host "$@"
}

chord() {
  press C-b
  press "$1"
}

load_plugin() {
  local quoted
  quoted=$(printf '%s' "${1:-${ROOT}}" | sed "s/'/'\\\\''/g;s/#/##/g")
  tmux run-shell "'${quoted}/tiling-revamped.tmux'"
}
