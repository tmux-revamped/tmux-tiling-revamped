#!/bin/sh

[ -n "${TILING_REVAMPED_LAYOUTS_LOADED:-}" ] && return 0
TILING_REVAMPED_LAYOUTS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/tiling.sh
. "${REVAMPED_LIB:?}/tiling.sh"

TILING_REVAMPED_BSP='
function lead(depth,   count, far, value) {
  count = depth + 1
  far = (spiral && count % 5 > 2)
  if (count % 2 == modulo) { value = far ? spiral_lr : corner_lr } else { value = far ? spiral_tb : corner_tb }
  return value == ""
}
function leaf(i, x, y, w, h,   id) {
  id = pane[i]
  sub(/^%/, "", id)
  return w "x" h "," x "," y "," id
}
function build(i, x, y, w, h, depth,   first, part, a, b, far) {
  if (i == total) { return leaf(i, x, y, w, h) }
  first = lead(depth)
  part = (depth == 0) ? ratio : 50
  if ((depth + 1) % 2 == modulo) {
    a = int((w - 1) * part / 100)
    b = w - a - 1
    if (first) { return w "x" h "," x "," y "{" leaf(i, x, y, a, h) "," build(i + 1, x + a + 1, y, b, h, depth + 1) "}" }
    far = build(i + 1, x, y, a, h, depth + 1)
    return w "x" h "," x "," y "{" far "," leaf(i, x + a + 1, y, b, h) "}"
  }
  a = int((h - 1) * part / 100)
  b = h - a - 1
  if (first) { return w "x" h "," x "," y "[" leaf(i, x, y, w, a) "," build(i + 1, x, y + a + 1, w, b, depth + 1) "]" }
  far = build(i + 1, x, y, w, a, depth + 1)
  return w "x" h "," x "," y "[" far "," leaf(i, x, y + a + 1, w, b) "]"
}
function checksum(text,   i, sum) {
  for (i = 0; i < 128; i++) { code[sprintf("%c", i)] = i }
  sum = 0
  for (i = 1; i <= length(text); i++) { sum = (int(sum / 2) + (sum % 2) * 32768 + code[substr(text, i, 1)]) % 65536 }
  return sprintf("%04x", sum)
}
function reorder(   lo, hi, depth, i, current, target, other, wanted, at, holds) {
  lo = 0
  hi = total - 1
  for (depth = 0; depth < total; depth++) {
    if (depth == total - 1 || lead(depth)) { wanted[depth] = lo; lo++ } else { wanted[depth] = hi; hi-- }
  }
  for (i = 0; i < total; i++) { at[i] = i; holds[i] = i }
  for (i = 0; i < total; i++) {
    current = at[i]
    target = wanted[i]
    if (current == target) { continue }
    other = holds[target]
    print pane[i + 1] " " pane[other + 1]
    at[i] = target
    at[other] = current
    holds[target] = i
    holds[current] = other
  }
}
BEGIN {
  total = split(panes, pane, " ")
  corner_tb = index(flags, "t") ? "+" : ""
  spiral_tb = index(flags, "t") ? "" : "+"
  corner_lr = index(flags, "l") ? "+" : ""
  spiral_lr = index(flags, "l") ? "" : "+"
  modulo = index(flags, "h") ? 0 : 1
  body = build(1, 0, 0, width, height, 0)
  print checksum(body) "," body
  if (spiral) { reorder() }
}'

