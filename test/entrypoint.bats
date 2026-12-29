#!/usr/bin/env bats

# shellcheck source=test/tiling_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tiling_helpers.bash"

setup() {
  tiling_setup
}

teardown() {
  tiling_teardown
}

bindings() {
  tmux list-keys -T "$1" | grep -F tiling-revamped || :
}

hooks() {
  {
    tmux show-hooks -g
    tmux show-hooks -gw
  } | grep -F tiling-revamped || :
}

key_line() {
  local table
  table=$(tmux list-keys -T "$1")
  awk -v key="$2" '{ for (i = 1; i < NF; i++) { if ($i == "-T") { if ($(i + 2) == key) { print } break } } }' <<<"${table}"
}

@test "entrypoint - binds the twenty-six keys after the prefix and the default hooks" {
  # Arrange
  local keys

  # Act
  load_plugin

  # Assert
  keys=$(bindings prefix)
  keys=$(wc -l <<<"${keys}")
  [[ "$((keys))" -eq 26 ]]
  got=$(key_line prefix M-D)
  [[ "${got}" == *'layout dwindle'* ]]
  run hooks
  [[ "${output}" == *"hook split"* && "${output}" == *"hook kill"* && "${output}" == *"hook exit"* && "${output}" == *"hook resize"* ]]
  got=$(get_option @tiling_revamped_conflicts)
  [[ -z "${got}" ]]
}

@test "entrypoint - off, none and an empty option" {
  # Arrange
  set_option @tiling_revamped_key_dwindle off
  set_option @tiling_revamped_key_spiral none
  set_option @tiling_revamped_key_balance ''

  # Act
  load_plugin

  # Assert
  got=$(key_line prefix M-D)
  [[ -z "${got}" ]]
  got=$(key_line prefix M-S)
  [[ -z "${got}" ]]
  got=$(key_line prefix M-B)
  [[ "${got}" == *balance* ]]
}

@test "entrypoint - a key you set wins a clash and the clash is reported" {
  # Arrange
  set_option @tiling_revamped_key_spiral M-D

  # Act
  load_plugin

  # Assert
  got=$(key_line prefix M-D)
  [[ "${got}" == *'layout spiral'* ]]
  got=$(get_option @tiling_revamped_conflicts)
  [[ "${got}" == "M-D -> spiral (set), dropped dwindle" ]]
}

@test "apply - the first of two set keys keeps a clash, silently when asked" {
  # Arrange
  set_option @tiling_revamped_key_dwindle d
  set_option @tiling_revamped_key_spiral d
  set_option @tiling_revamped_warn_conflicts 0

  # Act
  tool apply

  # Assert
  got=$(get_option @tiling_revamped_conflicts)
  [[ "${got}" == "d -> dwindle, dropped spiral" ]]
}

@test "apply - leaves a default key you already bound" {
  # Arrange
  tmux bind-key M-D display-message mine

  # Act
  tool apply

  # Assert
  got=$(key_line prefix M-D)
  [[ "${got}" == *mine* ]]
  got=$(get_option @tiling_revamped_skipped)
  [[ "${got}" == "M-D (dwindle)" ]]
}

@test "apply - alt keys bind in the root table" {
  # Arrange
  set_option @tiling_revamped_alt_keys 1
  set_option @tiling_revamped_key_spiral s

  # Act
  tool apply

  # Assert
  got=$(key_line root M-D)
  [[ "${got}" == *'layout dwindle'* ]]
  got=$(key_line root M-s)
  [[ "${got}" == *'layout spiral'* ]]
  got=$(key_line prefix M-K)
  [[ "${got}" == *command-prompt* ]]
}

@test "apply - workspaces, navigator, picker alt and project keys" {
  # Arrange
  set_option @tiling_revamped_alt_keys 1
  set_option @tiling_revamped_workspaces 1
  set_option @tiling_revamped_navigator 1
  set_option @tiling_revamped_shiftnum '!@§$%^&*()x'
  set_option @tiling_revamped_key_pick_layout_alt p
  set_option @tiling_revamped_project_dir "${HOME}"
  set_option @tiling_revamped_key_project P

  # Act
  tool apply

  # Assert
  got=$(key_line root M-1)
  [[ "${got}" == *'workspace 1'* ]]
  got=$(key_line root M-0)
  [[ "${got}" == *'workspace 10'* ]]
  got=$(key_line root 'M-§')
  [[ "${got}" == *'move-to-workspace 3'* ]]
  got=$(key_line root M-Tab)
  [[ "${got}" == *back-and-forth* ]]
  got=$(key_line root M-h)
  [[ "${got}" == *'select-pane -L'* ]]
  got=$(key_line root M-p)
  [[ "${got}" == *if-shell*pick* ]]
  got=$(key_line root M-P)
  [[ "${got}" == *project* ]]
}

