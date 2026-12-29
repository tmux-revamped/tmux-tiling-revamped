#!/bin/sh

[ -n "${TILING_REVAMPED_OPS_LOADED:-}" ] && return 0
TILING_REVAMPED_OPS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/layouts.sh
. "${REVAMPED_LIB:?}/layouts.sh"

tiling_revamped_balance() {
  case "${TILING_REVAMPED_W_layout}" in
  grid) tiling_revamped_emit select-layout tiled ;;
  deck) tiling_revamped_emit select-layout even-horizontal ;;
  monocle) : ;;
  dwindle) tiling_revamped_arrange dwindle "${TILING_REVAMPED_W_orientation:-brvc}" || return ;;
  spiral) tiling_revamped_arrange spiral "${TILING_REVAMPED_W_orientation:-brvs}" || return ;;
  main-center | main-vertical | main-horizontal) tiling_revamped_arrange "${TILING_REVAMPED_W_layout}" "" || return ;;
  *) tiling_revamped_emit select-layout even-vertical ;;
  esac
  tiling_revamped_flush || :
}

tiling_revamped_equalize() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  case "${TILING_REVAMPED_W_orientation:-brvc}" in
  *h*) tmux select-layout even-horizontal 2>/dev/null || : ;;
  *) tmux select-layout even-vertical 2>/dev/null || : ;;
  esac
}

tiling_revamped_orient() {
  tiling_revamped_window_option orientation "$1"
  TILING_REVAMPED_W_orientation="$1"
  case "${TILING_REVAMPED_W_layout}" in
  dwindle | spiral) tiling_revamped_arrange "${TILING_REVAMPED_W_layout}" "$1" || return ;;
  *) : ;;
  esac
  tiling_revamped_flush || :
}

tiling_revamped_bsp_note() {
  case "${TILING_REVAMPED_W_layout}" in
  dwindle | spiral) : ;;
  *) tiling_revamped_say "$1 acts on the dwindle and spiral layouts; apply one first" ;;
  esac
}

tiling_revamped_rotate_half() {
  tiling_revamped_rotate_half_out=""
  case "$1" in
  *t*) tiling_revamped_rotate_half_out=b ;;
  *) tiling_revamped_rotate_half_out=t ;;
  esac
  case "$1" in
  *r*) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}l" ;;
  *) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}r" ;;
  esac
  case "$1" in
  *h*) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}h" ;;
  *) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}v" ;;
  esac
  case "$1" in
  *s*) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}s" ;;
  *) tiling_revamped_rotate_half_out="${tiling_revamped_rotate_half_out}c" ;;
  esac
}

tiling_revamped_rotate() {
  tiling_revamped_bsp_note rotate
  tiling_revamped_rotate_flags="${TILING_REVAMPED_W_orientation:-brvc}"
  case "$1" in
  90 | 270)
    case "${tiling_revamped_rotate_flags}" in
    *h*) revamped_tmux_swap h v "${tiling_revamped_rotate_flags}" ;;
    *v*) revamped_tmux_swap v h "${tiling_revamped_rotate_flags}" ;;
    *) REVAMPED_TMUX_VALUE="${tiling_revamped_rotate_flags}h" ;;
    esac
    tiling_revamped_orient "${REVAMPED_TMUX_VALUE}"
    ;;
  180)
    tiling_revamped_rotate_half "${tiling_revamped_rotate_flags}"
    tiling_revamped_orient "${tiling_revamped_rotate_half_out}"
    ;;
  *) tiling_revamped_fail rotate "unknown rotation degrees: $1" ;;
  esac
}

tiling_revamped_flip() {
  tiling_revamped_bsp_note flip
  tiling_revamped_flip_flags="${TILING_REVAMPED_W_orientation:-brvc}"
  case "$1:${tiling_revamped_flip_flags}" in
  h:*l*) revamped_tmux_swap l r "${tiling_revamped_flip_flags}" ;;
  h:*) revamped_tmux_swap r l "${tiling_revamped_flip_flags}" ;;
  v:*t*) revamped_tmux_swap t b "${tiling_revamped_flip_flags}" ;;
  v:*) revamped_tmux_swap b t "${tiling_revamped_flip_flags}" ;;
  *)
    tiling_revamped_fail flip "unknown flip direction: $1"
    return 1
    ;;
  esac
  tiling_revamped_orient "${REVAMPED_TMUX_VALUE}"
}