TILING_REVAMPED_CENTER='
function id(i,   value) {
  value = pane[i]
  sub(/^%/, "", value)
  return value
}
function stack(from, count, x, w,   base, extra, parts, top, i, h) {
  if (count == 1) { return w "x" height "," x ",0," id(from) }
  base = int((height - (count - 1)) / count)
  extra = height - (count - 1) - base * count
  top = 0
  for (i = 0; i < count; i++) {
    h = base + (i < extra ? 1 : 0)
    parts = parts (parts == "" ? "" : ",") w "x" h "," x "," top "," id(from + i)
    top += h + 1
  }
  return w "x" height "," x ",0[" parts "]"
}
function checksum(text,   i, sum) {
  for (i = 0; i < 128; i++) { code[sprintf("%c", i)] = i }
  sum = 0
  for (i = 1; i <= length(text); i++) { sum = (int(sum / 2) + (sum % 2) * 32768 + code[substr(text, i, 1)]) % 65536 }
  return sprintf("%04x", sum)
}
BEGIN {
  total = split(panes, pane, " ")
  main = int(width * ratio / 100)
  if (total == 2) {
    body = width "x" height ",0,0{" main "x" height ",0,0," id(1) "," (width - main - 1) "x" height "," (main + 1) ",0," id(2) "}"
  } else {
    left = int((total - 1) / 2)
    side = width - main
    left_width = int((side - 2) / 2)
    body = width "x" height ",0,0{" stack(2, left, 0, left_width) "," main "x" height "," (left_width + 1) ",0," id(1) "," stack(2 + left, total - 1 - left, left_width + main + 2, side - left_width - 2) "}"
  }
  print checksum(body) "," body
}'

tiling_revamped_bsp_string() {
  awk -v panes="${TILING_REVAMPED_PANES}" -v flags="$1" -v spiral="$2" -v width="${TILING_REVAMPED_W_width}" -v height="${TILING_REVAMPED_W_height}" -v ratio="$3" "${TILING_REVAMPED_BSP}"
}

tiling_revamped_center_string() {
  awk -v panes="${TILING_REVAMPED_PANES}" -v width="${TILING_REVAMPED_W_width}" -v height="${TILING_REVAMPED_W_height}" -v ratio="$1" "${TILING_REVAMPED_CENTER}"
}

tiling_revamped_arrange_bsp() {
  tiling_revamped_number "${TILING_REVAMPED_S_split_ratio}" 50 20 80
  tiling_revamped_arrange_bsp_spiral=0
  [ "$1" != spiral ] || tiling_revamped_arrange_bsp_spiral=1
  tiling_revamped_arrange_bsp_out=$(tiling_revamped_bsp_string "$2" "${tiling_revamped_arrange_bsp_spiral}" "${TILING_REVAMPED_NUMBER}") || return
  tiling_revamped_arrange_bsp_first=1
  while IFS=' ' read -r tiling_revamped_arrange_bsp_a tiling_revamped_arrange_bsp_b; do
    if [ "${tiling_revamped_arrange_bsp_first}" = 1 ]; then
      tiling_revamped_emit select-layout "${tiling_revamped_arrange_bsp_a}"
      tiling_revamped_arrange_bsp_first=0
      continue
    fi
    tiling_revamped_emit swap-pane -d -s "${tiling_revamped_arrange_bsp_a}" -t "${tiling_revamped_arrange_bsp_b}"
  done <<OUT
${tiling_revamped_arrange_bsp_out}
OUT
  tiling_revamped_emit select-pane -t "${TILING_REVAMPED_W_pane}"
}

tiling_revamped_arrange_center() {
  tiling_revamped_number "${TILING_REVAMPED_S_main_center_ratio}" 60 20 90
  tiling_revamped_arrange_center_out=$(tiling_revamped_center_string "${TILING_REVAMPED_NUMBER}") || return
  tiling_revamped_emit select-layout "${tiling_revamped_arrange_center_out}"
  tiling_revamped_emit select-pane -t "${TILING_REVAMPED_W_pane}"
}

tiling_revamped_arrange_main() {
  tiling_revamped_number "${TILING_REVAMPED_S_master_ratio}" 60 20 90
  tiling_revamped_emit select-layout "$1"
  if [ "$1" = main-vertical ]; then
    tiling_revamped_emit resize-pane -t "${TILING_REVAMPED_PANES%% *}" -x "$((TILING_REVAMPED_W_width * TILING_REVAMPED_NUMBER / 100))"
    return 0
  fi
  tiling_revamped_emit resize-pane -t "${TILING_REVAMPED_PANES%% *}" -y "$((TILING_REVAMPED_W_height * TILING_REVAMPED_NUMBER / 100))"
}