@test "apply - installs the optional hooks" {
  # Arrange
  set_option @tiling_revamped_auto_apply 0
  set_option @tiling_revamped_default_layout grid
  set_option @tiling_revamped_smart_borders 1
  set_option @tiling_revamped_app_rules 'vim:master'
  set_option @tiling_revamped_focus_history 1
  set_option @tiling_revamped_focus_resize true

  # Act
  tool apply

  # Assert
  run hooks
  [[ "${output}" == *"hook new-window"* && "${output}" == *smart-borders* && "${output}" == *app-rules* ]]
  [[ "${output}" == *focus-record* && "${output}" == *focus-resize* && "${output}" != *"hook split"* ]]
}

@test "apply - an invalid key name leaves the other keys bound" {
  # Arrange
  set_option @tiling_revamped_key_dwindle NoSuchKey

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 1 ]]
  got=$(key_line prefix M-S)
  [[ "${got}" == *'layout spiral'* ]]
}

@test "apply - settings from the command line ride on every binding" {
  # Arrange
  local ratio=70

  # Act
  tool --split-ratio "${ratio}" apply

  # Assert
  got=$(key_line prefix M-D)
  [[ "${got}" == *"--split-ratio="*70* ]]
}

@test "apply - binds nothing on a tmux older than 3.2" {
  # Arrange
  local real
  unset -f tmux
  real=$(type -P tmux)
  cat >"${STUBS}/tmux" <<STUB
#!/bin/sh
{ set +x; } 2>/dev/null
[ "\$1" != -V ] || { echo "tmux 3.1c"; exit 0; }
exec "${real}" "\$@"
STUB
  chmod +x "${STUBS}/tmux"

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(command tmux -S "${TMUX_SOCKET}" list-keys -T prefix)
  [[ "${got}" != *tiling-revamped* ]]
}

@test "entrypoint - works from a folder with a space, a quote and a #" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/it's #S here"
  mkdir -p "${copy}"
  cp -R "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/tiling-revamped.tmux" "${copy}/"
  panes 3
  attach_client
  load_plugin "${copy}"

  # Act
  chord M-V

  # Assert
  wait_for is '#{@tiling_revamped_layout}' main-vertical
}

@test "hooks - a new pane joins the dwindle layout" {
  # Arrange
  load_plugin
  panes 7
  "${ROOT}/bin/tiling-revamped" layout dwindle

  # Act
  tmux split-window

  # Assert
  wait_for geometry_is "${DWINDLE}"
  got=$(window_option layout_history)
  [[ -z "${got}" ]]
}

@test "hook - reapplies each stored layout without history" {
  # Arrange
  panes 8
  local entry failed=""

  # Act
  for entry in dwindle:"${DWINDLE}" spiral:"${SPIRAL}" grid:"${GRID}" deck:"${DECK}" main-center:"${MAIN_CENTER}" main-vertical:"${MAIN_VERTICAL}" main-horizontal:"${MAIN_HORIZONTAL}"; do
    tmux set-option -wq @tiling_revamped_layout "${entry%%:*}"
    tmux set-option -wq @tiling_revamped_orientation brvc
    tool hook split
    got=$(geometry)
    [[ "${got}" == "${entry#*:}" ]] || failed="${failed} ${entry%%:*}"
  done

  # Assert
  [[ -z "${failed}" ]]
  got=$(window_option layout_history)
  [[ -z "${got}" ]]
}

@test "hook - skips other windows, disabled windows, monocle and unknown names" {
  # Arrange
  panes 2
  local before seen=""
  before=$(geometry)
  tmux set-option -wq @tiling_revamped_layout grid
  tool hook split @99
  set_option @tiling_revamped_auto_apply 0
  tool hook split
  set_option @tiling_revamped_auto_apply 1
  tmux set-option -wq @tiling_revamped_enabled 0
  tool hook split
  seen=$(geometry)
  tmux set-option -wq @tiling_revamped_enabled 1
  tmux set-option -wq @tiling_revamped_layout monocle
  tool hook split
  tmux set-option -wq @tiling_revamped_layout hexagon
  set_option @tiling_revamped_enable_logging 1

  # Act
  tool hook split

  # Assert
  [[ "${seen}" == "${before}" ]]
  got=$(geometry)
  [[ "${got}" == "${before}" ]]
  grep -qF 'unknown layout for reapplication: hexagon' "${HOME}/.tmux/tiling-revamped-logs/tiling-revamped.log"
}

@test "hook - a dynamic map decides, and a new window takes the default layout" {
  # Arrange
  panes 2
  set_option @tiling_revamped_dynamic_layout '2:deck'
  tool hook split
  local dynamic
  dynamic=$(window_option layout)
  tmux new-window
  tool hook new-window
  set_option @tiling_revamped_default_layout grid

  # Act
  tool hook new-window

  # Assert
  [[ "${dynamic}" == deck ]]
  got=$(window_option layout)
  [[ "${got}" == grid ]]
}

