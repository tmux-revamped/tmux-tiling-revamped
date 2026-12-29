#!/usr/bin/env bats

# shellcheck source=test/tiling_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tiling_helpers.bash"

setup() {
  tiling_setup
}

teardown() {
  tiling_teardown
}

tiled() {
  panes "$1"
  "${ROOT}/bin/tiling-revamped" layout "$2"
}

@test "balance - restores each layout after a manual resize" {
  # Arrange
  local name expected failed=""
  panes 8

  # Act
  for name in grid:"${GRID}" deck:"${DECK}" dwindle:"${DWINDLE}" spiral:"${SPIRAL}" main-center:"${MAIN_CENTER}" main-vertical:"${MAIN_VERTICAL}" main-horizontal:"${MAIN_HORIZONTAL}"; do
    expected="${name#*:}"
    name="${name%%:*}"
    "${ROOT}/bin/tiling-revamped" layout "${name}"
    tmux resize-pane -t test:0.0 -x 20 -y 5
    tool balance
    run geometry
    [[ "${output}" == "${expected}" ]] || failed="${failed} ${name}=${output}"
  done

  # Assert
  [[ -z "${failed}" ]]
}

@test "balance - without a layout spreads the panes down the window" {
  # Arrange
  panes 2
  tmux select-layout even-horizontal

  # Act
  tool balance

  # Assert
  run geometry
  [[ "${output}" == "0,0,200x25 0,26,200x24" ]]
}

@test "balance - leaves a zoomed monocle window alone" {
  # Arrange
  tiled 2 monocle

  # Act
  tool balance

  # Assert
  got=$(value '#{window_zoomed_flag}')
  [[ "${got}" == 1 ]]
}

@test "equalize - follows the first split direction" {
  # Arrange
  panes 2
  tmux set-option -wq @tiling_revamped_orientation brhc

  # Act
  tool equalize

  # Assert
  run geometry
  [[ "${output}" == "0,0,100x50 101,0,99x50" ]]
}

@test "equalize - evens down the window by default and skips one pane" {
  # Arrange
  panes 2
  tmux select-layout even-horizontal

  # Act
  tool equalize

  # Assert
  run geometry
  [[ "${output}" == "0,0,200x25 0,26,200x24" ]]
}

@test "rotate - 90, 270 and 180 turn the orientation" {
  # Arrange
  tiled 2 dwindle
  local seen="" degrees

  # Act
  for degrees in 90 270 180; do
    tool rotate "${degrees}"
    seen="${seen} $(window_option orientation)"
  done

  # Assert
  [[ "${seen}" == " brhc brvc tlvc" ]]
}

@test "rotate - 180 turns the corner and 90 adds a missing split" {
  # Arrange
  panes 2
  local seen="" flags

  # Act
  for flags in tlhs x; do
    tmux set-option -wq @tiling_revamped_orientation "${flags}"
    tool rotate 180
    seen="${seen} $(window_option orientation)"
  done
  tmux set-option -wq @tiling_revamped_orientation x
  tool rotate 90
  seen="${seen} $(window_option orientation)"

  # Assert
  [[ "${seen}" == " brhs trvc xh" ]]
}

@test "rotate - refuses other angles" {
  # Arrange
  local degrees=45

  # Act
  tool rotate "${degrees}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "tiling-revamped: unknown rotation degrees: 45" ]]
}

@test "flip - mirrors both axes and back" {
  # Arrange
  tiled 2 spiral
  local seen="" way

  # Act
  for way in h v h v; do
    tool flip "${way}"
    seen="${seen} $(window_option orientation)"
  done

  # Assert
  [[ "${seen}" == " blvs tlvs trvs brvs" ]]
}

