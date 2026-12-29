#!/bin/sh

[ -n "${TILING_REVAMPED_FEATURES_LOADED:-}" ] && return 0
TILING_REVAMPED_FEATURES_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/ops.sh
. "${REVAMPED_LIB:?}/ops.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"

tiling_revamped_name() {
  tiling_revamped_name_clean=$(printf '%s' "$1" | LC_ALL=C tr -cd 'A-Za-z0-9_-') || tiling_revamped_name_clean=""
}

tiling_revamped_marks_split() {
  tiling_revamped_marks_split_raw=$(revamped_tmux_get @tiling_revamped_marks) || tiling_revamped_marks_split_raw=""
  TILING_REVAMPED_MARKS="" TILING_REVAMPED_TARGET=""
  tiling_revamped_marks_split_rest="${tiling_revamped_marks_split_raw};"
  while [ -n "${tiling_revamped_marks_split_rest}" ]; do
    tiling_revamped_marks_split_one="${tiling_revamped_marks_split_rest%%;*}"
    tiling_revamped_marks_split_rest="${tiling_revamped_marks_split_rest#*;}"
    case "${tiling_revamped_marks_split_one}" in
    '') : ;;
    "$1":*) TILING_REVAMPED_TARGET="${tiling_revamped_marks_split_one##*:}" ;;
    *) TILING_REVAMPED_MARKS="${TILING_REVAMPED_MARKS}${TILING_REVAMPED_MARKS:+;}${tiling_revamped_marks_split_one}" ;;
    esac
  done
}

tiling_revamped_mark() {
  if [ -z "$1" ]; then
    tiling_revamped_fail marks "mark needs a name"
    return 1
  fi
  tiling_revamped_name "$1"
  [ -n "${tiling_revamped_name_clean}" ] || return 1
  tiling_revamped_marks_split "${tiling_revamped_name_clean}"
  tiling_revamped_emit set-option -gq @tiling_revamped_marks "${TILING_REVAMPED_MARKS}${TILING_REVAMPED_MARKS:+;}${tiling_revamped_name_clean}:${TILING_REVAMPED_W_pane}"
  tiling_revamped_emit set-option -pq @tiling_revamped_mark "${tiling_revamped_name_clean}"
  tiling_revamped_flush
}

tiling_revamped_mark_input() {
  tiling_revamped_mark_input_name=$(revamped_tmux_get @tiling_revamped_mark_input) || return
  tiling_revamped_mark "${tiling_revamped_mark_input_name}"
}

tiling_revamped_unmark() {
  tiling_revamped_unmark_name="$1"
  if [ -z "${tiling_revamped_unmark_name}" ]; then
    tiling_revamped_unmark_name=$(revamped_tmux_get_pane @tiling_revamped_mark) || return
    [ -n "${tiling_revamped_unmark_name}" ] || return 0
    tiling_revamped_emit set-option -pq @tiling_revamped_mark ""
  fi
  tiling_revamped_marks_split "${tiling_revamped_unmark_name}"
  tiling_revamped_emit set-option -gq @tiling_revamped_marks "${TILING_REVAMPED_MARKS}"
  tiling_revamped_flush || return
  [ -z "${TILING_REVAMPED_TARGET}" ] || tmux set-option -pq -t "${TILING_REVAMPED_TARGET}" @tiling_revamped_mark "" 2>/dev/null || :
}

tiling_revamped_jump() {
  if [ -z "$1" ]; then
    tiling_revamped_mark_picker
    return
  fi
  tiling_revamped_marks_split "$1"
  if [ -z "${TILING_REVAMPED_TARGET}" ]; then
    tiling_revamped_fail marks "mark not found: $1"
    return 1
  fi
  tmux select-pane -t "${TILING_REVAMPED_TARGET}" 2>/dev/null || :
}

tiling_revamped_mark_picker() {
  if ! revamped_has_command fzf; then
    tiling_revamped_say "fzf is not installed, and picking a mark needs it"
    tiling_revamped_fail marks "no mark name given and fzf is not installed"
    return 1
  fi
  tiling_revamped_mark_picker_marks=$(revamped_tmux_get @tiling_revamped_marks) || return
  if [ -z "${tiling_revamped_mark_picker_marks}" ]; then
    tiling_revamped_say "no pane is marked yet"
    return 0
  fi
  tiling_revamped_command jump-pick
  tmux display-popup -E "${TILING_REVAMPED_COMMAND}" 2>/dev/null || :
}

