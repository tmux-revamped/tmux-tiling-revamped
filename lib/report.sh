#!/bin/sh

[ -n "${TILING_REVAMPED_REPORT_LOADED:-}" ] && return 0
TILING_REVAMPED_REPORT_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/pickers.sh
. "${REVAMPED_LIB:?}/pickers.sh"

TILING_REVAMPED_HELP_ROWS='Dwindle layout|dwindle
Spiral layout|spiral
Main-vertical layout|main_vertical
Main-horizontal layout|main_horizontal
Balance panes|balance
Equalize panes|equalize
Promote to master|promote
Rotate layout|rotate
Flip layout|flip
Circulate panes|circulate
Autosplit|autotile
Cycle layout|cycle
Grow master|master_grow
Shrink master|master_shrink
Toggle sync|sync
Mark pane|mark
Jump to mark|jump
Scratchpad|scratchpad
Layout picker|pick_layout
Swap with biggest|swap_biggest
Undo layout|undo
Redo layout|redo
Jump to any pane|pane_jump
Focus back|focus_back
Focus forward|focus_forward
This overlay|help'

tiling_revamped_icon() {
  case "$1" in
  dwindle) printf '%b' '\0342\0227\0247' ;;
  spiral) printf '%b' '\0342\0227\0211' ;;
  grid) printf '%b' '\0342\0226\0246' ;;
  main-vertical) printf '%b' '\0342\0226\0214' ;;
  main-horizontal) printf '%b' '\0342\0226\0200' ;;
  main-center) printf '%b' '\0342\0226\0243' ;;
  monocle) printf '%b' '\0342\0227\0217' ;;
  deck) printf '%b' '\0342\0226\0244' ;;
  *) : ;;
  esac
}

tiling_revamped_status() {
  [ -n "${TILING_REVAMPED_W_layout}" ] || return 0
  tiling_revamped_status_icon=$(tiling_revamped_icon "${TILING_REVAMPED_W_layout}") || return
  printf '%s%s\n' "${tiling_revamped_status_icon}${tiling_revamped_status_icon:+ }" "${TILING_REVAMPED_W_layout}"
}

tiling_revamped_orientation_words() {
  case "$1" in
  *t*) tiling_revamped_words=top ;;
  *) tiling_revamped_words=bottom ;;
  esac
  case "$1" in
  *l*) tiling_revamped_words="${tiling_revamped_words}-left" ;;
  *) tiling_revamped_words="${tiling_revamped_words}-right" ;;
  esac
  case "$1" in
  *h*) tiling_revamped_words="${tiling_revamped_words}, horizontal" ;;
  *) tiling_revamped_words="${tiling_revamped_words}, vertical" ;;
  esac
  case "$1" in
  *s*) tiling_revamped_words="${tiling_revamped_words}, spiral" ;;
  *) tiling_revamped_words="${tiling_revamped_words}, corner" ;;
  esac
}

tiling_revamped_depth() {
  tiling_revamped_depth_count=0 tiling_revamped_depth_rest="${1:+$1|}"
  while [ -n "${tiling_revamped_depth_rest}" ]; do
    tiling_revamped_depth_rest="${tiling_revamped_depth_rest#*|}"
    tiling_revamped_depth_count=$((tiling_revamped_depth_count + 1))
  done
}

tiling_revamped_info() {
  tiling_revamped_info_flags="${TILING_REVAMPED_W_orientation:-brvc}"
  tiling_revamped_orientation_words "${tiling_revamped_info_flags}"
  tiling_revamped_depth "${TILING_REVAMPED_W_history}"
  if [ -n "$1" ]; then
    printf '{"layout":"%s","panes":%s,"orientation":"%s","master":"%s","split":"%s","undo":%s}\n' \
      "${TILING_REVAMPED_W_layout}" "${TILING_REVAMPED_W_panes:-0}" "${tiling_revamped_info_flags}" "${TILING_REVAMPED_S_master_ratio}" "${TILING_REVAMPED_S_split_ratio}" "${tiling_revamped_depth_count}"
    return 0
  fi
  printf '%-12s %s\n' "Layout:" "${TILING_REVAMPED_W_layout:-(none)}" "Panes:" "${TILING_REVAMPED_W_panes:-0}" \
    "Orientation:" "${tiling_revamped_info_flags} (${tiling_revamped_words})" "Master:" "${TILING_REVAMPED_S_master_ratio}%" \
    "BSP split:" "${TILING_REVAMPED_S_split_ratio}%" "Undo depth:" "${tiling_revamped_depth_count}"
}

