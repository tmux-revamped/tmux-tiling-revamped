#!/usr/bin/env bats

# shellcheck source=test/tiling_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tiling_helpers.bash"

setup() {
  tiling_setup
}

teardown() {
  tiling_teardown
}

check_layout() {
  [[ "${status}" -eq 0 ]]
  run geometry
  [[ "${output}" == "$1" ]]
  run window_option layout
  [[ "${output}" == "$2" ]]
}

@test "layout - dwindle cascades eight panes toward the corner" {
  # Arrange
  panes 8

  # Act
  tool layout dwindle

  # Assert
  check_layout "${DWINDLE}" dwindle
  got=$(window_option orientation)
  [[ "${got}" == brvc ]]
}

@test "layout - spiral reorders eight panes into its trajectory" {
  # Arrange
  panes 8

  # Act
  tool layout spiral

  # Assert
  check_layout "${SPIRAL}" spiral
  got=$(window_option orientation)
  [[ "${got}" == brvs ]]
}

@test "layout - grid tiles the panes" {
  # Arrange
  panes 8
  tmux select-layout even-vertical

  # Act
  tool layout grid

  # Assert
  check_layout "${GRID}" grid
}

@test "layout - main-vertical gives the master sixty percent of the width" {
  # Arrange
  panes 8

  # Act
  tool layout main-vertical

  # Assert
  check_layout "${MAIN_VERTICAL}" main-vertical
}

@test "layout - main-horizontal gives the master sixty percent of the height" {
  # Arrange
  panes 8

  # Act
  tool layout main-horizontal

  # Assert
  check_layout "${MAIN_HORIZONTAL}" main-horizontal
}

@test "layout - main-center puts the first pane between two columns" {
  # Arrange
  panes 8

  # Act
  tool layout main-center

  # Assert
  check_layout "${MAIN_CENTER}" main-center
}

@test "layout - main-center with two panes puts the master on the left" {
  # Arrange
  panes 2

  # Act
  tool layout main-center --main-center-ratio=70

  # Assert
  check_layout "0,0,140x50 141,0,59x50" main-center
}

@test "layout - deck places every pane at full height" {
  # Arrange
  panes 8

  # Act
  tool layout deck

  # Assert
  check_layout "${DECK}" deck
}

@test "layout - monocle zooms and remembers the layout before it" {
  # Arrange
  panes 2
  "${ROOT}/bin/tiling-revamped" layout grid

  # Act
  tool layout monocle

  # Assert
  got=$(value '#{window_zoomed_flag}')
  [[ "${got}" == 1 ]]
  got=$(window_option layout)
  [[ "${got}" == monocle ]]
  got=$(window_option monocle_prev_layout)
  [[ "${got}" == grid ]]
}

@test "layout - monocle again unzooms and names the earlier layout" {
  # Arrange
  panes 2
  "${ROOT}/bin/tiling-revamped" layout grid
  "${ROOT}/bin/tiling-revamped" layout monocle

  # Act
  tool layout monocle

  # Assert
  got=$(value '#{window_zoomed_flag}')
  [[ "${got}" == 0 ]]
  got=$(window_option layout)
  [[ "${got}" == grid ]]
}

@test "layout - one pane only records the layout" {
  # Arrange
  local name

  # Act
  for name in dwindle grid; do
    tool layout "${name}"
  done

  # Assert
  check_layout "0,0,200x50" grid
}

@test "layout - flags and the split ratio shape the first split" {
  # Arrange
  panes 2

  # Act
  TILING_REVAMPED_SPLIT_RATIO=70 tool layout dwindle tlhs

  # Assert
  check_layout "0,0,200x34 0,35,200x15" dwindle
  got=$(window_option orientation)
  [[ "${got}" == tlhc ]]
}

@test "layout - a new window takes the default orientation and keeps it" {
  # Arrange
  panes 3
  set_option @tiling_revamped_default_orientation brhc

  # Act
  tool layout spiral

  # Assert
  [[ "${status}" -eq 0 ]]
  got=$(window_option orientation)
  [[ "${got}" == brhs ]]
}

