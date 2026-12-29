#!/bin/sh

[ -n "${TILING_REVAMPED_BINDINGS_LOADED:-}" ] && return 0
TILING_REVAMPED_BINDINGS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/pickers.sh
. "${REVAMPED_LIB:?}/pickers.sh"

TILING_REVAMPED_VIM_NAMES='(\S+\/)?g?(view|l?n?vim?x?|fzf)(diff)?'
TILING_REVAMPED_WINDOW='#{?hook_window,#{hook_window},#{window_id}}'
TILING_REVAMPED_ACTIONS='dwindle	layout dwindle
spiral	layout spiral
balance	balance
equalize	equalize
promote	promote
rotate	rotate
flip	flip
circulate	circulate
autotile	autosplit
cycle	cycle
main_vertical	layout main-vertical
main_horizontal	layout main-horizontal
master_grow	resize-master grow
master_shrink	resize-master shrink
sync	sync
mark	mark
jump	jump
scratchpad	scratchpad
swap_up	swap U
swap_down	swap D
swap_left	swap L
swap_right	swap R
pick_layout	pick
undo	undo
redo	redo
help	help-overlay
swap_biggest	swap-biggest
focus_back	focus-back
focus_forward	focus-forward
pane_jump	pane-jump'
TILING_REVAMPED_HOOKS='after-split-window[100] after-kill-pane[100] pane-exited[100] window-resized[100] after-new-window[100] pane-focus-in[100] after-split-window[110] after-split-window[130] pane-focus-in[130] after-kill-pane[110] pane-exited[110]'

tiling_revamped_is_set() {
  case "${TILING_REVAMPED_SET:- }" in
  *" $1 "*) return 0 ;;
  *) return 1 ;;
  esac
}

tiling_revamped_candidate() {
  TILING_REVAMPED_CANDIDATES="${TILING_REVAMPED_CANDIDATES}$1	$2	$3	$4	$5
"
}

tiling_revamped_candidate_key() {
  tiling_revamped_candidate_priority=0
  ! tiling_revamped_is_set "key_$1" || tiling_revamped_candidate_priority=1
  if tiling_revamped_on "${TILING_REVAMPED_S_alt_keys}" && [ "$3" != mark ]; then
    case "$2" in
    M-*) tiling_revamped_candidate "${tiling_revamped_candidate_priority}" root "$2" "$1" "$3" ;;
    *) tiling_revamped_candidate "${tiling_revamped_candidate_priority}" root "M-$2" "$1" "$3" ;;
    esac
    return 0
  fi
  tiling_revamped_candidate "${tiling_revamped_candidate_priority}" prefix "$2" "$1" "$3"
}

tiling_revamped_plan_actions() {
  while IFS='	' read -r tiling_revamped_plan_owner tiling_revamped_plan_run; do
    eval "tiling_revamped_plan_key=\${TILING_REVAMPED_S_key_${tiling_revamped_plan_owner}}"
    [ -z "${tiling_revamped_plan_key}" ] || tiling_revamped_candidate_key "${tiling_revamped_plan_owner}" "${tiling_revamped_plan_key}" "${tiling_revamped_plan_run}"
  done <<ACTIONS
${TILING_REVAMPED_ACTIONS}
ACTIONS
  if [ -n "${TILING_REVAMPED_S_project_dir}" ] && [ -n "${TILING_REVAMPED_S_key_project}" ]; then
    tiling_revamped_candidate_key project "${TILING_REVAMPED_S_key_project}" project
  fi
}

tiling_revamped_plan_roots() {
  if tiling_revamped_on "${TILING_REVAMPED_S_navigator}"; then
    for tiling_revamped_roots_way in h:L j:D k:U l:R; do
      tiling_revamped_candidate 1 root "M-${tiling_revamped_roots_way%:*}" navigator "vim-select ${tiling_revamped_roots_way#*:}"
    done
  fi
  [ -z "${TILING_REVAMPED_S_key_pick_layout_alt}" ] || tiling_revamped_candidate 1 root "M-${TILING_REVAMPED_S_key_pick_layout_alt}" pick_layout_alt vim-pick
}