@test "entrypoint - leaves stock keys alone, stays on M- capitals and binds no swap key" {
  # Arrange
  local keys help detach
  detach=$(key_line prefix d)
  help=$(key_line prefix '?')

  # Act
  load_plugin

  # Assert
  got=$(key_line prefix d)
  [[ "${got}" == "${detach}" ]]
  got=$(key_line prefix '?')
  [[ "${got}" == "${help}" ]]
  keys=$(bindings prefix)
  [[ "${keys}" != *" swap "* ]]
  run grep -cE -- '-T prefix +M-[A-Z] ' <<<"${keys}"
  [[ "${output}" == 26 ]]
  keys=$(bindings root)
  [[ -z "${keys}" ]]
}

@test "entrypoint - the re-tile hooks name their window and the navigator survives a failing ps" {
  # Arrange
  set_option @tiling_revamped_navigator 1

  # Act
  load_plugin

  # Assert
  run hooks
  [[ "${output}" == *"hook exit"*hook_window* ]]
  got=$(key_line root M-h)
  [[ "${got}" == *'|| printf'*pane_current_command* ]]
}

@test "help - the overlay opens from a folder with a space, a quote and a #" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/a b'#S"
  mkdir -p "${copy}"
  cp -R "${ROOT}/bin" "${ROOT}/lib" "${copy}/"
  attach_client
  "${copy}/bin/tiling-revamped" help-overlay &
  local job=$!

  # Act
  wait_for host_shows "This overlay"

  # Assert
  press Enter
  wait "${job}"
}

@test "doctor - a tmux older than 3.2 fails the check" {
  # Arrange
  local real
  real=$(type -P tmux)
  printf '#!/bin/sh\ncase "$*" in *-V) exec echo "tmux 3.1c" ;; esac\nexec "%s" "$@"\n' "${real}" >"${STUBS}/tmux"
  chmod +x "${STUBS}/tmux"
  use_stubs

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"tmux version       missing  3.2 or newer is needed, found 3.1"* ]]
}

@test "version - matches the newest changelog entry" {
  # Arrange
  local headings newest
  headings=$(sed -nE 's/^##? \[([0-9]+\.[0-9]+\.[0-9]+)\].*/\1/p' "${ROOT}/CHANGELOG.md")
  newest="${headings%%$'\n'*}"

  # Act
  tool version

  # Assert
  [[ "${lines[0]}" == "tiling-revamped ${newest}" ]]
}

@test "options - every option the README documents is read by the plugin" {
  # Arrange
  local option names missing=""
  names=$(grep -ohE '@tiling_revamped_[a-z_]+' "${ROOT}/README.md")

  # Act
  for option in ${names}; do
    option="${option#@tiling_revamped_}"
    grep -rqw -e "${option%_}" -e "@tiling_revamped_${option}" -e "TILING_REVAMPED_S_${option}" "${ROOT}/bin" "${ROOT}/lib" || missing="${missing} ${option}"
  done

  # Assert
  [[ -z "${missing}" ]] || {
    echo "${missing}"
    false
  }
}

@test "apply - every key off binds nothing" {
  # Arrange
  local action
  for action in dwindle spiral balance equalize promote rotate flip circulate autotile cycle mark jump scratchpad main_vertical main_horizontal master_grow master_shrink sync pick_layout undo redo help swap_biggest focus_back focus_forward pane_jump; do
    set_option "@tiling_revamped_key_${action}" off
  done

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(get_option @tiling_revamped_bindings)
  [[ -z "${got}" ]]
  got=$(bindings prefix)
  [[ -z "${got}" ]]
}

@test "apply - a semicolon works as a key" {
  # Arrange
  set_option @tiling_revamped_key_dwindle '\;'

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(bindings prefix)
  got=$(grep -F -- 'layout dwindle' <<<"${got}")
  [[ "${got}" =~ -T\ prefix\ +\\\;\ +run-shell ]]
}

@test "help-overlay - opens the help popup at the set size" {
  # Arrange
  spy_tmux

  # Act
  tool help-overlay

  # Assert
  got=$(<"${STUBS}/popup")
  [[ "${got}" == "$(printf '%s\n' display-popup -E -w 50% -h 60% "'${ROOT}/bin/tiling-revamped' help-popup")" ]]
}

@test "help-overlay - a tmux older than 3.2 is told why" {
  # Arrange
  spy_tmux 3.1c

  # Act
  tool help-overlay

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(<"${STUBS}/said")
  [[ "${got}" == "tiling-revamped: help overlay needs tmux 3.2+" ]]
  [[ ! -e "${STUBS}/popup" ]]
}