tiling_revamped_jump_pick() {
  tiling_revamped_jump_pick_marks=$(revamped_tmux_get @tiling_revamped_marks) || return
  [ -n "${tiling_revamped_jump_pick_marks}" ] || return 0
  tiling_revamped_jump_pick_names=$(printf '%s\n' "${tiling_revamped_jump_pick_marks}" | awk 'BEGIN { RS = ";" } { sub(/\n$/, ""); sub(/:.*/, ""); if ($0 != "") print }') || return
  tiling_revamped_jump_pick_name=$(printf '%s\n' "${tiling_revamped_jump_pick_names}" | fzf --no-preview --prompt="Jump to mark: " --height=10) || return 0
  [ -z "${tiling_revamped_jump_pick_name}" ] || tiling_revamped_jump "${tiling_revamped_jump_pick_name}"
}

tiling_revamped_preset() {
  case "$1" in
  save) tiling_revamped_preset_save "$2" ;;
  apply) tiling_revamped_preset_apply "$2" ;;
  *)
    tiling_revamped_fail tiling "unknown preset command: $1"
    return 1
    ;;
  esac
}

tiling_revamped_preset_save() {
  if [ -z "$1" ]; then
    tiling_revamped_fail presets "preset save needs a name"
    return 1
  fi
  tiling_revamped_name "$1"
  [ -n "${tiling_revamped_name_clean}" ] || return 1
  tmux set-option -gq "@tiling_revamped_preset_${tiling_revamped_name_clean}" "${TILING_REVAMPED_W_layout}:${TILING_REVAMPED_W_orientation:-brvc}:${TILING_REVAMPED_S_main_center_ratio}" 2>/dev/null
}

tiling_revamped_preset_apply() {
  if [ -z "$1" ]; then
    if ! revamped_has_command fzf; then
      tiling_revamped_fail presets "no preset name given and fzf is not installed"
      return 1
    fi
    tiling_revamped_command preset-pick
    tmux display-popup -E "${TILING_REVAMPED_COMMAND}" 2>/dev/null || :
    return 0
  fi
  tiling_revamped_preset_value=$(revamped_tmux_get "@tiling_revamped_preset_$1") || return
  if [ -z "${tiling_revamped_preset_value}" ]; then
    tiling_revamped_fail presets "preset not found: $1"
    return 1
  fi
  tiling_revamped_preset_load "${tiling_revamped_preset_value}"
}

tiling_revamped_preset_load() {
  IFS=: read -r tiling_revamped_preset_layout tiling_revamped_preset_flags tiling_revamped_preset_ratio <<VALUE
$1
VALUE
  if [ -n "${tiling_revamped_preset_ratio}" ]; then
    TILING_REVAMPED_S_main_center_ratio="${tiling_revamped_preset_ratio}"
    tiling_revamped_emit set-option -gq @tiling_revamped_main_center_ratio "${tiling_revamped_preset_ratio}"
  fi
  if [ -n "${tiling_revamped_preset_flags}" ]; then
    TILING_REVAMPED_W_orientation="${tiling_revamped_preset_flags}"
    tiling_revamped_window_option orientation "${tiling_revamped_preset_flags}"
  fi
  tiling_revamped_layout "${tiling_revamped_preset_layout}" ""
}

tiling_revamped_preset_names() {
  tiling_revamped_preset_names_raw=$(tmux show-options -g 2>/dev/null) || tiling_revamped_preset_names_raw=""
  printf '%s\n' "${tiling_revamped_preset_names_raw}" | sed -n 's/^@tiling_revamped_preset_\([^ ]*\).*/\1/p'
}

tiling_revamped_preset_pick() {
  tiling_revamped_preset_pick_names=$(tiling_revamped_preset_names) || return
  tiling_revamped_preset_pick_name=$(printf '%s\n' "${tiling_revamped_preset_pick_names}" | fzf --no-preview --prompt="Apply preset: " --height=10) || return 0
  [ -z "${tiling_revamped_preset_pick_name}" ] || tiling_revamped_preset_apply "${tiling_revamped_preset_pick_name}"
}

tiling_revamped_scratchpad() {
  tiling_revamped_name "$1"
  tiling_revamped_scratchpad_run="tmux new-session -A -s '_scratch_${tiling_revamped_name_clean:-default}'"
  if [ -n "$2" ]; then
    tiling_revamped_quote "$2"
    tiling_revamped_scratchpad_run="${tiling_revamped_scratchpad_run} ${REVAMPED_TMUX_VALUE}"
  fi
  tmux display-popup -E -w "${TILING_REVAMPED_S_scratch_width}" -h "${TILING_REVAMPED_S_scratch_height}" "${tiling_revamped_scratchpad_run}" 2>/dev/null || :
}

tiling_revamped_workspace_number() {
  case "$1" in
  '' | *[!0-9]*)
    tiling_revamped_fail workspaces "invalid workspace number: $1"
    return 1
    ;;
  *) : ;;
  esac
}

tiling_revamped_workspace() {
  tiling_revamped_workspace_number "$1" || return
  tmux set-option -gq @tiling_revamped_last_window "${TILING_REVAMPED_W_window}" 2>/dev/null || :
  tmux select-window -t ":$1" 2>/dev/null && return 0
  tmux new-window -t ":$1" 2>/dev/null || return 1
}