tiling_revamped_chars() {
  printf '%s\n' "$1" | LC_ALL=C awk '{ for (i = 1; i <= length($0); i++) { c = substr($0, i, 1); if (count && c >= "\200" && c <= "\277") { char[count] = char[count] c } else { char[++count] = c } } for (i = 1; i <= count; i++) { print char[i] } }'
}

tiling_revamped_plan_workspaces() {
  tiling_revamped_on "${TILING_REVAMPED_S_workspaces}" || return 0
  tiling_revamped_on "${TILING_REVAMPED_S_alt_keys}" || return 0
  tiling_revamped_workspaces_chars=$(tiling_revamped_chars "${TILING_REVAMPED_S_shiftnum}") || return
  tiling_revamped_workspaces_i=0
  while IFS= read -r tiling_revamped_workspaces_char; do
    tiling_revamped_workspaces_i=$((tiling_revamped_workspaces_i + 1))
    [ "${tiling_revamped_workspaces_i}" -le 10 ] || break
    [ -z "${tiling_revamped_workspaces_char}" ] || tiling_revamped_candidate 1 root "M-${tiling_revamped_workspaces_char}" "move-to-workspace ${tiling_revamped_workspaces_i}" "move-to-workspace ${tiling_revamped_workspaces_i}"
  done <<CHARS
${tiling_revamped_workspaces_chars}
CHARS
  for tiling_revamped_workspaces_i in 1 2 3 4 5 6 7 8 9; do
    tiling_revamped_candidate 1 root "M-${tiling_revamped_workspaces_i}" "workspace ${tiling_revamped_workspaces_i}" "workspace ${tiling_revamped_workspaces_i}"
  done
  tiling_revamped_candidate 1 root M-0 "workspace 10" "workspace 10"
  [ -n "${TILING_REVAMPED_S_key_back_and_forth}" ] || return 0
  tiling_revamped_workspaces_priority=0
  ! tiling_revamped_is_set key_back_and_forth || tiling_revamped_workspaces_priority=1
  tiling_revamped_candidate "${tiling_revamped_workspaces_priority}" root "M-${TILING_REVAMPED_S_key_back_and_forth}" back_and_forth back-and-forth
}

tiling_revamped_foreign() {
  tiling_revamped_foreign_prefix=$(tmux list-keys -T prefix 2>/dev/null) || tiling_revamped_foreign_prefix=""
  tiling_revamped_foreign_root=$(tmux list-keys -T root 2>/dev/null) || tiling_revamped_foreign_root=""
  printf '%s\n%s\n' "${tiling_revamped_foreign_prefix}" "${tiling_revamped_foreign_root}" | awk '
    index($0, "tiling") { next }
    { for (i = 1; i < NF; i++) { if ($i == "-T") { key = $(i + 2); sub(/^\\/, "", key); print $(i + 1) "\t" key; break } } }
  '
}

tiling_revamped_resolve_keys() {
  tiling_revamped_keys="${TILING_REVAMPED_CANDIDATES}" tiling_revamped_foreign="$1" awk '
    BEGIN {
      count = split(ENVIRON["tiling_revamped_foreign"], line, "\n")
      for (i = 1; i <= count; i++) { taken[line[i]] = 1 }
      count = split(ENVIRON["tiling_revamped_keys"], line, "\n")
      for (i = 1; i <= count; i++) {
        if (split(line[i], f, "\t") < 5) { continue }
        slot = f[2] "\t" f[3]
        if (f[1] == 0 && (slot in taken)) { print "skip\t" f[3] " (" f[4] ")"; continue }
        if (slot in owner) {
          if (f[1] + 0 > priority[slot] + 0) { print "clash\t" f[3] " -> " f[4] " (set), dropped " owner[slot] } else { print "clash\t" f[3] " -> " owner[slot] ", dropped " f[4]; continue }
        } else { order[++slots] = slot }
        owner[slot] = f[4]
        priority[slot] = f[1]
        run[slot] = f[5]
      }
      for (i = 1; i <= slots; i++) { print "bind\t" order[i] "\t" owner[order[i]] "\t" run[order[i]] }
    }
  '
}

