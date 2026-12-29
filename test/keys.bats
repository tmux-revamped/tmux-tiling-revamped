#!/usr/bin/env bats

# shellcheck source=test/tiling_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tiling_helpers.bash"

setup() {
  tiling_setup
  panes 8
  attach_client
}

teardown() {
  tiling_teardown
}

start() {
  load_plugin
  [[ $# -eq 0 ]] || "${ROOT}/bin/tiling-revamped" layout "$1"
}

@test "keys - prefix M-D applies dwindle" {
  # Arrange
  start

  # Act
  chord M-D

  # Assert
  wait_for geometry_is "${DWINDLE}"
}

@test "keys - prefix M-S applies spiral" {
  # Arrange
  start

  # Act
  chord M-S

  # Assert
  wait_for geometry_is "${SPIRAL}"
}

@test "keys - prefix M-V applies main-vertical" {
  # Arrange
  start

  # Act
  chord M-V

  # Assert
  wait_for geometry_is "${MAIN_VERTICAL}"
}

@test "keys - prefix M-H applies main-horizontal" {
  # Arrange
  start

  # Act
  chord M-H

  # Assert
  wait_for geometry_is "${MAIN_HORIZONTAL}"
}

@test "keys - prefix M-B balances" {
  # Arrange
  start grid
  tmux resize-pane -t %0 -y 5

  # Act
  chord M-B

  # Assert
  wait_for geometry_is "${GRID}"
}

@test "keys - prefix M-E equalizes" {
  # Arrange
  start

  # Act
  chord M-E

  # Assert
  wait_for is '#{pane_width}' 200
}

@test "keys - prefix M-M promotes" {
  # Arrange
  start main-vertical
  tmux select-pane -t %2

  # Act
  chord M-M

  # Assert
  wait_for order_is '%2 %1 %0 %3 %4 %5 %6 %7'
}

@test "keys - prefix M-R rotates" {
  # Arrange
  start dwindle

  # Act
  chord M-R

  # Assert
  wait_for is '#{@tiling_revamped_orientation}' brhc
}

@test "keys - prefix M-F flips" {
  # Arrange
  start dwindle

  # Act
  chord M-F

  # Assert
  wait_for is '#{@tiling_revamped_orientation}' blvc
}

@test "keys - prefix M-F outside a BSP layout says why" {
  # Arrange
  start grid

  # Act
  chord M-F

  # Assert
  wait_for host_shows "flip acts on the dwindle and spiral layouts"
}

@test "keys - prefix M-C circulates" {
  # Arrange
  start grid

  # Act
  chord M-C

  # Assert
  wait_for is '#{pane_index}' 7
}

@test "keys - prefix M-A splits" {
  # Arrange
  start

  # Act
  chord M-A

  # Assert
  wait_for is '#{window_panes}' 9
}

@test "keys - prefix M-O cycles" {
  # Arrange
  start dwindle

  # Act
  chord M-O

  # Assert
  wait_for is '#{@tiling_revamped_layout}' spiral
}

@test "keys - prefix M-G grows the master" {
  # Arrange
  start main-vertical

  # Act
  chord M-G

  # Assert
  wait_for is '#{pane_width}' 130
}

@test "keys - prefix M-X shrinks the master" {
  # Arrange
  start main-vertical

  # Act
  chord M-X

  # Assert
  wait_for is '#{pane_width}' 110
}

@test "keys - prefix M-Y synchronizes the panes" {
  # Arrange
  start

  # Act
  chord M-Y

  # Assert
  wait_for is '#{pane_synchronized}' 1
}

@test "keys - prefix M-K asks for a name and marks the pane" {
  # Arrange
  start
  chord M-K
  wait_for host_shows "Mark name:"
  press -l "it's"

  # Act
  press Enter

  # Assert
  wait_for is '#{@tiling_revamped_mark}' its
}

@test "keys - prefix M-J jumps to a marked pane" {
  # Arrange
  stub_fzf 0.44.0 far
  set_option @tiling_revamped_marks 'far:%3'
  start

  # Act
  chord M-J

  # Assert
  wait_for is '#{pane_id}' %3
}

@test "keys - prefix M-T opens the scratchpad" {
  # Arrange
  start

  # Act
  chord M-T

  # Assert
  wait_for tmux has-session -t _scratch_default
}

@test "keys - prefix M-L picks a layout" {
  # Arrange
  stub_fzf 0.44.0 deck
  start

  # Act
  chord M-L

  # Assert
  wait_for geometry_is "${DECK}"
}

@test "keys - prefix M-U undoes and M-Z redoes" {
  # Arrange
  start dwindle
  "${ROOT}/bin/tiling-revamped" layout grid
  chord M-U
  wait_for geometry_is "${DWINDLE}"

  # Act
  chord M-Z

  # Assert
  wait_for geometry_is "${GRID}"
}

@test "keys - prefix M-U with no history says so" {
  # Arrange
  start

  # Act
  chord M-U

  # Assert
  wait_for host_shows "nothing to undo in this window"
}

@test "keys - prefix M-I shows the keys" {
  # Arrange
  start

  # Act
  chord M-I

  # Assert
  wait_for host_shows "This overlay"
}

@test "keys - prefix M-W swaps with the biggest pane" {
  # Arrange
  start main-vertical
  tmux select-pane -t %2

  # Act
  chord M-W

  # Assert
  wait_for order_is '%2 %1 %0 %3 %4 %5 %6 %7'
}

@test "keys - prefix M-P and M-N walk the focus history" {
  # Arrange
  set_option @tiling_revamped_focus_history 1
  start
  tmux set-option -wq @tiling_revamped_focus_stack '%3 %0'
  tmux set-option -wq @tiling_revamped_focus_pos 1
  chord M-P
  wait_for is '#{pane_id}' %3

  # Act
  chord M-N

  # Assert
  wait_for is '#{pane_id}' %0
}

@test "keys - prefix M-Q jumps to any pane" {
  # Arrange
  tmux new-window -d
  local line
  line=$(tmux list-panes -a -F '#{pane_id}|#{session_id}|#{window_id}|x')
  line="${line##*$'\n'}"
  stub_fzf 0.44.0 "${line}"
  start

  # Act
  chord M-Q

  # Assert
  wait_for is '#{window_index}' 1
}

@test "keys - prefix M-Y pressed again turns sync off" {
  # Arrange
  start
  chord M-Y
  wait_for is '#{pane_synchronized}' 1

  # Act
  chord M-Y

  # Assert
  wait_for is '#{pane_synchronized}' 0
}

@test "keys - prefix M-P and M-N say the focus history is off" {
  # Arrange
  start
  chord M-P
  wait_for host_shows "focus history is off"

  # Act
  chord M-N

  # Assert
  wait_for host_shows "focus history is off"
}

@test "keys - prefix M-J says when no pane is marked" {
  # Arrange
  stub_fzf 0.44.0 none
  start

  # Act
  chord M-J

  # Assert
  wait_for host_shows "no pane is marked yet"
}

@test "keys - prefix M-R outside a BSP layout says why" {
  # Arrange
  start

  # Act
  chord M-R

  # Assert
  wait_for host_shows "rotate acts on the dwindle and spiral layouts"
}

@test "keys - prefix M-Z with nothing undone says so" {
  # Arrange
  start

  # Act
  chord M-Z

  # Assert
  wait_for host_shows "nothing to redo in this window"
}

@test "keys - prefix M-F on dwindle says nothing" {
  # Arrange
  start dwindle

  # Act
  chord M-F

  # Assert
  wait_for is '#{@tiling_revamped_orientation}' blvc
  run host_shows "acts on"
  [[ "${status}" -ne 0 ]]
}

@test "keys - Enter closes the help overlay" {
  # Arrange
  start
  chord M-I
  wait_for host_shows "Press Enter to close"

  # Act
  press Enter

  # Assert
  wait_for eval '! host_shows "Press Enter to close"'
}

@test "keys - the four swap keys move the pane once set" {
  # Arrange
  set_option @tiling_revamped_key_swap_up F1
  set_option @tiling_revamped_key_swap_down F2
  set_option @tiling_revamped_key_swap_left F3
  set_option @tiling_revamped_key_swap_right F4
  start grid
  local key before failed=""

  # Act
  for key in F4 F2 F3 F1; do
    before=$(order)
    chord "${key}"
    wait_for eval "! order_is '${before}'" || failed="${failed} ${key}"
  done

  # Assert
  [[ -z "${failed}" ]]
}