tiling_revamped_move_to_workspace() {
  tiling_revamped_workspace_number "$1" || return
  [ -n "${TILING_REVAMPED_W_pane}" ] || return 1
  if ! tmux select-window -t ":$1" 2>/dev/null; then
    tmux new-window -d -t ":$1" 2>/dev/null || return 1
  fi
  tmux join-pane -t ":$1" -s "${TILING_REVAMPED_W_pane}" 2>/dev/null || return 1
  tmux select-window -t ":$1" 2>/dev/null || :
}

tiling_revamped_back_and_forth() {
  tiling_revamped_back_last=$(revamped_tmux_get @tiling_revamped_last_window) || return
  case "${tiling_revamped_back_last}" in
  '' | "${TILING_REVAMPED_W_window}") return 0 ;;
  *) : ;;
  esac
  tmux set-option -gq @tiling_revamped_last_window "${TILING_REVAMPED_W_window}" 2>/dev/null || :
  tmux select-window -t "${tiling_revamped_back_last}" 2>/dev/null || return 1
}

tiling_revamped_focus_note() {
  tiling_revamped_on "${TILING_REVAMPED_S_focus_history}" || tiling_revamped_say "focus history is off; set @tiling_revamped_focus_history to 1"
}

tiling_revamped_focus_read() {
  tiling_revamped_focus_raw=$(tmux display-message -p '#{@tiling_revamped_focus_nav}/#{@tiling_revamped_focus_pos}/#{@tiling_revamped_focus_stack}' 2>/dev/null) || tiling_revamped_focus_raw="//"
  IFS=/ read -r tiling_revamped_focus_nav tiling_revamped_focus_pos tiling_revamped_focus_stack <<RAW
${tiling_revamped_focus_raw}
RAW
}

tiling_revamped_focus_record() {
  tiling_revamped_focus_read
  if [ "${tiling_revamped_focus_nav}" = 1 ]; then
    tmux set-option -wq @tiling_revamped_focus_nav 0 2>/dev/null || :
    return 0
  fi
  [ -n "${TILING_REVAMPED_W_pane}" ] || return 0
  tiling_revamped_number "${TILING_REVAMPED_S_focus_max}" 20 2 500
  tiling_revamped_focus_kept=$(printf '%s\n' "${tiling_revamped_focus_stack}" | awk -v pos="${tiling_revamped_focus_pos:--1}" -v pane="${TILING_REVAMPED_W_pane}" -v most="${TILING_REVAMPED_NUMBER}" '
    {
      count = split($0, id, " ")
      if (pos ~ /^[0-9]+$/ && pos + 1 < count) { count = pos + 1 }
      if (count > 0 && id[count] == pane) { exit 3 }
      id[++count] = pane
      first = (count > most) ? count - most + 1 : 1
      for (i = first; i <= count; i++) { out = out (out == "" ? "" : " ") id[i] }
      print out
    }
  ') || return 0
  tiling_revamped_focus_count "${tiling_revamped_focus_kept}"
  tiling_revamped_window_option focus_stack "${tiling_revamped_focus_kept}"
  tiling_revamped_window_option focus_pos "$((tiling_revamped_focus_total - 1))"
  tiling_revamped_flush
}

tiling_revamped_focus_count() {
  tiling_revamped_focus_total=0
  for tiling_revamped_focus_one in $1; do
    tiling_revamped_focus_total=$((tiling_revamped_focus_total + ${tiling_revamped_focus_one:+1}))
  done
}

tiling_revamped_focus_step() {
  tiling_revamped_focus_note
  tiling_revamped_focus_read
  case "${tiling_revamped_focus_pos}" in
  '' | *[!0-9]*) return 0 ;;
  *) : ;;
  esac
  tiling_revamped_pane_ids
  tiling_revamped_focus_found=$(printf '%s\n' "${tiling_revamped_focus_stack}" | awk -v pos="${tiling_revamped_focus_pos}" -v way="$1" -v alive=" ${TILING_REVAMPED_PANES} " '
    {
      count = split($0, id, " ")
      for (i = pos + way; i >= 0 && i < count; i += way) {
        if (index(alive, " " id[i + 1] " ")) { print i " " id[i + 1]; exit }
      }
    }
  ') || return 0
  [ -n "${tiling_revamped_focus_found}" ] || return 0
  tiling_revamped_window_option focus_nav 1
  tiling_revamped_emit select-pane -t "${tiling_revamped_focus_found#* }"
  tiling_revamped_window_option focus_pos "${tiling_revamped_focus_found%% *}"
  tiling_revamped_flush
}