tiling_revamped_promote() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_pane_ids
  tiling_revamped_promote_master="${TILING_REVAMPED_PANES%% *}"
  if [ "${TILING_REVAMPED_W_pane}" = "${tiling_revamped_promote_master}" ]; then
    tiling_revamped_promote_next="${TILING_REVAMPED_PANES#* }"
    tmux swap-pane -s "${tiling_revamped_promote_master}" -t "${tiling_revamped_promote_next%% *}" 2>/dev/null || :
  else
    tmux swap-pane -s "${TILING_REVAMPED_W_pane}" -t "${tiling_revamped_promote_master}" 2>/dev/null || :
  fi
  tiling_revamped_reload_and_reapply
}

tiling_revamped_circulate() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_circulate_pane="${TILING_REVAMPED_W_pane}"
  case "$1" in
  prev) tmux rotate-window -D 2>/dev/null || : ;;
  *) tmux rotate-window -U 2>/dev/null || : ;;
  esac
  tiling_revamped_reload_and_reapply || return
  tmux select-pane -t "${tiling_revamped_circulate_pane}" 2>/dev/null || :
}

tiling_revamped_autosplit() {
  if [ "${TILING_REVAMPED_W_pane_width:-0}" = 0 ] || [ -z "${TILING_REVAMPED_W_pane_width}" ]; then
    tiling_revamped_fail autosplit "could not read pane dimensions"
    return 1
  fi
  tiling_revamped_autosplit_way=-v
  [ "${TILING_REVAMPED_W_pane_width}" -le "$((TILING_REVAMPED_W_pane_height * 2))" ] || tiling_revamped_autosplit_way=-h
  tmux split-window "${tiling_revamped_autosplit_way}" -c '#{pane_current_path}' 2>/dev/null || :
}

tiling_revamped_focus_resize() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_number "${TILING_REVAMPED_S_focus_ratio}" 62 10 90
  tmux resize-pane -x "$((TILING_REVAMPED_W_width * TILING_REVAMPED_NUMBER / 100))" -y "$((TILING_REVAMPED_W_height * TILING_REVAMPED_NUMBER / 100))" 2>/dev/null || :
}

tiling_revamped_resize_edge() {
  tiling_revamped_pane_ids
  tiling_revamped_resize_edge_first="${TILING_REVAMPED_PANES%% *}"
  case "$1" in
  grow)
    tiling_revamped_emit resize-pane -t "${tiling_revamped_resize_edge_first}" -R "$2"
    tiling_revamped_emit resize-pane -t "${tiling_revamped_resize_edge_first}" -D "$2"
    ;;
  *)
    tiling_revamped_emit resize-pane -t "${tiling_revamped_resize_edge_first}" -L "$2"
    tiling_revamped_emit resize-pane -t "${tiling_revamped_resize_edge_first}" -U "$2"
    ;;
  esac
  tiling_revamped_flush || :
}

tiling_revamped_resize_master() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_number "${TILING_REVAMPED_S_resize_step}" 5 1 20
  tiling_revamped_resize_master_step="${TILING_REVAMPED_NUMBER}"
  case "${TILING_REVAMPED_W_layout}" in
  main-vertical | main-horizontal) tiling_revamped_resize_master_option=master_ratio tiling_revamped_resize_master_now="${TILING_REVAMPED_S_master_ratio}" ;;
  main-center) tiling_revamped_resize_master_option=main_center_ratio tiling_revamped_resize_master_now="${TILING_REVAMPED_S_main_center_ratio}" ;;
  *)
    tiling_revamped_resize_edge "$1" "${tiling_revamped_resize_master_step}"
    return 0
    ;;
  esac
  tiling_revamped_number "${tiling_revamped_resize_master_now}" 60 10 90
  case "$1" in
  grow) tiling_revamped_resize_master_new=$((TILING_REVAMPED_NUMBER + tiling_revamped_resize_master_step)) ;;
  *) tiling_revamped_resize_master_new=$((TILING_REVAMPED_NUMBER - tiling_revamped_resize_master_step)) ;;
  esac
  [ "${tiling_revamped_resize_master_new}" -ge 10 ] || tiling_revamped_resize_master_new=10
  [ "${tiling_revamped_resize_master_new}" -le 90 ] || tiling_revamped_resize_master_new=90
  TILING_REVAMPED_NUMBER="${tiling_revamped_resize_master_new}"
  eval "TILING_REVAMPED_S_${tiling_revamped_resize_master_option}=\${TILING_REVAMPED_NUMBER}"
  tiling_revamped_emit set-option -gq "@tiling_revamped_${tiling_revamped_resize_master_option}" "${TILING_REVAMPED_NUMBER}"
  tiling_revamped_reapply
}