@test "flip - refuses another direction" {
  # Arrange
  local way=z

  # Act
  tool flip "${way}"

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "promote - swaps the focused pane into the master place" {
  # Arrange
  tiled 3 main-vertical
  tmux select-pane -t test:0.2

  # Act
  tool promote

  # Assert
  run order
  [[ "${output}" == "%2 %1 %0" ]]
}

@test "promote - on the master swaps with the second pane, and needs two" {
  # Arrange
  panes 2
  local first
  "${ROOT}/bin/tiling-revamped" promote

  # Act
  first=$(order)
  tmux kill-pane -t %0
  tool promote

  # Assert
  [[ "${first}" == "%1 %0" ]]
  [[ "${status}" -eq 0 ]]
}

@test "circulate - shifts the panes both ways and keeps the focus" {
  # Arrange
  tiled 3 grid
  local next

  # Act
  tool circulate next
  next=$(order)
  tool circulate prev

  # Assert
  [[ "${next}" == "%1 %2 %0" ]]
  got=$(order)
  [[ "${got}" == "%0 %1 %2" ]]
  got=$(value '#{pane_id}')
  [[ "${got}" == %0 ]]
}

@test "autosplit - splits a wide pane side by side and a tall one down" {
  # Arrange
  local wide

  # Act
  tool autosplit
  wide=$(geometry)
  tmux select-pane -t test:0.0
  tool autosplit

  # Assert
  [[ "${wide}" == "0,0,100x50 101,0,99x50" ]]
  run geometry
  [[ "${output}" == "0,0,100x25 0,26,100x24 101,0,99x50" ]]
}

@test "autosplit - fails when the pane cannot be read" {
  # Arrange
  tmux kill-server

  # Act
  tool autosplit

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "tiling-revamped: could not read pane dimensions" ]]
}

@test "focus-resize - grows the focused pane to the ratio" {
  # Arrange
  tiled 2 deck

  # Act
  tool focus-resize

  # Assert
  got=$(value '#{pane_width}')
  [[ "${got}" == 124 ]]
}

@test "resize-master - grows and shrinks the stored ratio" {
  # Arrange
  tiled 2 main-vertical
  local grown

  # Act
  tool resize-master grow
  grown=$(value -t test:0.0 '#{pane_width}')
  tool resize-master shrink

  # Assert
  [[ "${grown}" == 130 ]]
  got=$(value -t test:0.0 '#{pane_width}')
  [[ "${got}" == 120 ]]
  got=$(get_option @tiling_revamped_master_ratio)
  [[ "${got}" == 60 ]]
}

@test "resize-master - main-center changes its own ratio within 10 to 90" {
  # Arrange
  tiled 3 main-center
  set_option @tiling_revamped_main_center_ratio 88
  set_option @tiling_revamped_resize_step 20
  local high

  # Act
  tool resize-master grow
  high=$(get_option @tiling_revamped_main_center_ratio)
  set_option @tiling_revamped_main_center_ratio 12
  tool resize-master shrink

  # Assert
  [[ "${high}" == 90 ]]
  got=$(get_option @tiling_revamped_main_center_ratio)
  [[ "${got}" == 10 ]]
}

@test "resize-master - other layouts move the first pane's edges" {
  # Arrange
  panes 4
  local before grown
  before=$(geometry)

  # Act
  tool resize-master grow
  grown=$(geometry)
  tool resize-master shrink

  # Assert
  [[ "${grown}" != "${before}" ]]
  got=$(geometry)
  [[ "${got}" == "${before}" ]]
}

@test "sync - toggles synchronize-panes" {
  # Arrange
  panes 2

  # Act
  tool sync

  # Assert
  got=$(tmux show-options -wv synchronize-panes)
  [[ "${got}" == on ]]
}

@test "swap - moves the pane in each direction" {
  # Arrange
  tiled 4 grid
  local seen="" way

  # Act
  for way in R D L U; do
    tool swap "${way}"
    seen="${seen}|$(order)"
  done

  # Assert
  [[ "${seen}" == "|%1 %0 %2 %3|%1 %3 %2 %0|%1 %3 %0 %2|%0 %3 %1 %2" ]]
  got=$(value '#{pane_id}')
  [[ "${got}" == %0 ]]
}

