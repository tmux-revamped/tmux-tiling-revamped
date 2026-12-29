#!/bin/sh

[ -n "${TILING_REVAMPED_PICKERS_LOADED:-}" ] && return 0
TILING_REVAMPED_PICKERS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/features.sh
. "${REVAMPED_LIB:?}/features.sh"

tiling_revamped_version_ge() {
  awk -v have="$1" -v want="$2" 'BEGIN { split(have, a, "."); split(want, b, "."); for (i = 1; i <= 3; i++) { if (a[i] + 0 > b[i] + 0) { exit 0 } if (a[i] + 0 < b[i] + 0) { exit 1 } } }'
}

tiling_revamped_tmux_supported() {
  tiling_revamped_tmux_raw=$(tmux -V 2>/dev/null) || tiling_revamped_tmux_raw=""
  TILING_REVAMPED_TMUX=$(printf '%s\n' "${tiling_revamped_tmux_raw}" | sed 's/[^0-9.]//g') || TILING_REVAMPED_TMUX=""
  [ -n "${TILING_REVAMPED_TMUX}" ] || return 0
  tiling_revamped_version_ge "${TILING_REVAMPED_TMUX}" 3.2
}

tiling_revamped_fzf_popup() {
  tiling_revamped_fzf_raw=$(fzf --version 2>/dev/null) || return 1
  tiling_revamped_fzf_version="${tiling_revamped_fzf_raw%% *}"
  case "${tiling_revamped_fzf_version}" in
  '' | *[!0-9.]*) return 1 ;;
  *) tiling_revamped_version_ge "${tiling_revamped_fzf_version}" "${TILING_REVAMPED_FZF_MIN}" ;;
  esac
}

tiling_revamped_open_popup() {
  [ "${TILING_REVAMPED_IN_POPUP}" != 1 ] || return 1
  ! tiling_revamped_fzf_popup || return 1
  tiling_revamped_command "$1"
  tmux display-popup -E -w "$2" -h "$3" "${TILING_REVAMPED_COMMAND}" 2>/dev/null || :
}

tiling_revamped_fzf() {
  tiling_revamped_fzf_spec="$1"
  shift
  if [ "${TILING_REVAMPED_IN_POPUP}" = 1 ]; then
    fzf --no-preview "$@"
    return
  fi
  fzf --tmux "${tiling_revamped_fzf_spec}" --no-preview "$@"
}

tiling_revamped_layout_names() {
  for tiling_revamped_layout_names_one in ${TILING_REVAMPED_LAYOUTS}; do
    printf '%s\n' "${tiling_revamped_layout_names_one}"
  done
}

tiling_revamped_pick_fzf() {
  tiling_revamped_quote "${TILING_REVAMPED_TOOL}"
  set -- --prompt="Select layout: " --exit-0 --preview="${REVAMPED_TMUX_VALUE} preview {}" --preview-window="right:${TILING_REVAMPED_S_pick_preview_width}"
  [ -z "${TILING_REVAMPED_W_layout}" ] || set -- "$@" --header="Current: ${TILING_REVAMPED_W_layout}"
  tiling_revamped_pick_names=$(tiling_revamped_layout_names) || return
  printf '%s\n' "${tiling_revamped_pick_names}" | tiling_revamped_fzf "center,${TILING_REVAMPED_S_pick_width},${TILING_REVAMPED_S_pick_height}" "$@" 2>/dev/null
}

tiling_revamped_pick() {
  if ! revamped_has_command fzf; then
    tiling_revamped_command pick-popup
    tmux display-popup -E -w "${TILING_REVAMPED_S_pick_width}" -h "${TILING_REVAMPED_S_pick_height}" "${TILING_REVAMPED_COMMAND}" 2>/dev/null || :
    return 0
  fi
  tiling_revamped_open_popup pick-popup "${TILING_REVAMPED_S_pick_width}" "${TILING_REVAMPED_S_pick_height}" && return 0
  tiling_revamped_pick_chosen=$(tiling_revamped_pick_fzf) || return 0
  tiling_revamped_pick_apply "${tiling_revamped_pick_chosen}"
}

tiling_revamped_pick_apply() {
  [ -n "$1" ] || return 0
  tiling_revamped_load || return
  tiling_revamped_layout "$1" ""
}