tiling_revamped_arrange() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  case "$1" in
  grid) tiling_revamped_emit select-layout tiled ;;
  deck) tiling_revamped_emit select-layout even-horizontal ;;
  *)
    tiling_revamped_pane_ids
    case "$1" in
    dwindle | spiral) tiling_revamped_arrange_bsp "$1" "$2" || return ;;
    main-center) tiling_revamped_arrange_center || return ;;
    *) tiling_revamped_arrange_main "$1" ;;
    esac
    ;;
  esac
}

tiling_revamped_stack_push() {
  TILING_REVAMPED_STACK="$1${2:+|$2}"
  tiling_revamped_stack_push_rest="${TILING_REVAMPED_STACK}|"
  tiling_revamped_stack_push_out="" tiling_revamped_stack_push_count=0
  while [ -n "${tiling_revamped_stack_push_rest}" ] && [ "${tiling_revamped_stack_push_count}" -lt "${TILING_REVAMPED_UNDO_DEPTH}" ]; do
    tiling_revamped_stack_push_out="${tiling_revamped_stack_push_out}${tiling_revamped_stack_push_out:+|}${tiling_revamped_stack_push_rest%%|*}"
    tiling_revamped_stack_push_rest="${tiling_revamped_stack_push_rest#*|}"
    tiling_revamped_stack_push_count=$((tiling_revamped_stack_push_count + 1))
  done
  TILING_REVAMPED_STACK="${tiling_revamped_stack_push_out}"
}

tiling_revamped_entry() {
  TILING_REVAMPED_ENTRY=""
  [ -z "${TILING_REVAMPED_W_layout}" ] || TILING_REVAMPED_ENTRY="${TILING_REVAMPED_W_layout}:${TILING_REVAMPED_W_orientation:-brvc}"
}

tiling_revamped_remember() {
  [ "${TILING_REVAMPED_REPLAYING}${TILING_REVAMPED_AUTOMATIC}" = 00 ] || return 0
  tiling_revamped_entry
  [ -n "${TILING_REVAMPED_ENTRY}" ] || return 0
  [ "${TILING_REVAMPED_W_history%%|*}" != "${TILING_REVAMPED_ENTRY}" ] || return 0
  tiling_revamped_stack_push "${TILING_REVAMPED_ENTRY}" "${TILING_REVAMPED_W_history}"
  TILING_REVAMPED_W_history="${TILING_REVAMPED_STACK}" TILING_REVAMPED_W_redo=""
  tiling_revamped_window_option layout_history "${TILING_REVAMPED_STACK}"
  tiling_revamped_window_option layout_redo ""
}

tiling_revamped_record() {
  [ "$1" = "${TILING_REVAMPED_W_layout}" ] || tiling_revamped_remember
  tiling_revamped_window_option layout "$1"
  TILING_REVAMPED_W_layout="$1"
}

tiling_revamped_stored_flags() {
  case "$1:$2" in
  dwindle:*c* | spiral:*s*) TILING_REVAMPED_FLAGS="$2" ;;
  dwindle:*s*)
    revamped_tmux_swap s c "$2"
    TILING_REVAMPED_FLAGS="${REVAMPED_TMUX_VALUE}"
    ;;
  spiral:*c*)
    revamped_tmux_swap c s "$2"
    TILING_REVAMPED_FLAGS="${REVAMPED_TMUX_VALUE}"
    ;;
  dwindle:*) TILING_REVAMPED_FLAGS="$2c" ;;
  *) TILING_REVAMPED_FLAGS="$2s" ;;
  esac
}

tiling_revamped_apply_bsp() {
  tiling_revamped_apply_bsp_flags="${2:-${TILING_REVAMPED_W_orientation:-${TILING_REVAMPED_S_default_orientation}}}"
  tiling_revamped_record "$1"
  if [ "${TILING_REVAMPED_REPLAYING}" = 0 ]; then
    tiling_revamped_stored_flags "$1" "${tiling_revamped_apply_bsp_flags}"
    tiling_revamped_window_option orientation "${TILING_REVAMPED_FLAGS}"
    TILING_REVAMPED_W_orientation="${TILING_REVAMPED_FLAGS}"
  fi
  tiling_revamped_arrange "$1" "${tiling_revamped_apply_bsp_flags}"
}