tiling_revamped_swap() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  case "$1" in
  U) tiling_revamped_swap_target='{up-of}' ;;
  D) tiling_revamped_swap_target='{down-of}' ;;
  L) tiling_revamped_swap_target='{left-of}' ;;
  R) tiling_revamped_swap_target='{right-of}' ;;
  *)
    tiling_revamped_fail swap "unknown swap direction: $1"
    return 1
    ;;
  esac
  tiling_revamped_swap_near=$(tmux display-message -p -t "${tiling_revamped_swap_target}" '#{pane_id}' 2>/dev/null) || return 0
  case "${tiling_revamped_swap_near}" in
  '' | "${TILING_REVAMPED_W_pane}") return 0 ;;
  *) tiling_revamped_swap_with "${tiling_revamped_swap_near}" ;;
  esac
}

tiling_revamped_swap_with() {
  tiling_revamped_swap_with_pane="${TILING_REVAMPED_W_pane}"
  tmux swap-pane -s "${tiling_revamped_swap_with_pane}" -t "$1" 2>/dev/null || return 1
  tiling_revamped_reload_and_reapply || return
  tmux select-pane -t "${tiling_revamped_swap_with_pane}" 2>/dev/null || :
}

tiling_revamped_swap_biggest() {
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_swap_biggest_raw=$(tmux list-panes -F '#{pane_id} #{pane_width} #{pane_height}' 2>/dev/null) || return 0
  tiling_revamped_swap_biggest_id=$(printf '%s\n' "${tiling_revamped_swap_biggest_raw}" | awk '$2 * $3 > most { most = $2 * $3; id = $1 } END { print id }') || return
  case "${tiling_revamped_swap_biggest_id}" in
  '' | "${TILING_REVAMPED_W_pane}") return 0 ;;
  *) : ;;
  esac
  tmux swap-pane -s "${TILING_REVAMPED_W_pane}" -t "${tiling_revamped_swap_biggest_id}" 2>/dev/null || return 1
  tiling_revamped_reload_and_reapply
}

tiling_revamped_smart_borders() {
  tiling_revamped_on "${TILING_REVAMPED_S_smart_borders}" || return 0
  if [ "${TILING_REVAMPED_W_panes:-0}" -le 1 ]; then
    tmux set-option -wq pane-border-status off 2>/dev/null || :
    return 0
  fi
  tmux set-option -wq pane-border-status "${TILING_REVAMPED_S_border_status}" 2>/dev/null || :
}

tiling_revamped_cycle_index() {
  tiling_revamped_cycle_index_at=0 tiling_revamped_cycle_index_count=0
  for tiling_revamped_cycle_index_name in ${TILING_REVAMPED_S_cycle_layouts}; do
    [ "${tiling_revamped_cycle_index_name}" != "${TILING_REVAMPED_W_layout}" ] || tiling_revamped_cycle_index_at="${tiling_revamped_cycle_index_count}"
    tiling_revamped_cycle_index_count=$((tiling_revamped_cycle_index_count + 1))
  done
}

tiling_revamped_cycle_name() {
  tiling_revamped_cycle_name_skip="$1"
  for tiling_revamped_cycle_name_found in ${TILING_REVAMPED_S_cycle_layouts}; do
    [ "${tiling_revamped_cycle_name_skip}" -gt 0 ] || break
    tiling_revamped_cycle_name_skip=$((tiling_revamped_cycle_name_skip - 1))
  done
}

tiling_revamped_cycle() {
  set -f
  tiling_revamped_cycle_index
  set +f
  [ "${tiling_revamped_cycle_index_count}" -gt 0 ] || return 0
  case "$1" in
  prev) tiling_revamped_cycle_want=$(((tiling_revamped_cycle_index_at - 1 + tiling_revamped_cycle_index_count) % tiling_revamped_cycle_index_count)) ;;
  *) tiling_revamped_cycle_want=$(((tiling_revamped_cycle_index_at + 1) % tiling_revamped_cycle_index_count)) ;;
  esac
  set -f
  tiling_revamped_cycle_name "${tiling_revamped_cycle_want}"
  set +f
  tiling_revamped_layout "${tiling_revamped_cycle_name_found}" ""
}