@test "swap - refuses another direction and does nothing alone" {
  # Arrange
  local alone
  tool swap R
  alone="${status}"
  panes 2

  # Act
  tool swap Q

  # Assert
  [[ "${alone}" -eq 0 ]]
  [[ "${status}" -eq 1 ]]
}

@test "swap-biggest - puts the focused pane in the largest place" {
  # Arrange
  tiled 3 main-vertical
  tmux select-pane -t test:0.2

  # Act
  tool swap-biggest

  # Assert
  run order
  [[ "${output}" == "%2 %1 %0" ]]
}

@test "swap-biggest - leaves the largest pane where it is" {
  # Arrange
  tiled 3 main-vertical

  # Act
  tool swap-biggest

  # Assert
  run order
  [[ "${output}" == "%0 %1 %2" ]]
}

@test "smart-borders - hides the border of a lone pane only when on" {
  # Arrange
  set_option @tiling_revamped_smart_borders 1
  local alone

  # Act
  tool smart-borders
  alone=$(tmux show-options -wv pane-border-status)
  panes 2
  tool smart-borders

  # Assert
  [[ "${alone}" == off ]]
  got=$(tmux show-options -wv pane-border-status)
  [[ "${got}" == top ]]
}

@test "cycle - walks the configured list both ways" {
  # Arrange
  panes 2
  set_option @tiling_revamped_cycle_layouts 'grid deck main-vertical'
  local seen="" way

  # Act
  for way in next next next next prev; do
    tool cycle "${way}"
    seen="${seen} $(window_option layout)"
  done

  # Assert
  [[ "${seen}" == " deck main-vertical grid deck grid" ]]
}

@test "info - shows the layout, orientation and undo depth" {
  # Arrange
  tiled 2 dwindle
  "${ROOT}/bin/tiling-revamped" layout spiral

  # Act
  tool info

  # Assert
  [[ "${lines[0]}" == "Layout:      spiral" ]]
  [[ "${lines[2]}" == "Orientation: brvs (bottom-right, vertical, spiral)" ]]
  [[ "${lines[5]}" == "Undo depth:  1" ]]
}

@test "info - prints JSON and names the other corners" {
  # Arrange
  tmux set-option -wq @tiling_revamped_orientation tlhc
  local plain

  # Act
  tool info --json
  plain="${output}"
  tool info

  # Assert
  [[ "${plain}" == '{"layout":"","panes":1,"orientation":"tlhc","master":"60","split":"50","undo":0}' ]]
  [[ "${lines[2]}" == "Orientation: tlhc (top-left, horizontal, corner)" ]]
}

@test "status - prints each layout behind its glyph" {
  # Arrange
  local name seen=""

  # Act
  for name in dwindle spiral grid main-vertical main-horizontal main-center monocle deck other; do
    tmux set-option -wq @tiling_revamped_layout "${name}"
    tool status
    seen="${seen}${#output}:${output##* } "
  done

  # Assert
  [[ "${seen}" == *":dwindle "*":deck "*"5:other " ]]
}

@test "status - prints nothing without a layout" {
  # Arrange
  panes 2

  # Act
  tool status

  # Assert
  [[ -z "${output}" ]]
}

@test "validate - reports a stale layout and fix clears it" {
  # Arrange
  tmux set-option -wq @tiling_revamped_layout grid
  local checked

  # Act
  tool validate
  checked="${status}"
  tool validate fix

  # Assert
  [[ "${checked}" -eq 1 ]]
  got=$(window_option layout)
  [[ -z "${got}" ]]
}

@test "validate - accepts monocle and a tiled window" {
  # Arrange
  tmux set-option -wq @tiling_revamped_layout monocle
  local monocle

  # Act
  tool validate
  monocle="${status}"
  tmux set-option -wq @tiling_revamped_layout grid
  panes 2
  tool validate

  # Assert
  [[ "${monocle}" -eq 0 ]]
  [[ "${status}" -eq 0 ]]
}