tiling_revamped_validate() {
  case "${TILING_REVAMPED_W_layout}" in
  '' | monocle) return 0 ;;
  *) : ;;
  esac
  [ "${TILING_REVAMPED_W_panes:-0}" -le 1 ] || return 0
  if [ "$1" = fix ]; then
    tmux set-option -wq @tiling_revamped_layout "" 2>/dev/null || :
    revamped_log_error validate "cleared stale layout '${TILING_REVAMPED_W_layout}' (only 1 pane remains)"
  fi
  return 1
}

tiling_revamped_restore_one() {
  (
    export TMUX_PANE="$2"
    tmux select-window -t "$1" 2>/dev/null || exit 0
    tiling_revamped_load || exit
    TILING_REVAMPED_AUTOMATIC=1
    tiling_revamped_reapply
  )
}

tiling_revamped_restore() {
  tiling_revamped_restore_list=$(tmux list-windows -a -F '#{window_id} #{pane_id} #{window_active}' 2>/dev/null) || return 0
  while IFS=' ' read -r tiling_revamped_restore_window tiling_revamped_restore_pane tiling_revamped_restore_active; do
    [ -z "${tiling_revamped_restore_window}" ] || tiling_revamped_restore_one "${tiling_revamped_restore_window}" "${tiling_revamped_restore_pane}"
  done <<LIST
${tiling_revamped_restore_list}
LIST
  while IFS=' ' read -r tiling_revamped_restore_window tiling_revamped_restore_pane tiling_revamped_restore_active; do
    [ "${tiling_revamped_restore_active}" != 1 ] || tmux select-window -t "${tiling_revamped_restore_window}" 2>/dev/null || :
  done <<LIST
${tiling_revamped_restore_list}
LIST
}

tiling_revamped_help_lines() {
  tiling_revamped_help_published=$(revamped_tmux_get @tiling_revamped_bindings) || tiling_revamped_help_published=""
  revamped_tmux_unword "${tiling_revamped_help_published}" || return
  tiling_revamped_help_published="${REVAMPED_TMUX_VALUE}"
  while IFS='|' read -r tiling_revamped_help_label tiling_revamped_help_owner; do
    eval "tiling_revamped_help_key=\${TILING_REVAMPED_S_key_${tiling_revamped_help_owner}}"
    [ -z "${tiling_revamped_help_published}" ] || tiling_revamped_help_find "${tiling_revamped_help_owner}"
    [ -z "${tiling_revamped_help_key}" ] || printf '%-7s %s\n' "${tiling_revamped_help_key}" "${tiling_revamped_help_label}"
  done <<ROWS
${TILING_REVAMPED_HELP_ROWS}
ROWS
}

tiling_revamped_help_find() {
  tiling_revamped_help_key=""
  while IFS='	' read -r tiling_revamped_find_owner tiling_revamped_find_key; do
    [ "${tiling_revamped_find_owner}" != "$1" ] || tiling_revamped_help_key="${tiling_revamped_find_key}"
  done <<PUBLISHED
${tiling_revamped_help_published}
PUBLISHED
}

tiling_revamped_help_overlay() {
  if ! tiling_revamped_tmux_supported; then
    tiling_revamped_say "help overlay needs tmux 3.2+"
    return 0
  fi
  tiling_revamped_command help-popup
  tmux display-popup -E -w "${TILING_REVAMPED_S_help_width}" -h "${TILING_REVAMPED_S_help_height}" "${TILING_REVAMPED_COMMAND}" 2>/dev/null || :
}

tiling_revamped_help_popup() {
  tiling_revamped_popup_body=$(tiling_revamped_help_lines) || return
  tiling_revamped_popup_conflicts=$(revamped_tmux_get @tiling_revamped_conflicts) || tiling_revamped_popup_conflicts=""
  [ -z "${tiling_revamped_popup_conflicts}" ] || tiling_revamped_popup_body="${tiling_revamped_popup_body}

Key conflicts: ${tiling_revamped_popup_conflicts}"
  if revamped_ui_out; then
    revamped_ui_header
    revamped_gum style --border rounded --border-foreground "${REVAMPED_UI_ACCENT}" --padding "0 1" -- "${tiling_revamped_popup_body}"
  else
    printf '%s\n%s\n' "tiling-revamped keybindings" "${tiling_revamped_popup_body}"
  fi
  printf '\nPress Enter to close\n'
  IFS= read -r _ || :
}