tiling_revamped_pick_plain() {
  printf 'Select layout:\n' >&2
  tiling_revamped_pick_plain_count=0
  for tiling_revamped_pick_plain_name in ${TILING_REVAMPED_LAYOUTS}; do
    tiling_revamped_pick_plain_count=$((tiling_revamped_pick_plain_count + 1))
    printf '  %s) %s\n' "${tiling_revamped_pick_plain_count}" "${tiling_revamped_pick_plain_name}" >&2
  done
  printf 'Number, or Enter to close: ' >&2
  IFS= read -r tiling_revamped_pick_plain_answer || return 0
  tiling_revamped_pick_plain_count=0
  for tiling_revamped_pick_plain_name in ${TILING_REVAMPED_LAYOUTS}; do
    tiling_revamped_pick_plain_count=$((tiling_revamped_pick_plain_count + 1))
    [ "${tiling_revamped_pick_plain_answer}" != "${tiling_revamped_pick_plain_count}" ] || printf '%s\n' "${tiling_revamped_pick_plain_name}"
  done
}

tiling_revamped_pick_popup() {
  TILING_REVAMPED_IN_POPUP=1
  if revamped_has_command fzf; then
    tiling_revamped_pick_chosen=$(tiling_revamped_pick_fzf) || return 0
  elif revamped_ui_prompts; then
    set -f
    tiling_revamped_pick_chosen=$(revamped_ui_choose "Select layout" dwindle spiral grid main-vertical main-horizontal main-center monocle deck) || return 0
    set +f
  else
    tiling_revamped_pick_chosen=$(tiling_revamped_pick_plain) || return 0
  fi
  tiling_revamped_pick_apply "${tiling_revamped_pick_chosen}"
}

tiling_revamped_swap_pick() {
  if ! revamped_has_command fzf; then
    tiling_revamped_say "fzf is not installed, and swap-pick needs it"
    tiling_revamped_fail swap-pick "fzf is not installed"
    return 1
  fi
  [ "${TILING_REVAMPED_W_panes:-0}" -gt 1 ] || return 0
  tiling_revamped_swap_list=$(tmux list-panes -F '#{pane_id} #{pane_current_command} #{pane_current_path}' 2>/dev/null) || return 0
  tiling_revamped_swap_list=$(printf '%s\n' "${tiling_revamped_swap_list}" | awk -v self="${TILING_REVAMPED_W_pane}" '$1 != self') || return
  [ -n "${tiling_revamped_swap_list}" ] || return 0
  tiling_revamped_open_popup swap-pick-popup "${TILING_REVAMPED_SWAP_PICK_WIDTH}" "${TILING_REVAMPED_SWAP_PICK_HEIGHT}" && return 0
  tiling_revamped_swap_chosen=$(printf '%s\n' "${tiling_revamped_swap_list}" | tiling_revamped_fzf "center,${TILING_REVAMPED_SWAP_PICK_WIDTH},${TILING_REVAMPED_SWAP_PICK_HEIGHT}" --prompt="Swap with: " --preview="tmux capture-pane -p -t {1}" --preview-window="right:50%" 2>/dev/null) || return 0
  [ -n "${tiling_revamped_swap_chosen}" ] || return 0
  tmux swap-pane -s "${TILING_REVAMPED_W_pane}" -t "${tiling_revamped_swap_chosen%% *}" 2>/dev/null || return 1
  tiling_revamped_reload_and_reapply
}

tiling_revamped_project_list() {
  if revamped_has_command fd; then
    fd --type d --max-depth "$2" --base-directory "$1" 2>/dev/null
    return
  fi
  cd "$1" || return
  tiling_revamped_project_raw=$(find . -mindepth 1 -maxdepth "$2" -type d 2>/dev/null) || :
  printf '%s\n' "${tiling_revamped_project_raw}" | sed 's|^\./||' | sort || :
}