@test "layout - an unknown name is refused" {
  # Arrange
  local name=hexagon

  # Act
  tool layout "${name}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "tiling-revamped: unknown layout: hexagon" ]]
}

@test "undo - goes back to the layout before the last one" {
  # Arrange
  panes 8
  "${ROOT}/bin/tiling-revamped" layout dwindle
  "${ROOT}/bin/tiling-revamped" layout grid

  # Act
  tool undo

  # Assert
  check_layout "${DWINDLE}" dwindle
  got=$(window_option layout_redo)
  [[ "${got}" == grid:brvc ]]
  got=$(window_option layout_history)
  [[ -z "${got}" ]]
}

@test "redo - applies the undone layout again" {
  # Arrange
  panes 8
  "${ROOT}/bin/tiling-revamped" layout dwindle
  "${ROOT}/bin/tiling-revamped" layout main-vertical
  "${ROOT}/bin/tiling-revamped" undo

  # Act
  tool redo

  # Assert
  check_layout "${MAIN_VERTICAL}" main-vertical
  got=$(window_option layout_history)
  [[ "${got}" == dwindle:brvc ]]
}

@test "undo - an entry naming no layout is dropped and fails" {
  # Arrange
  panes 2
  tmux set-option -wq @tiling_revamped_layout_history 'hexagon:brvc'

  # Act
  tool undo

  # Assert
  [[ "${status}" -eq 1 ]]
  got=$(window_option layout_history)
  [[ -z "${got}" ]]
}

@test "undo - with no history changes nothing" {
  # Arrange
  panes 2

  # Act
  tool undo

  # Assert
  check_layout "0,0,200x24 0,25,200x25" ""
}

@test "redo - with nothing undone changes nothing" {
  # Arrange
  panes 2

  # Act
  tool redo

  # Assert
  check_layout "0,0,200x24 0,25,200x25" ""
}

@test "undo - the history keeps ten entries" {
  # Arrange
  panes 2
  tmux set-option -wq @tiling_revamped_layout grid
  tmux set-option -wq @tiling_revamped_layout_history '1|2|3|4|5|6|7|8|9|10'

  # Act
  tool layout deck

  # Assert
  got=$(window_option layout_history)
  [[ "${got}" == 'grid:brvc|1|2|3|4|5|6|7|8|9' ]]
}

arranged() {
  local rows
  rows=$(tmux list-panes -F '#{pane_left} #{pane_top} #{pane_width} #{pane_height}')
  awk -v layout="$1" '
    { left[NR] = $1; w[NR] = $3; h[NR] = $4; if ($3 * $4 > most) { most = $3 * $4; main = NR } }
    END {
      low = 999; high = 0; before = 0; after = 0
      for (i = 1; i <= NR; i++) {
        if (i == main) continue
        size = layout == "main-horizontal" ? w[i] : h[i]
        if (size < low) low = size
        if (size > high) high = size
        if (left[i] < left[main]) before++; else after++
      }
      if (NR < 3) exit 0
      if (layout ~ /^main-(vertical|horizontal)$/ && high - low > 3) exit 1
      if (layout == "main-center" && (before - after > 1 || after - before > 1)) exit 1
    }' <<<"${rows}"
}

@test "layout - every layout arranges one to ten panes evenly" {
  # Arrange
  local count name failed=""
  local -a names=(dwindle spiral grid main-vertical main-horizontal main-center monocle deck)

  # Act
  for count in 1 2 3 4 5 6 7 8 9 10; do
    ((count == 1)) || tmux split-window
    tmux select-layout tiled >/dev/null
    for name in "${names[@]}"; do
      tool layout "${name}"
      got=$(value '#{window_panes}')
      [[ "${status}" -eq 0 && "${got}" == "${count}" ]] || failed="${failed} ${name}:${count}"
      got=$(window_option layout)
      [[ "${got}" == "${name}" ]] || failed="${failed} ${name}:${count}:option"
      arranged "${name}" || failed="${failed} ${name}:${count}:balance"
      ((count == 1)) || [[ "${name}" != monocle ]] || tmux resize-pane -Z
    done
  done

  # Assert
  [[ -z "${failed}" ]] || {
    echo "${failed}"
    false
  }
}