@test "restore-layouts - applies every window's layout and keeps the active one" {
  # Arrange
  panes 8
  tmux set-option -wq @tiling_revamped_layout dwindle
  tmux new-window
  tmux set-option -wq @tiling_revamped_layout monocle

  # Act
  tool restore-layouts

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(value '#{window_index}')
  [[ "${got}" == 1 ]]
  tmux select-window -t test:0
  got=$(geometry)
  [[ "${got}" == "${DWINDLE}" ]]
}

@test "sync - a second call turns synchronize-panes off again" {
  # Arrange
  panes 2
  "${ROOT}/bin/tiling-revamped" sync

  # Act
  tool sync

  # Assert
  got=$(tmux show-options -wv synchronize-panes)
  [[ "${got}" == off ]]
}

@test "resize-master - main-horizontal grows the master height" {
  # Arrange
  tiled 3 main-horizontal

  # Act
  tool resize-master grow

  # Assert
  got=$(value '#{pane_height}')
  [[ "${got}" == 32 ]]
}

@test "cycle - the default order wraps through deck in both directions" {
  # Arrange
  panes 2
  local seen="" way
  "${ROOT}/bin/tiling-revamped" layout dwindle

  # Act
  for way in prev next next; do
    tool cycle "${way}"
    seen="${seen} $(window_option layout)"
  done

  # Assert
  [[ "${seen}" == " deck dwindle spiral" ]]
}

@test "cycle - starts from the list's first place for a layout outside it" {
  # Arrange
  panes 2
  set_option @tiling_revamped_cycle_layouts 'grid deck'
  "${ROOT}/bin/tiling-revamped" layout spiral

  # Act
  tool cycle next

  # Assert
  got=$(window_option layout)
  [[ "${got}" == deck ]]
}

@test "swap-biggest - a lone pane is left alone" {
  # Arrange
  local before
  before=$(geometry)

  # Act
  tool swap-biggest

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(geometry)
  [[ "${got}" == "${before}" ]]
}

@test "focus-resize - keeps the ratio within 10 to 90 and skips one pane" {
  # Arrange
  local alone low
  tool focus-resize
  alone="${status}"
  panes 2
  set_option @tiling_revamped_focus_ratio 5
  "${ROOT}/bin/tiling-revamped" focus-resize
  low=$(value '#{pane_height}')
  set_option @tiling_revamped_focus_ratio 95

  # Act
  tool focus-resize

  # Assert
  [[ "${alone}" -eq 0 && "${low}" == 5 ]]
  got=$(value '#{pane_height}')
  [[ "${got}" == 45 ]]
}

@test "smart-borders - does nothing when off and restores a chosen position" {
  # Arrange
  local untouched
  tool smart-borders
  untouched=$(tmux show-options -wv pane-border-status)
  panes 2
  set_option @tiling_revamped_smart_borders true
  set_option @tiling_revamped_border_status bottom

  # Act
  tool smart-borders

  # Assert
  [[ -z "${untouched}" ]]
  got=$(tmux show-options -wv pane-border-status)
  [[ "${got}" == bottom ]]
}

@test "autosplit - a pane exactly twice as wide as tall splits downward" {
  # Arrange
  tmux resize-window -x 100 -y 50

  # Act
  tool autosplit

  # Assert
  got=$(value '#{pane_width}')
  [[ "${got}" == 100 ]]
}

@test "info - names no layout and the top-left horizontal spiral" {
  # Arrange
  tmux set-option -wq @tiling_revamped_orientation tlhs

  # Act
  tool info

  # Assert
  [[ "${output}" == *"(none)"* ]]
  [[ "${output}" == *"tlhs (top-left, horizontal, spiral)"* ]]
}

