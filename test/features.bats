#!/usr/bin/env bats

# shellcheck source=test/tiling_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tiling_helpers.bash"

setup() {
  tiling_setup
}

teardown() {
  tiling_teardown
}

tiling() {
  "${ROOT}/bin/tiling-revamped" "$@"
}

@test "mark - names the pane and keeps one entry per name" {
  # Arrange
  panes 2
  tiling mark 'a b;:'
  tiling mark other
  tmux select-pane -t %1

  # Act
  tool mark ab

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ "${got}" == "other:%0;ab:%1" ]]
  got=$(tmux show-option -pqv @tiling_revamped_mark)
  [[ "${got}" == ab ]]
}

@test "mark - needs a name with a usable character" {
  # Arrange
  local empty
  tool mark
  empty="${status}"

  # Act
  tool mark ';'

  # Assert
  [[ "${empty}" -eq 1 ]]
  [[ "${status}" -eq 1 ]]
}

@test "unmark - removes the pane's own mark or a named one" {
  # Arrange
  panes 2
  tiling mark one
  tmux select-pane -t %1
  tiling mark two
  tiling unmark

  # Act
  tool unmark one

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ -z "${got}" ]]
  got=$(tmux show-option -pqv -t %0 @tiling_revamped_mark)
  [[ -z "${got}" ]]
}

@test "unmark - an unmarked pane changes nothing" {
  # Arrange
  set_option @tiling_revamped_marks 'one:%9'

  # Act
  tool unmark

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ "${got}" == "one:%9" ]]
}

@test "jump - goes to the named pane and fails for an unknown one" {
  # Arrange
  panes 2
  tmux select-pane -t %1
  tiling mark far
  tmux select-pane -t %0
  tool jump far
  local at
  at=$(value '#{pane_id}')

  # Act
  tool jump nowhere

  # Assert
  [[ "${at}" == %1 ]]
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "tiling-revamped: mark not found: nowhere" ]]
}