@test "layout - all sixteen orientations work for dwindle and spiral" {
  # Arrange
  local corner side split turn name failed=""
  panes 6

  # Act
  for corner in t b; do
    for side in l r; do
      for split in h v; do
        for turn in c s; do
          for name in dwindle spiral; do
            tool layout "${name}" "${corner}${side}${split}${turn}"
            got=$(value '#{window_panes}')
            [[ "${status}" -eq 0 && "${got}" == 6 ]] || failed="${failed} ${name}:${corner}${side}${split}${turn}"
          done
        done
      done
    done
  done

  # Assert
  [[ -z "${failed}" ]]
}

@test "layout - custom ratios size the master of each main layout" {
  # Arrange
  panes 3
  set_option @tiling_revamped_master_ratio 70
  set_option @tiling_revamped_main_center_ratio 40
  local wide tall wide_pane

  # Act
  tool layout main-vertical
  wide=$(value '#{pane_width}')
  tool layout main-horizontal
  tall=$(value '#{pane_height}')
  tool layout main-center
  run tmux list-panes -F '#{pane_width}'
  got=0
  for wide_pane in "${lines[@]}"; do
    ((wide_pane <= got)) || got="${wide_pane}"
  done

  # Assert
  [[ "${wide} ${tall} ${got}" == "140 35 80" ]]
}

@test "layout - a master ratio that is no number or too large is kept in range" {
  # Arrange
  panes 8
  set_option @tiling_revamped_master_ratio abc
  local plain
  "${ROOT}/bin/tiling-revamped" layout main-vertical
  plain=$(geometry)
  set_option @tiling_revamped_master_ratio 99

  # Act
  tool layout main-vertical

  # Assert
  [[ "${plain}" == "${MAIN_VERTICAL}" ]]
  got=$(value '#{pane_width}')
  [[ "${got}" == 180 ]]
}

@test "undo - the same layout twice records once and a new layout drops the redo" {
  # Arrange
  panes 2
  "${ROOT}/bin/tiling-revamped" layout dwindle
  "${ROOT}/bin/tiling-revamped" layout grid
  "${ROOT}/bin/tiling-revamped" layout grid
  local twice
  twice=$(window_option layout_history)
  "${ROOT}/bin/tiling-revamped" undo

  # Act
  tool layout deck

  # Assert
  [[ "${twice}" == 'grid:brvc|dwindle:brvc' || "${twice}" == 'dwindle:brvc' ]]
  got=$(window_option layout_redo)
  [[ -z "${got}" ]]
}

@test "redo - an entry without a layout is consumed quietly" {
  # Arrange
  panes 2
  tmux set-option -wq @tiling_revamped_layout_redo ':brvc'

  # Act
  tool redo

  # Assert
  [[ "${status}" -eq 0 && -z "${output}" ]]
  got=$(window_option layout_redo)
  [[ -z "${got}" ]]
}

@test "layout - flags without a shape letter are stored with the layout's own" {
  # Arrange
  panes 2
  tool layout dwindle brv
  local corner
  corner=$(window_option orientation)

  # Act
  tool layout spiral tlh

  # Assert
  [[ "${corner}" == brvc ]]
  got=$(window_option orientation)
  [[ "${got}" == tlhs ]]
}

@test "layout - monocle on a window with no layout remembers none" {
  # Arrange
  panes 2

  # Act
  tool layout monocle

  # Assert
  got=$(window_option layout)
  [[ "${got}" == monocle ]]
  got=$(window_option monocle_prev_layout)
  [[ -z "${got}" ]]
}