tiling_revamped_tmux_string() {
  revamped_tmux_swap "\\" "\\\\" "$1"
  revamped_tmux_swap '"' '\"' "${REVAMPED_TMUX_VALUE}"
  revamped_tmux_swap '$' '\$' "${REVAMPED_TMUX_VALUE}"
  REVAMPED_TMUX_VALUE="\"${REVAMPED_TMUX_VALUE}\""
}

tiling_revamped_run_shell() {
  tiling_revamped_command "$1"
  tiling_revamped_tmux_string "${TILING_REVAMPED_COMMAND}"
  REVAMPED_TMUX_VALUE="run-shell ${REVAMPED_TMUX_VALUE}"
}

tiling_revamped_vim_test() {
  TILING_REVAMPED_IS_VIM="ps -o state= -o comm= -t '#{pane_tty}' 2>/dev/null | grep -iqE '^[^TXZ ]+ +${TILING_REVAMPED_VIM_NAMES}\$' || printf '%s\\n' #{q:pane_current_command} | grep -iqE '^${TILING_REVAMPED_VIM_NAMES}\$'"
}

tiling_revamped_emit_plain() {
  tiling_revamped_plain_table="$1"
  shift
  if [ "${tiling_revamped_plain_table}" = root ]; then
    tiling_revamped_emit bind-key -n "$@"
    return 0
  fi
  tiling_revamped_emit bind-key "$@"
}

tiling_revamped_emit_mark() {
  tiling_revamped_emit_plain "$1" "$2" command-prompt -p "Mark name:" "$3"
}

tiling_revamped_emit_vim() {
  tiling_revamped_emit bind-key -n "$1" if-shell "${TILING_REVAMPED_IS_VIM}" "send-keys $1" "$2"
}

tiling_revamped_plan_binding() {
  case "$4" in
  mark)
    tiling_revamped_run_shell mark-input
    tiling_revamped_emit_mark "$1" "$2" "set-option -gq @tiling_revamped_mark_input \"%%%\" ; ${REVAMPED_TMUX_VALUE}"
    ;;
  vim-select*) tiling_revamped_emit_vim "$2" "select-pane -${4#* }" ;;
  vim-pick)
    tiling_revamped_run_shell pick
    tiling_revamped_emit_vim "$2" "${REVAMPED_TMUX_VALUE}"
    ;;
  *)
    tiling_revamped_command "$4"
    tiling_revamped_emit_plain "$1" "$2" run-shell "${TILING_REVAMPED_COMMAND}"
    ;;
  esac
}

tiling_revamped_plan_hook() {
  tiling_revamped_run_shell "$2"
  tiling_revamped_emit set-hook -ga "$1" "${REVAMPED_TMUX_VALUE}"
}

tiling_revamped_plan_hooks() {
  for tiling_revamped_hooks_one in ${TILING_REVAMPED_HOOKS}; do
    tiling_revamped_emit set-hook -gu "${tiling_revamped_hooks_one}"
  done
  if tiling_revamped_on "${TILING_REVAMPED_S_auto_apply}"; then
    tiling_revamped_plan_hook 'after-split-window[100]' "hook split ${TILING_REVAMPED_WINDOW}"
    tiling_revamped_plan_hook 'after-kill-pane[100]' "hook kill ${TILING_REVAMPED_WINDOW}"
    tiling_revamped_plan_hook 'pane-exited[100]' "hook exit ${TILING_REVAMPED_WINDOW}"
    tiling_revamped_plan_hook 'window-resized[100]' "hook resize ${TILING_REVAMPED_WINDOW}"
  fi
  [ -z "${TILING_REVAMPED_S_default_layout}" ] || tiling_revamped_plan_hook 'after-new-window[100]' "hook new-window ${TILING_REVAMPED_WINDOW}"
  if tiling_revamped_on "${TILING_REVAMPED_S_smart_borders}"; then
    tiling_revamped_plan_hook 'after-split-window[110]' smart-borders
    tiling_revamped_plan_hook 'after-kill-pane[110]' smart-borders
    tiling_revamped_plan_hook 'pane-exited[110]' smart-borders
  fi
  [ -z "${TILING_REVAMPED_S_app_rules}" ] || tiling_revamped_plan_hook 'after-split-window[130]' app-rules
  ! tiling_revamped_on "${TILING_REVAMPED_S_focus_history}" || tiling_revamped_plan_hook 'pane-focus-in[130]' focus-record
  ! tiling_revamped_on "${TILING_REVAMPED_S_focus_resize}" || tiling_revamped_plan_hook 'pane-focus-in[100]' focus-resize
}