tiling_revamped_apply_monocle() {
  if [ "${TILING_REVAMPED_W_zoomed}" = 1 ]; then
    tiling_revamped_record "${TILING_REVAMPED_W_monocle_prev:-dwindle}"
  else
    case "${TILING_REVAMPED_W_layout}" in
    '' | monocle) : ;;
    *) tiling_revamped_window_option monocle_prev_layout "${TILING_REVAMPED_W_layout}" ;;
    esac
    tiling_revamped_record monocle
  fi
  tiling_revamped_emit resize-pane -Z
}

tiling_revamped_layout() {
  case "$1" in
  dwindle | spiral) tiling_revamped_apply_bsp "$1" "${2:-}" || return ;;
  grid | deck | main-center | main-vertical | main-horizontal)
    tiling_revamped_record "$1"
    tiling_revamped_arrange "$1" "" || return
    ;;
  monocle) tiling_revamped_apply_monocle ;;
  *)
    tiling_revamped_fail tiling "unknown layout: $1"
    return 1
    ;;
  esac
  tiling_revamped_flush || :
}

tiling_revamped_reapply() {
  case "${TILING_REVAMPED_W_layout}" in
  dwindle | spiral) tiling_revamped_arrange "${TILING_REVAMPED_W_layout}" "${TILING_REVAMPED_W_orientation:-brvc}" || return ;;
  grid | deck | main-center | main-vertical | main-horizontal) tiling_revamped_arrange "${TILING_REVAMPED_W_layout}" "" || return ;;
  *) : ;;
  esac
  tiling_revamped_flush || :
}

tiling_revamped_reload_and_reapply() {
  tiling_revamped_load || return
  tiling_revamped_reapply
}

tiling_revamped_replay() {
  case "$1" in
  undo) tiling_revamped_replay_from="${TILING_REVAMPED_W_history}" tiling_revamped_replay_take=layout_history tiling_revamped_replay_give=layout_redo tiling_revamped_replay_other="${TILING_REVAMPED_W_redo}" ;;
  *) tiling_revamped_replay_from="${TILING_REVAMPED_W_redo}" tiling_revamped_replay_take=layout_redo tiling_revamped_replay_give=layout_history tiling_revamped_replay_other="${TILING_REVAMPED_W_history}" ;;
  esac
  if [ -z "${tiling_revamped_replay_from}" ]; then
    tiling_revamped_say "nothing to $1 in this window"
    return 0
  fi
  tiling_revamped_replay_entry="${tiling_revamped_replay_from%%|*}"
  tiling_revamped_replay_rest="${tiling_revamped_replay_from#"${tiling_revamped_replay_entry}"}"
  tiling_revamped_window_option "${tiling_revamped_replay_take}" "${tiling_revamped_replay_rest#|}"
  tiling_revamped_replay_run "${tiling_revamped_replay_entry%%:*}" "${tiling_revamped_replay_entry#*:}"
}

tiling_revamped_replay_run() {
  if [ -z "$1" ]; then
    tiling_revamped_flush || :
    return 0
  fi
  case " ${TILING_REVAMPED_LAYOUTS}  " in
  *" $1 "*) : ;;
  *)
    tiling_revamped_flush || :
    return 1
    ;;
  esac
  tiling_revamped_entry
  if [ -n "${TILING_REVAMPED_ENTRY}" ]; then
    tiling_revamped_stack_push "${TILING_REVAMPED_ENTRY}" "${tiling_revamped_replay_other}"
    tiling_revamped_window_option "${tiling_revamped_replay_give}" "${TILING_REVAMPED_STACK}"
  fi
  tiling_revamped_window_option orientation "$2"
  TILING_REVAMPED_W_orientation="$2" TILING_REVAMPED_REPLAYING=1
  tiling_revamped_layout "$1" "$2"
}