tiling_revamped_dynamic_resolve() {
  tiling_revamped_dynamic_best=-1 TILING_REVAMPED_DYNAMIC=""
  for tiling_revamped_dynamic_pair in ${TILING_REVAMPED_S_dynamic_layout}; do
    tiling_revamped_dynamic_at="${tiling_revamped_dynamic_pair%%:*}"
    tiling_revamped_dynamic_name="${tiling_revamped_dynamic_pair##*:}"
    case "${tiling_revamped_dynamic_at}" in
    '' | *[!0-9]*) continue ;;
    *) : ;;
    esac
    case "${tiling_revamped_dynamic_name}" in
    '' | "${tiling_revamped_dynamic_at}") continue ;;
    *) : ;;
    esac
    if [ "${tiling_revamped_dynamic_at}" -le "$1" ] && [ "${tiling_revamped_dynamic_at}" -gt "${tiling_revamped_dynamic_best}" ]; then
      tiling_revamped_dynamic_best="${tiling_revamped_dynamic_at}" TILING_REVAMPED_DYNAMIC="${tiling_revamped_dynamic_name}"
    fi
  done
}

tiling_revamped_dynamic() {
  set -f
  tiling_revamped_dynamic_resolve "${TILING_REVAMPED_W_panes:-0}"
  set +f
  [ -z "${TILING_REVAMPED_DYNAMIC}" ] || tiling_revamped_layout "${TILING_REVAMPED_DYNAMIC}" ""
}

tiling_revamped_app_resolve() {
  TILING_REVAMPED_ACTION=$(TILING_REVAMPED_RULES="${TILING_REVAMPED_S_app_rules}" TILING_REVAMPED_TEXT="$1" awk '
    function regex(glob, out, i, c, inside) {
      out = "^"
      for (i = 1; i <= length(glob); i++) {
        c = substr(glob, i, 1)
        if (inside) {
          out = out c
          if (c == "]") inside = 0
        } else if (c == "*") out = out ".*"
        else if (c == "?") out = out "."
        else if (c == "[" && index(substr(glob, i + 1), "]")) {
          inside = 1
          out = out c
          if (substr(glob, i + 1, 1) == "!") {
            out = out "^"
            i++
          }
        } else if (c == "^" || c == "\\") out = out "\\" c
        else if (index(".$+(){}|[", c)) out = out "[" c "]"
        else out = out c
      }
      return out "$"
    }
    BEGIN {
      count = split(ENVIRON["TILING_REVAMPED_RULES"], rules, "\n")
      for (n = 1; n <= count; n++) {
        if (rules[n] !~ /.:./) continue
        pattern = rules[n]
        sub(/:.*/, "", pattern)
        action = rules[n]
        sub(/.*:/, "", action)
        if (pattern == "" || action == "") continue
        if (ENVIRON["TILING_REVAMPED_TEXT"] ~ regex(pattern)) {
          print action
          exit
        }
      }
    }')
}

tiling_revamped_app_rules() {
  [ -n "${TILING_REVAMPED_W_command}" ] || return 0
  tiling_revamped_app_resolve "${TILING_REVAMPED_W_command}"
  case "${TILING_REVAMPED_ACTION}" in
  '') return 0 ;;
  master) tiling_revamped_promote ;;
  float | scratchpad) tmux set-option -pq -t "${TILING_REVAMPED_W_pane}" "@tiling_revamped_${TILING_REVAMPED_ACTION}" 1 2>/dev/null ;;
  *)
    tiling_revamped_fail app-rules "unknown action: ${TILING_REVAMPED_ACTION}"
    return 1
    ;;
  esac
}

tiling_revamped_hook() {
  TILING_REVAMPED_AUTOMATIC=1
  case "$2" in
  '' | "${TILING_REVAMPED_W_window}") : ;;
  *) return 0 ;;
  esac
  if [ "$1" = new-window ]; then
    [ -n "${TILING_REVAMPED_S_default_layout}" ] || return 0
    tiling_revamped_layout "${TILING_REVAMPED_S_default_layout}" "" 2>/dev/null || :
    return 0
  fi
  tiling_revamped_auto || return 0
  if [ -n "${TILING_REVAMPED_S_dynamic_layout}" ]; then
    tiling_revamped_dynamic
    return
  fi
  case "${TILING_REVAMPED_W_layout}" in
  '' | monocle) return 0 ;;
  dwindle | spiral | grid | deck | main-center | main-vertical | main-horizontal) tiling_revamped_reapply ;;
  *) revamped_log_error hook "unknown layout for reapplication: ${TILING_REVAMPED_W_layout}" ;;
  esac
}

tiling_revamped_auto() {
  if [ -n "${TILING_REVAMPED_W_enabled}" ]; then
    [ "${TILING_REVAMPED_W_enabled}" = 1 ]
    return
  fi
  tiling_revamped_on "${TILING_REVAMPED_S_auto_apply}"
}