tiling_revamped_plan_keys() {
  TILING_REVAMPED_CANDIDATES="" TILING_REVAMPED_CONFLICTS="" TILING_REVAMPED_SKIPPED="" TILING_REVAMPED_PUBLISHED=""
  tiling_revamped_plan_actions
  tiling_revamped_plan_roots
  tiling_revamped_plan_workspaces || return
  tiling_revamped_keys_foreign=$(tiling_revamped_foreign) || return
  tiling_revamped_keys_resolved=$(tiling_revamped_resolve_keys "${tiling_revamped_keys_foreign}") || return
  tiling_revamped_vim_test
  while IFS='	' read -r tiling_revamped_keys_kind tiling_revamped_keys_a tiling_revamped_keys_b tiling_revamped_keys_c tiling_revamped_keys_d; do
    case "${tiling_revamped_keys_kind}" in
    skip) TILING_REVAMPED_SKIPPED="${TILING_REVAMPED_SKIPPED}${TILING_REVAMPED_SKIPPED:+; }${tiling_revamped_keys_a}" ;;
    clash) TILING_REVAMPED_CONFLICTS="${TILING_REVAMPED_CONFLICTS}${TILING_REVAMPED_CONFLICTS:+; }${tiling_revamped_keys_a}" ;;
    bind)
      TILING_REVAMPED_PUBLISHED="${TILING_REVAMPED_PUBLISHED}${tiling_revamped_keys_c}	${tiling_revamped_keys_b}
"
      tiling_revamped_plan_binding "${tiling_revamped_keys_a}" "${tiling_revamped_keys_b}" "${tiling_revamped_keys_c}" "${tiling_revamped_keys_d}"
      ;;
    *) : ;;
    esac
  done <<KEYS
${tiling_revamped_keys_resolved}
KEYS
}

tiling_revamped_bind_each() {
  tiling_revamped_bind_status=0 tiling_revamped_bind_plan="$1"
  set --
  while IFS= read -r tiling_revamped_bind_line; do
    if [ -n "${tiling_revamped_bind_line}" ]; then
      tiling_revamped_word "${tiling_revamped_bind_line}" || return
      set -- "$@" "${REVAMPED_TMUX_VALUE}"
      continue
    fi
    [ "$#" -gt 0 ] || continue
    tmux "$@" || tiling_revamped_bind_status=1
    set --
  done <<PLAN
${tiling_revamped_bind_plan}
PLAN
  return "${tiling_revamped_bind_status}"
}

tiling_revamped_apply() {
  if ! tiling_revamped_tmux_supported; then
    tiling_revamped_say "tmux 3.2+ required (found ${TILING_REVAMPED_TMUX})"
    return 0
  fi
  TILING_REVAMPED_PLAN=""
  tiling_revamped_plan_hooks
  tiling_revamped_plan_keys || return
  revamped_tmux_word "${TILING_REVAMPED_PUBLISHED}"
  tiling_revamped_emit set-option -gq @tiling_revamped_bindings "${REVAMPED_TMUX_VALUE}"
  tiling_revamped_emit set-option -gq @tiling_revamped_conflicts "${TILING_REVAMPED_CONFLICTS}"
  tiling_revamped_emit set-option -gq @tiling_revamped_skipped "${TILING_REVAMPED_SKIPPED}"
  tiling_revamped_apply_plan="${TILING_REVAMPED_PLAN}" tiling_revamped_apply_status=0
  tiling_revamped_flush || tiling_revamped_apply_status=1
  [ "${tiling_revamped_apply_status}" = 0 ] || tiling_revamped_bind_each "${tiling_revamped_apply_plan}" || return 1
  [ -n "${TILING_REVAMPED_CONFLICTS}" ] || return 0
  tiling_revamped_on "${TILING_REVAMPED_S_warn_conflicts}" || return 0
  tiling_revamped_say "key conflict: ${TILING_REVAMPED_CONFLICTS}"
}