tiling_revamped_project_dir() {
  TILING_REVAMPED_PROJECT="${TILING_REVAMPED_S_project_dir}"
  if [ -z "${TILING_REVAMPED_PROJECT}" ]; then
    tiling_revamped_say "set @tiling_revamped_project_dir to enable the project launcher"
    tiling_revamped_fail project-launcher "set @tiling_revamped_project_dir to enable the project launcher"
    return 1
  fi
  case "${TILING_REVAMPED_PROJECT}" in
  '~'*) TILING_REVAMPED_PROJECT="${HOME}${TILING_REVAMPED_PROJECT#?}" ;;
  *) : ;;
  esac
  [ -d "${TILING_REVAMPED_PROJECT}" ] && return 0
  tiling_revamped_say "project directory not found"
  tiling_revamped_fail project-launcher "project directory not found: ${TILING_REVAMPED_PROJECT}"
}

tiling_revamped_project() {
  if ! revamped_has_command fzf; then
    tiling_revamped_say "fzf is not installed, and the project launcher needs it"
    tiling_revamped_fail project-launcher "fzf is not installed"
    return 1
  fi
  tiling_revamped_project_dir || return
  tiling_revamped_open_popup project-popup "${TILING_REVAMPED_PROJECT_PICK_WIDTH}" "${TILING_REVAMPED_PROJECT_PICK_HEIGHT}" && return 0
  tiling_revamped_project_found=$(tiling_revamped_project_list "${TILING_REVAMPED_PROJECT}" "${TILING_REVAMPED_S_project_depth}") || :
  tiling_revamped_project_chosen=$(printf '%s\n' "${tiling_revamped_project_found}" | tiling_revamped_fzf "center,${TILING_REVAMPED_PROJECT_PICK_WIDTH},${TILING_REVAMPED_PROJECT_PICK_HEIGHT}" --prompt="Project: " 2>/dev/null) || return 0
  [ -z "${tiling_revamped_project_chosen}" ] || tiling_revamped_project_open "${TILING_REVAMPED_PROJECT}/${tiling_revamped_project_chosen%/}"
}

tiling_revamped_project_open() {
  revamped_tmux_swap "#" "##" "$1"
  tmux new-window -n "${1##*/}" -c "${REVAMPED_TMUX_VALUE}" 2>/dev/null || return 1
}

tiling_revamped_pane_jump() {
  if ! revamped_has_command fzf || ! tiling_revamped_tmux_supported; then
    tmux choose-tree -Zw 2>/dev/null || :
    return 0
  fi
  tiling_revamped_jump_list=$(tmux list-panes -a -F '#{pane_id}|#{session_id}|#{window_id}|#{session_name}:#{window_index}.#{pane_index} #{pane_current_command} #{pane_title}' 2>/dev/null) || return 0
  [ -n "${tiling_revamped_jump_list}" ] || return 0
  tiling_revamped_open_popup pane-jump-popup "${TILING_REVAMPED_S_jump_width}" "${TILING_REVAMPED_S_jump_height}" && return 0
  tiling_revamped_jump_chosen=$(printf '%s\n' "${tiling_revamped_jump_list}" | tiling_revamped_fzf "center,${TILING_REVAMPED_S_jump_width},${TILING_REVAMPED_S_jump_height}" --prompt="Jump to pane: " --delimiter='[|]' --with-nth=4.. --preview="tmux capture-pane -p -t {1}" --preview-window="right:${TILING_REVAMPED_S_jump_preview_width}" 2>/dev/null) || return 0
  tiling_revamped_pane_select "${tiling_revamped_jump_chosen}"
}

tiling_revamped_pane_select() {
  IFS='|' read -r tiling_revamped_select_pane tiling_revamped_select_session tiling_revamped_select_window _ <<PICK
$1
PICK
  for tiling_revamped_select_id in "${tiling_revamped_select_pane}" "${tiling_revamped_select_session}" "${tiling_revamped_select_window}"; do
    case "${tiling_revamped_select_id}" in
    [%\$@][0-9]*) : ;;
    *) return 0 ;;
    esac
    case "${tiling_revamped_select_id#?}" in
    *[!0-9]*) return 0 ;;
    *) : ;;
    esac
  done
  tmux switch-client -t "${tiling_revamped_select_session}" 2>/dev/null || :
  tmux select-window -t "${tiling_revamped_select_window}" 2>/dev/null || :
  tmux select-pane -t "${tiling_revamped_select_pane}" 2>/dev/null || :
}