@test "status - dwindle and grid print their exact glyphs" {
  # Arrange
  local first
  tmux set-option -wq @tiling_revamped_layout dwindle
  tool status
  first="${output}"
  tmux set-option -wq @tiling_revamped_layout grid

  # Act
  tool status

  # Assert
  [[ "${first}" == $'\342\227\247 dwindle' ]]
  [[ "${output}" == $'\342\226\246 grid' ]]
}

@test "restore-layouts - rebuilds other sessions, defaults the orientation and skips unset windows" {
  # Arrange
  panes 8
  tmux set-option -wq @tiling_revamped_layout spiral
  tmux new-window
  tmux split-window
  local untouched
  untouched=$(geometry)
  tmux new-session -d -s other -x 200 -y 50
  tmux split-window -t other
  tmux set-option -wq -t other:0 @tiling_revamped_layout deck

  # Act
  tool restore-layouts

  # Assert
  run tmux list-panes -t test:1 -F '#{pane_left},#{pane_top},#{pane_width}x#{pane_height}'
  got="${lines[*]}"
  [[ "${got}" == "${untouched}" ]]
  run tmux list-panes -t test:0 -F '#{pane_left},#{pane_top},#{pane_width}x#{pane_height}'
  got="${lines[*]}"
  [[ "${got}" == "${SPIRAL}" ]]
  run tmux list-panes -t other:0 -F '#{pane_top}'
  got="${lines[*]}"
  [[ "${got}" == "0 0" ]]
}

@test "help-popup - shows custom keys, hides unbound ones and prints conflicts verbatim" {
  # Arrange
  set_option @tiling_revamped_key_dwindle M-9
  set_option @tiling_revamped_key_spiral off
  "${ROOT}/bin/tiling-revamped" apply
  set_option @tiling_revamped_conflicts "M-x -> it's #S, dropped y"

  # Act
  tool help-popup </dev/null

  # Assert
  [[ "${output}" =~ M-9\ +Dwindle\ layout ]]
  [[ "${output}" != *"Spiral layout"* ]]
  [[ "${output}" == *"Redo layout"* && "${output}" == *"Swap with biggest"* && "${output}" == *"Jump to any pane"* ]]
  [[ "${output}" == *"Focus back"* && "${output}" == *"Focus forward"* && "${output}" == *"Jump to mark"* ]]
  [[ "${output}" == *"Key conflicts: M-x -> it's #S, dropped y"* ]]
}

@test "help-popup - gum draws the header and boxes the keys" {
  # Arrange
  cp -f "${ROOT}/test/bin/gum" "${STUBS}/gum"
  export REVAMPED_TEST_GUM=1 REVAMPED_TEST_GUM_LOG="${BATS_TEST_TMPDIR}/gum.log"

  # Act
  tool help-popup </dev/null

  # Assert
  [[ "${output}" != *"tiling-revamped keybindings"* ]]
  grep -qxF -- 'style --foreground #F25D94 --bold -- tiling-revamped' "${REVAMPED_TEST_GUM_LOG}"
  grep -qxF -- 'style --border rounded --border-foreground #F25D94 --padding 0 1 -- M-D     Dwindle layout' "${REVAMPED_TEST_GUM_LOG}"
}

@test "promote - a traced run on the master swaps the first two panes" {
  # Arrange
  panes 3

  # Act
  tool promote

  # Assert
  got=$(order)
  [[ "${got}" == "%1 %0 %2" ]]
}

@test "swap - with no pane on that side nothing moves" {
  # Arrange
  tmux split-window -v
  tmux select-pane -t %0

  # Act
  tool swap R

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(order)
  [[ "${got}" == "%0 %1" ]]
}

@test "focus-resize - a ratio that is no number takes the default" {
  # Arrange
  panes 2
  set_option @tiling_revamped_focus_ratio abc

  # Act
  tool focus-resize

  # Assert
  got=$(value '#{pane_height}')
  [[ "${got}" == 31 ]]
}