@test "jump - without a name needs fzf" {
  # Arrange
  hide fzf

  # Act
  tool jump

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "jump - without a name opens the picker only when a mark exists" {
  # Arrange
  stub_fzf 0.60.0 far
  local none
  tool jump
  none="${status}"
  set_option @tiling_revamped_marks 'far:%0'

  # Act
  tool jump

  # Assert
  [[ "${none}" -eq 0 ]]
  [[ "${status}" -eq 0 ]]
}

@test "jump-pick - jumps to the chosen mark" {
  # Arrange
  panes 2
  tmux select-pane -t %1
  tiling mark far
  tmux select-pane -t %0
  stub_fzf 0.60.0 far

  # Act
  tool jump-pick

  # Assert
  got=$(value '#{pane_id}')
  [[ "${got}" == %1 ]]
  got=$(cat "${STUBS}/fzf.input")
  [[ "${got}" == far ]]
}

@test "jump-pick - does nothing without marks or a choice" {
  # Arrange
  stub_fzf 0.60.0 ""
  tool jump-pick
  set_option @tiling_revamped_marks 'far:%0'

  # Act
  tool jump-pick

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "preset - saves the layout, flags and ratio and applies them" {
  # Arrange
  panes 8
  tiling layout dwindle
  tiling preset save 'de v'
  tiling layout grid

  # Act
  tool preset apply dev

  # Assert
  got=$(get_option @tiling_revamped_preset_dev)
  [[ "${got}" == "dwindle:brvc:60" ]]
  got=$(geometry)
  [[ "${got}" == "${DWINDLE}" ]]
}

@test "preset - refuses a missing name, an unknown preset and another verb" {
  # Arrange
  local seen="" words

  # Act
  for words in "save" "save ;" "apply nope" "drop x"; do
    # shellcheck disable=SC2086
    tool preset ${words}
    seen="${seen}${status}"
  done

  # Assert
  [[ "${seen}" == 1111 ]]
}

@test "preset - an unknown layout inside a preset fails" {
  # Arrange
  set_option @tiling_revamped_preset_bad 'hexagon::'

  # Act
  tool preset apply bad

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "preset - apply without a name needs fzf" {
  # Arrange
  hide fzf

  # Act
  tool preset apply

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "preset - apply without a name opens the picker" {
  # Arrange
  stub_fzf 0.60.0 dev

  # Act
  tool preset apply

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "preset-pick - lists the presets and applies the chosen one" {
  # Arrange
  panes 2
  set_option @tiling_revamped_preset_dev 'deck:brvc:60'
  stub_fzf 0.60.0 dev

  # Act
  tool preset-pick

  # Assert
  got=$(cat "${STUBS}/fzf.input")
  [[ "${got}" == dev ]]
  got=$(window_option layout)
  [[ "${got}" == deck ]]
}

@test "preset-pick - a cancelled choice applies nothing" {
  # Arrange
  stub_fzf 0.60.0 ""

  # Act
  tool preset-pick

  # Assert
  got=$(window_option layout)
  [[ -z "${got}" ]]
}

@test "scratchpad - opens its own session in a popup" {
  # Arrange
  attach_client
  "${ROOT}/bin/tiling-revamped" scratchpad 'my pad' 'sleep 30' &
  local job=$!

  # Act
  wait_for tmux has-session -t _scratch_mypad

  # Assert
  tmux kill-session -t _scratch_mypad
  wait "${job}"
}

@test "scratchpad - without a client does nothing" {
  # Arrange
  local name=';'

  # Act
  tool scratchpad "${name}"

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "workspace - creates a missing window and switches back and forth" {
  # Arrange
  local there

  # Act
  tool workspace 4
  there=$(value '#{window_index}')
  tool back-and-forth

  # Assert
  [[ "${there}" == 4 ]]
  got=$(value '#{window_index}')
  [[ "${got}" == 0 ]]
}

@test "workspace - selects an existing window and refuses a word" {
  # Arrange
  tmux new-window -d -t :2
  tool workspace 2
  local at
  at=$(value '#{window_index}')

  # Act
  tool workspace two

  # Assert
  [[ "${at}" == 2 ]]
  [[ "${status}" -eq 1 ]]
}

@test "back-and-forth - without a last window does nothing" {
  # Arrange
  local before
  before=$(value '#{window_id}')

  # Act
  tool back-and-forth

  # Assert
  got=$(value '#{window_id}')
  [[ "${got}" == "${before}" ]]
}

@test "move-to-workspace - carries the pane to another window" {
  # Arrange
  panes 3
  "${ROOT}/bin/tiling-revamped" move-to-workspace 5

  # Act
  tmux select-window -t :0
  tool move-to-workspace 5

  # Assert
  got1=$(value '#{window_index} #{window_panes}')
  got2=$(value '#{window_index} #{window_panes}')
  [[ "${got1}" == "5 3" || "${got2}" == "5 2" ]]
}

@test "focus history - records, steps back and forward and skips dead panes" {
  # Arrange
  panes 3
  set_option @tiling_revamped_focus_history 1
  local pane seen=""
  for pane in %0 %1 %2 %2; do
    tmux select-pane -t "${pane}"
    tiling focus-record
  done
  tmux kill-pane -t %1
  tool focus-back
  seen="$(value '#{pane_id}')"
  tiling focus-record

  # Act
  tool focus-forward

  # Assert
  [[ "${seen}" == %0 ]]
  got=$(value '#{pane_id}')
  [[ "${got}" == %2 ]]
  got=$(window_option focus_stack)
  [[ "${got}" == "%0 %1 %2" ]]
}

@test "focus history - drops the forward entries and keeps the newest" {
  # Arrange
  panes 3
  set_option @tiling_revamped_focus_max 2
  tmux set-option -wq @tiling_revamped_focus_stack '%7 %8 %9'
  tmux set-option -wq @tiling_revamped_focus_pos 1
  tmux select-pane -t %2

  # Act
  tool focus-record

  # Assert
  got=$(window_option focus_stack)
  [[ "${got}" == "%8 %2" ]]
  got=$(window_option focus_pos)
  [[ "${got}" == 1 ]]
}

@test "focus history - an empty or dead history moves nowhere" {
  # Arrange
  panes 2
  tool focus-back
  tmux set-option -wq @tiling_revamped_focus_stack '%8 %9'
  tmux set-option -wq @tiling_revamped_focus_pos 1

  # Act
  tool focus-back

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(window_option focus_pos)
  [[ "${got}" == 1 ]]
}

@test "dynamic-layout - picks the highest threshold reached" {
  # Arrange
  panes 3
  set_option @tiling_revamped_dynamic_layout '1:monocle x:grid 2: 2:deck 3:main-vertical 5:grid 4'

  # Act
  tool dynamic-layout

  # Assert
  got=$(window_option layout)
  [[ "${got}" == main-vertical ]]
}

@test "dynamic-layout - without a map does nothing" {
  # Arrange
  panes 2

  # Act
  tool dynamic-layout

  # Assert
  got=$(window_option layout)
  [[ -z "${got}" ]]
}

@test "app-rules - promotes, tags and refuses by the pane's command" {
  # Arrange
  panes 2
  tmux select-pane -t %1
  local rule seen=""

  # Act
  for rule in master float scratchpad explode; do
    set_option @tiling_revamped_app_rules "$(printf 'bad\n:x\nvim:master\n*sle*:%s' "${rule}")"
    tmux select-pane -t %1
    tool app-rules
    seen="${seen}${status}"
  done

  # Assert
  [[ "${seen}" == 0001 ]]
  got=$(order)
  [[ "${got}" == "%1 %0" ]]
  got=$(tmux show-option -pqv -t %1 @tiling_revamped_float)
  [[ "${got}" == 1 ]]
  got=$(tmux show-option -pqv -t %1 @tiling_revamped_scratchpad)
  [[ "${got}" == 1 ]]
}

@test "app-rules - a command with no rule is left alone" {
  # Arrange
  set_option @tiling_revamped_app_rules 'vim:master'

  # Act
  tool app-rules

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "pick - applies the choice through fzf, showing the current layout" {
  # Arrange
  panes 2
  tiling layout deck
  stub_fzf 0.60.0 grid

  # Act
  tool pick

  # Assert
  got=$(window_option layout)
  [[ "${got}" == grid ]]
  grep -qF -- '--header=Current: deck' "${STUBS}/fzf.args"
  grep -qxF -- '--tmux' "${STUBS}/fzf.args"
}

@test "pick - a cancelled choice and an older fzf leave the layout" {
  # Arrange
  stub_fzf 0.60.0 ""
  tool pick
  stub_fzf 0.44.0 grid

  # Act
  tool pick

  # Assert
  got=$(window_option layout)
  [[ -z "${got}" ]]
}

@test "pick-popup - applies what fzf returns and nothing on cancel" {
  # Arrange
  panes 2
  stub_fzf 0.44.0 ""
  tool pick-popup
  stub_fzf 0.44.0 deck

  # Act
  tool pick-popup

  # Assert
  got=$(window_option layout)
  [[ "${got}" == deck ]]
}

@test "pick-popup - without fzf or gum asks for a number" {
  # Arrange
  panes 2
  hide fzf gum
  local empty
  tool pick-popup </dev/null
  empty="${status}"

  # Act
  tool pick-popup <<<3

  # Assert
  [[ "${empty}" -eq 0 ]]
  got=$(window_option layout)
  [[ "${got}" == grid ]]
}

@test "pick-popup - without fzf chooses with gum, and cancel applies nothing" {
  # Arrange
  panes 2
  hide fzf gum
  cp -f "${ROOT}/test/bin/gum" "${STUBS}/gum"
  export REVAMPED_TEST_GUM=1 REVAMPED_TEST_GUM_LOG="${BATS_TEST_TMPDIR}/gum.log" REVAMPED_TEST_GUM_ANSWERS="${BATS_TEST_TMPDIR}/answers"
  use_stubs
  printf '%s\n' '<cancel>' >"${REVAMPED_TEST_GUM_ANSWERS}"
  tool pick-popup
  printf '%s\n' deck >"${REVAMPED_TEST_GUM_ANSWERS}"
  rm -f "${REVAMPED_TEST_GUM_ANSWERS}.used"

  # Act
  tool pick-popup

  # Assert
  got=$(window_option layout)
  [[ "${got}" == deck ]]
}

@test "pick - without fzf opens the built-in picker" {
  # Arrange
  hide fzf

  # Act
  tool pick

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "preview - draws each layout and says when there is none" {
  # Arrange
  local name seen=""

  # Act
  for name in dwindle spiral grid main-vertical main-horizontal main-center monocle deck nope; do
    tool preview "${name}"
    seen="${seen}${lines[0]};"
  done

  # Assert
  [[ "${seen}" == "Dwindle Layout (4 panes);Spiral Layout (4 panes);Grid Layout (4 panes);Main-Vertical (4 panes);Main-Horizontal (4 panes);Main-Center (6 panes);Monocle Layout;Deck Layout (4 panes);No preview available;" ]]
}

@test "swap-pick - swaps with the chosen pane" {
  # Arrange
  panes 2
  stub_fzf 0.60.0 '%1 sleep /tmp'

  # Act
  tool swap-pick

  # Assert
  got=$(order)
  [[ "${got}" == "%1 %0" ]]
}

@test "swap-pick - needs fzf, two panes and a choice" {
  # Arrange
  local alone cancelled older
  stub_fzf 0.60.0 ""
  tool swap-pick
  alone="${status}"
  panes 2
  tool swap-pick
  cancelled="${status}"
  stub_fzf 0.44.0 '%1 x'
  tool swap-pick
  older="${status}"
  rm -f "${STUBS}/fzf"
  hide fzf

  # Act
  tool swap-pick

  # Assert
  [[ "${alone}${cancelled}${older}" == 000 ]]
  [[ "${status}" -eq 1 ]]
}

@test "swap-pick - previews each pane and drops a preview fzf would inherit" {
  # Arrange
  panes 2
  stub_fzf 0.60.0 '%1 sleep /tmp'

  # Act
  tool swap-pick

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -qxF -- '--no-preview' "${STUBS}/fzf.args"
  grep -qxF -- '--preview=tmux capture-pane -p -t {1}' "${STUBS}/fzf.args"
}

@test "jump-pick - the mark picker drops a preview fzf would inherit" {
  # Arrange
  panes 2
  tiling mark far
  stub_fzf 0.60.0 far

  # Act
  tool jump-pick

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -qxF -- '--no-preview' "${STUBS}/fzf.args"
}

@test "preset-pick - the preset picker drops a preview fzf would inherit" {
  # Arrange
  panes 2
  set_option @tiling_revamped_preset_dev 'deck:brvc:60'
  stub_fzf 0.60.0 dev

  # Act
  tool preset-pick

  # Assert
  grep -qxF -- '--no-preview' "${STUBS}/fzf.args"
}

@test "swap-pick-popup - swaps inside the popup with an older fzf" {
  # Arrange
  panes 2
  stub_fzf 0.44.0 '%1 sleep /tmp'

  # Act
  tool swap-pick-popup

  # Assert
  got=$(order)
  [[ "${got}" == "%1 %0" ]]
}

@test "project - opens the chosen folder in a new window, # and all" {
  # Arrange
  mkdir -p "${HOME}/code/c#app"
  local tilde=\~
  set_option @tiling_revamped_project_dir "${tilde}/code"
  stub_fzf 0.60.0 'c#app/'

  # Act
  tool project

  # Assert
  got=$(value '#{window_name}')
  [[ "${got}" == 'c#app' ]]
  got=$(value '#{pane_current_path}')
  got1=$(cd "${got}" && pwd -P)
  got2=$(cd "${HOME}/code/c#app" && pwd -P)
  [[ "${got1}" == "${got2}" ]]
}

@test "project-popup - lists folders with find when fd is absent" {
  # Arrange
  mkdir -p "${HOME}/code/beta" "${HOME}/code/alpha"
  set_option @tiling_revamped_project_dir "${HOME}/code"
  hide fd fzf
  stub_fzf 0.44.0 ""
  use_stubs

  # Act
  tool project-popup

  # Assert
  got=$(cat "${STUBS}/fzf.input")
  [[ "${got}" == $'alpha\nbeta' ]]
}

@test "project - needs fzf, a setting and a folder" {
  # Arrange
  local seen=""
  stub_fzf 0.60.0 ""
  tool project
  seen="${status}"
  set_option @tiling_revamped_project_dir "${HOME}/missing"
  tool project
  seen="${seen}${status}"
  set_option @tiling_revamped_project_dir "${HOME}"
  tool project
  seen="${seen}${status}"
  stub_fzf 0.44.0 ""
  tool project
  seen="${seen}${status}"
  rm -f "${STUBS}/fzf"
  hide fzf

  # Act
  tool project

  # Assert
  [[ "${seen}${status}" == 11001 ]]
}

@test "pane-jump - selects the chosen pane of another window" {
  # Arrange
  tmux new-window -d
  local line
  line=$(tmux list-panes -a -F '#{pane_id}|#{session_id}|#{window_id}|x')
  line="${line##*$'\n'}"
  stub_fzf 0.60.0 "${line}"

  # Act
  tool pane-jump

  # Assert
  got=$(value '#{pane_id}')
  [[ "${got}" == "${line%%|*}" ]]
}

@test "pane-jump - ignores a malformed or cancelled choice and uses choose-tree without fzf" {
  # Arrange
  local seen=""
  stub_fzf 0.60.0 "x|\$0|@0|y"
  tool pane-jump
  seen="${status}"
  stub_fzf 0.60.0 "%0x|\$0|@0|y"
  tool pane-jump
  seen="${seen}${status}"
  stub_fzf 0.60.0 ""
  tool pane-jump
  seen="${seen}${status}"
  stub_fzf 0.44.0 ""
  tool pane-jump
  seen="${seen}${status}"
  tool pane-jump-popup
  seen="${seen}${status}"
  rm -f "${STUBS}/fzf"
  hide fzf

  # Act
  tool pane-jump

  # Assert
  [[ "${seen}${status}" == 000000 ]]
}

@test "logging - a failure is logged with --enable-logging and not without it" {
  # Arrange
  local log="${HOME}/.tmux/tiling-revamped-logs/tiling-revamped.log" before=0
  hide fzf
  tool swap-pick
  [[ ! -e "${log}" ]] || before=1

  # Act
  tool --enable-logging 1 swap-pick

  # Assert
  [[ "${before}" -eq 0 ]]
  got=$(cat "${log}")
  [[ "${got}" == *'[swap-pick] fzf is not installed'* ]]
}

@test "mark - keeps dashes and underscores" {
  # Arrange
  local name='a-b_c.d'

  # Act
  tool mark "${name}"

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ "${got}" == "a-b_cd:%0" ]]
}

@test "preset - strips unusable characters from the name" {
  # Arrange
  "${ROOT}/bin/tiling-revamped" layout grid

  # Act
  tool preset save 'my work;'

  # Assert
  got=$(get_option @tiling_revamped_preset_mywork)
  [[ "${got}" == grid:* ]]
}

@test "preset - apply restores every layout it was saved with" {
  # Arrange
  panes 2
  local name failed=""

  # Act
  for name in dwindle spiral grid main-vertical main-horizontal main-center monocle deck; do
    set_option @tiling_revamped_preset_p "${name}:brvc:60"
    tool preset apply p
    got=$(window_option layout)
    [[ "${status}" -eq 0 && "${got}" == "${name}" ]] || failed="${failed} ${name}"
  done

  # Assert
  [[ -z "${failed}" ]]
}

@test "workspace - goes to 1 without a number" {
  # Arrange
  local word=workspace

  # Act
  tool "${word}"

  # Assert
  got=$(value '#{window_index}')
  [[ "${got}" == 1 ]]
}

@test "move-to-workspace - moves to 1 without a number and refuses a word" {
  # Arrange
  panes 2
  local refused
  tool move-to-workspace two
  refused="${status}"

  # Act
  tool move-to-workspace

  # Assert
  [[ "${refused}" -eq 1 ]]
  got=$(value '#{window_index} #{window_panes}')
  [[ "${got}" == "1 2" ]]
}

@test "dynamic-layout - saturates, matches exactly and ignores counts below the map" {
  # Arrange
  local below exact
  set_option @tiling_revamped_dynamic_layout '2:grid 3:deck'
  tool dynamic-layout
  below=$(window_option layout)
  panes 2
  tool dynamic-layout
  exact=$(window_option layout)
  tmux split-window
  tmux split-window

  # Act
  tool dynamic-layout

  # Assert
  [[ -z "${below}" && "${exact}" == grid ]]
  got=$(window_option layout)
  [[ "${got}" == deck ]]
}

@test "app-rules - the first matching rule wins" {
  # Arrange
  panes 2
  tmux select-pane -t %1
  set_option @tiling_revamped_app_rules "$(printf '*sle*:float\n*:scratchpad')"

  # Act
  tool app-rules

  # Assert
  got=$(tmux show-option -pqv -t %1 @tiling_revamped_float)
  [[ "${got}" == 1 ]]
  got=$(tmux show-option -pqv -t %1 @tiling_revamped_scratchpad)
  [[ -z "${got}" ]]
}

@test "scratchpad - a command with a quote and a # reaches the session whole, at the set size" {
  # Arrange
  attach_client
  set_option @tiling_revamped_scratch_width 40
  set_option @tiling_revamped_scratch_height 12
  local out="${BATS_TEST_TMPDIR}/said"
  "${ROOT}/bin/tiling-revamped" scratchpad pad "printf '%s' \"it's #S\" >'${out}'; sleep 30" &
  local job=$!

  # Act
  wait_for test -s "${out}"

  # Assert
  got=$(<"${out}")
  [[ "${got}" == "it's #S" ]]
  got=$(tmux display-message -p -t _scratch_pad '#{window_width}')
  [[ "${got}" == 38 ]]
  tmux kill-session -t _scratch_pad
  wait "${job}"
}

@test "project - lists and opens folders whose names hold shell and pattern characters" {
  # Arrange
  local base="${HOME}/a&b"
  mkdir -p "${base}/x|y[z]"
  set_option @tiling_revamped_project_dir "${base}"
  stub_fzf 0.60.0 'x|y[z]/'

  # Act
  tool project

  # Assert
  got=$(value '#{window_name}')
  [[ "${got}" == 'x|y[z]' ]]
}

@test "mark-input - marks the pane with the name the prompt left" {
  # Arrange
  set_option @tiling_revamped_mark_input "it's mine"

  # Act
  tool mark-input

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ "${got}" == "itsmine:%0" ]]
  got=$(tmux show-option -pqv @tiling_revamped_mark)
  [[ "${got}" == itsmine ]]
}

@test "unmark - without a name clears the focused pane's mark" {
  # Arrange
  tiling mark one

  # Act
  tool unmark

  # Assert
  got=$(get_option @tiling_revamped_marks)
  [[ -z "${got}" ]]
  got=$(tmux show-option -pqv @tiling_revamped_mark)
  [[ -z "${got}" ]]
}

@test "focus history - the focus a step caused is not recorded" {
  # Arrange
  panes 2
  tmux set-option -wq @tiling_revamped_focus_stack '%0'
  tmux set-option -wq @tiling_revamped_focus_nav 1
  tmux select-pane -t %1

  # Act
  tool focus-record

  # Assert
  got=$(window_option focus_nav)
  [[ "${got}" == 0 ]]
  got=$(window_option focus_stack)
  [[ "${got}" == "%0" ]]
}

@test "scratchpad - the popup gets the set size and the quoted command" {
  # Arrange
  spy_tmux

  # Act
  tool scratchpad pad 'sleep 30'

  # Assert
  got=$(<"${STUBS}/popup")
  [[ "${got}" == "$(printf '%s\n' display-popup -E -w 80% -h 75% "tmux new-session -A -s '_scratch_pad' 'sleep 30'")" ]]
}

@test "pick - an fzf whose version is not a number gets a tmux popup" {
  # Arrange
  spy_tmux
  stub_fzf devel grid

  # Act
  tool pick

  # Assert
  got=$(<"${STUBS}/popup")
  [[ "${got}" == "$(printf '%s\n' display-popup -E -w 60% -h 40% "'${ROOT}/bin/tiling-revamped' pick-popup")" ]]
  got=$(window_option layout)
  [[ -z "${got}" ]]
}

@test "project - fd lists the folders and doctor names its version" {
  # Arrange
  mkdir -p "${HOME}/code/zeta"
  set_option @tiling_revamped_project_dir "${HOME}/code"
  stub_fzf 0.60.0 zeta/
  cat >"${STUBS}/fd" <<STUB
#!/bin/sh
{ set +x; } 2>/dev/null
[ "\$1" != --version ] || { echo "fd 9.9.9"; exit 0; }
printf '%s\n' "\$@" >"${STUBS}/fd.args"
echo zeta/
STUB
  chmod +x "${STUBS}/fd"
  local row
  tool doctor
  row="${output}"

  # Act
  tool project

  # Assert
  [[ "${row}" =~ fd\ +ok\ +"${STUBS}/fd, 9.9.9" ]]
  got=$(<"${STUBS}/fd.args")
  [[ "${got}" == "$(printf '%s\n' --type d --max-depth 1 --base-directory "${HOME}/code")" ]]
  got=$(value '#{window_name}')
  [[ "${got}" == zeta ]]
}
