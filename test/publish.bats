#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"

TIER_TMUX="$(type -P tmux)" || TIER_TMUX=tmux

setup() {
  TIER_INNER="/tmp/revamped-tier-${BASHPID}-${RANDOM}-inner"
  TIER_OUTER="/tmp/revamped-tier-${BASHPID}-${RANDOM}-outer"
  harness_setup
  export REVAMPED_TEST_TMUX_ARGV="${BATS_TEST_TMPDIR}/argv"
}

teardown() {
  "${TIER_TMUX}" -S "${TIER_OUTER}" kill-server 2>/dev/null || :
  "${TIER_TMUX}" -S "${TIER_INNER}" kill-server 2>/dev/null || :
  rm -f "${TIER_OUTER}" "${TIER_INNER}"
}

sent() {
  cat "${REVAMPED_TEST_TMUX_ARGV}"
}

@test "publish.sh - pad left-pads a value to the width" {
  # Arrange
  local value=9%

  # Act
  lib_call publish revamped_publish_pad "${value}" 4

  # Assert
  [[ "${output}" == "  9%" ]]
}

@test "publish.sh - pad counts a multibyte character once" {
  # Arrange
  local value=45°C

  # Act
  lib_call publish revamped_publish_pad "${value}" 5

  # Assert
  [[ "${output}" == " 45°C" ]]
}

@test "publish.sh - pad with zero width returns the value unchanged" {
  # Arrange
  local value=9%

  # Act
  lib_call publish revamped_publish_pad "${value}" 0

  # Assert
  [[ "${output}" == "9%" ]]
}

@test "publish.sh - pad never cuts a wider value" {
  # Arrange
  local value=100%

  # Act
  lib_call publish revamped_publish_pad "${value}" 2

  # Assert
  [[ "${output}" == "100%" ]]
}

@test "publish.sh - pad treats a non-numeric width as zero" {
  # Arrange
  local value=9%

  # Act
  lib_call publish revamped_publish_pad "${value}" wide

  # Assert
  [[ "${output}" == "9%" ]]
}

@test "publish.sh - chars counts characters, not bytes" {
  # Arrange
  local value=°C

  # Act
  lib_call publish revamped_publish_chars "${value}"

  # Assert
  [[ "${output}" == "2" ]]
}

@test "publish.sh - chars counts a character whose later bytes are below 0xA0 once" {
  # Arrange
  local script="for word in \"Größe\" \"日本\" \"naïve ß 日\"; do revamped_publish_count \"\${word}\"; printf \"[%s]\" \"\${revamped_publish_count_out}\"; done"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == "[5][2][9]" ]]
}

@test "publish.sh - chars keeps the caller's locale" {
  # Arrange
  local lc_all=POSIX

  # Act
  LC_ALL="${lc_all}" lib_run publish "revamped_publish_chars ab >/dev/null; printf \"%s\\n\" \"\${LC_ALL}\""

  # Assert
  [[ "${output}" == "POSIX" ]]
}

@test "publish.sh - chars leaves LC_ALL unset when the caller had none" {
  # Arrange
  unset LC_ALL

  # Act
  lib_run publish "revamped_publish_chars ab >/dev/null; printf \"%s\\n\" \"\${LC_ALL-unset}\""

  # Assert
  [[ "${output}" == "unset" ]]
}

@test "publish.sh - chars and escape need no external command" {
  # Arrange
  harness_hide tr wc awk sed cut

  # Act
  lib_run publish 'revamped_publish_chars 45°C; printf " "; revamped_publish_escape "#x"'

  # Assert
  [[ "${output}" == "4 ##x" ]]
}

@test "publish.sh - width is zero by default" {
  # Arrange
  local natural=4

  # Act
  lib_call publish revamped_publish_width cpu_revamped percentage "${natural}"

  # Assert
  [[ "${output}" == "0" ]]
}

@test "publish.sh - fixed width uses the natural maximum" {
  # Arrange
  tmux set-option -gq @cpu_revamped_fixed_width on

  # Act
  lib_call publish revamped_publish_width cpu_revamped percentage 4

  # Assert
  [[ "${output}" == "4" ]]
}

@test "publish.sh - a metric width overrides fixed width" {
  # Arrange
  tmux set-option -gq @cpu_revamped_fixed_width on
  tmux set-option -gq @cpu_revamped_percentage_width 3

  # Act
  lib_call publish revamped_publish_width cpu_revamped percentage 4

  # Assert
  [[ "${output}" == "3" ]]
}

@test "publish.sh - a non-numeric metric width falls back to fixed width" {
  # Arrange
  tmux set-option -gq @cpu_revamped_fixed_width on
  tmux set-option -gq @cpu_revamped_percentage_width wide

  # Act
  lib_call publish revamped_publish_width cpu_revamped percentage 4

  # Assert
  [[ "${output}" == "4" ]]
}

@test "publish.sh - escape doubles every hash so tmux prints it literally" {
  # Arrange
  local value='#[fg=red]#(id)#'

  # Act
  lib_call publish revamped_publish_escape "${value}"

  # Assert
  [[ "${output}" == '##[fg=red]##(id)##' ]]
}

@test "publish.sh - commit sends every option in one call" {
  # Arrange
  local script='revamped_publish_add @a 1; revamped_publish_add @b 2%; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|1|;|set-option|-gq|@b|2%%" ]]
}

@test "publish.sh - a pane value targets that pane" {
  # Arrange
  local script='revamped_publish_add @a 1 %3; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-pq|-t|%3|@a|1" ]]
}

@test "publish.sh - commit refreshes every attached client" {
  # Arrange
  printf '/dev/ttys001\n/dev/ttys002\n' >"${REVAMPED_TEST_TMUX_DIR}/clients"

  # Act
  lib_run publish 'revamped_publish_add @a 1; revamped_publish_commit'

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|1|;|refresh-client|-S|-t|/dev/ttys001|;|refresh-client|-S|-t|/dev/ttys002" ]]
}

@test "publish.sh - commit with nothing pending sends nothing" {
  # Arrange
  local script=revamped_publish_commit

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ ! -e "${REVAMPED_TEST_TMUX_ARGV}" ]]
}

@test "publish.sh - commit empties the batch" {
  # Arrange
  local script='revamped_publish_add @a 1; revamped_publish_commit; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|1" ]]
}

@test "publish.sh - an empty value stays an argument" {
  # Arrange
  local script='revamped_publish_add @a ""; revamped_publish_add @b 2; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a||;|set-option|-gq|@b|2" ]]
}

@test "publish.sh - a newline inside a value becomes a space" {
  # Arrange
  local script='revamped_publish_add_raw @a "one
two"; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|one two" ]]
}

@test "publish.sh - a trailing semicolon is escaped" {
  # Arrange
  local script='revamped_publish_add_raw @a "x;"; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == 'set-option|-gq|@a|x\;' ]]
}

@test "publish.sh - a semicolon inside a value is kept" {
  # Arrange
  local script='revamped_publish_add_raw @a "a;b"; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|a;b" ]]
}

@test "publish.sh - a displayed value doubles its percent signs" {
  # Arrange
  local script='revamped_publish_add @a "100%#[fg=red]"; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|100%%#[fg=red]" ]]
}

@test "publish.sh - a raw value keeps its percent signs" {
  # Arrange
  local script='revamped_publish_add_raw @a 100%; revamped_publish_commit'

  # Act
  lib_run publish "${script}"

  # Assert
  actual="$(sent)"
  [[ "${actual}" == "set-option|-gq|@a|100%" ]]
}

@test "publish.sh - a format a person set fills its fields in order and keeps a literal percent" {
  # Arrange
  local spec='W %sG C %sG %s%%'

  # Act
  lib_run publish "revamped_publish_format '${spec}' 1.5 2 30"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "W 1.5G C 2G 30%" ]]
}

@test "publish.sh - a format a person set keeps a decimal dot under a comma locale" {
  # Arrange
  local spec='%.1f'

  # Act
  LC_ALL=pt_BR.UTF-8 lib_run publish "revamped_publish_format '${spec}' 2.25"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "2.2" ]]
}

@test "publish.sh - a format with fewer fields than values leaves the rest out" {
  # Arrange
  local spec='%s'

  # Act
  lib_run publish "revamped_publish_format '${spec}' a b"

  # Assert
  [[ "${output}" == "a" ]]
}

@test "publish.sh - placeholders wraps a placeholder a tier drops in the full, medium and compact forms" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders 'L #{t_a} #{t_b} #{t_a} R' '#{t_' 'a b' '#{E:@t_' '}' 'a' 'off'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == 'L #{?#{e|>=:#{client_width},200},#{E:@t_a},#{?#{e|>=:#{client_width},120},#{E:@t_a},}} #{?#{e|>=:#{client_width},200},#{E:@t_b},#{?#{e|>=:#{client_width},120},,}} #{?#{e|>=:#{client_width},200},#{E:@t_a},#{?#{e|>=:#{client_width},120},#{E:@t_a},}} R' ]]
}

@test "publish.sh - placeholders maps a placeholder written name=kind to the kind's target and tier list" {
  # Arrange
  local script="revamped_publish_breakpoints off; revamped_publish_placeholders '#{m}|#{m_icon}|#{m_x}' '#{' 'm=now m_icon=icon' '<' '>' 'all' 'all'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '<now>|<icon>|#{m_x}' ]]
}

@test "publish.sh - placeholders leaves a placeholder every tier keeps without a conditional" {
  # Arrange
  local script="revamped_publish_breakpoints '90 150'; revamped_publish_placeholders '#{t_a}|#{t_b}' '#{t_' 'a b' '#(job ' ')' 'all' 'a'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '#(job a)|#{?#{e|>=:#{client_width},150},#(job b),#{?#{e|>=:#{client_width},90},#(job b),}}' ]]
}

@test "publish.sh - breakpoints take two rising widths, and anything else keeps the defaults" {
  # Arrange
  local script="for value in '90 150' '150 90' 'abc' '100 150 200' '150' '90 1x'; do revamped_publish_breakpoints \"\${value}\"; printf '%s-%s;' \"\${REVAMPED_PUBLISH_LOW}\" \"\${REVAMPED_PUBLISH_HIGH}\"; done"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '90-150;120-200;120-200;120-200;120-200;120-200;' ]]
}

@test "publish.sh - breakpoints off keeps every placeholder full in every width" {
  # Arrange
  local script="revamped_publish_breakpoints off; revamped_publish_placeholders '#{t_a}' '#{t_' 'a' '#(j ,%%' ')' 'off' 'off'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '#(j ,%%a)' ]]
}

@test "publish.sh - a branch escapes its own commas and braces, keeps a nested format's and an escaped pair, and doubles every percent" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '#{t_a}' '#{t_' 'a' '#(t x,y} %%s #{?#{==:1,1},n1,n2} #,## ' '#' 'off' 'off'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#(t x#,y#} %%%%s #{?#{==:1,1},n1,n2} #,## a#,#{?#{e|>=:#{client_width},120},,}}' ]]
}

tier_client() {
  "${TIER_TMUX}" -S "${TIER_INNER}" -f /dev/null new-session -d -s inner
  "${TIER_TMUX}" -S "${TIER_INNER}" set-option -g status-right "$1"
  "${TIER_TMUX}" -S "${TIER_OUTER}" -f /dev/null new-session -d -s outer -x "$2" -y 5 "'${TIER_TMUX}' -S '${TIER_INNER}' attach -t inner"
}

tier_shows() {
  local screen delay
  "${TIER_TMUX}" -S "${TIER_OUTER}" resize-window -t outer -x "$1"
  for delay in 0.01 0.02 0.05 0.1 0.2 0.5 1 1 2; do
    screen="$("${TIER_TMUX}" -S "${TIER_OUTER}" capture-pane -p -t outer)"
    [[ "${screen}" == *"$2"* ]] && return 0
    sleep "${delay}"
  done
  return 1
}

tier_cycle() {
  while [[ "$#" -ge 2 ]]; do
    tier_shows "$1" "$2" && printf '%s ' "$2"
    shift 2
  done
}

@test "publish.sh - a client draws the full, medium and compact form as its width crosses the breakpoints" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '[#{t_a}][#{t_b}][#{t_c}]' '#{t_' 'a b c' 'FORM' '' 'a b' 'a'"
  lib_run publish "${script}"
  tier_client "${output}" 250

  # Act
  run tier_cycle 250 '[FORMa][FORMb][FORMc]' 150 '[FORMa][FORMb][]' 90 '[FORMa][][]'

  # Assert
  [[ "${output}" == "[FORMa][FORMb][FORMc] [FORMa][FORMb][] [FORMa][][] " ]]
}

@test "publish.sh - a client draws a nested format, a comma and a percent inside a tier as written" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '#{t_a}' '#{t_' 'a' 'A#{?#{==:1,1},n1,n2}Z,50%%' '' 'off' 'off'"
  lib_run publish "${script}"
  tier_client "${output}" 250

  # Act
  run tier_cycle 250 'An1Z,50%a'

  # Assert
  [[ "${output}" == "An1Z,50%a " ]]
}

@test "publish.sh - a placeholder with short forms points each tier at its own form" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '#{t_a}|#{t_b}' '#{t_' 'a b' '#(job ' ')' 'all' 'all' 'a' ' '"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#(job a),#{?#{e|>=:#{client_width},120},#(job a medium),#(job a compact)}}|#(job b)' ]]
}

@test "publish.sh - a tier that drops a placeholder with short forms draws nothing there" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '#{t_a}' '#{t_' 'a' '#{E:@t_' '}' 'a' 'off' 'all' '_'"

  # Act
  lib_run publish "${script}"

  # Assert
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#{E:@t_a},#{?#{e|>=:#{client_width},120},#{E:@t_a_medium},}}' ]]
}

@test "publish.sh - a client draws the full, medium and compact form of one placeholder as its width crosses the breakpoints" {
  # Arrange
  local script="revamped_publish_breakpoints ''; revamped_publish_placeholders '[#{t_a}]' '#{t_' 'a' '#{E:@t_' '}' 'all' 'all' 'a' '_'"
  lib_run publish "${script}"
  tier_client "${output}" 250
  "${TIER_TMUX}" -S "${TIER_INNER}" set-option -g @t_a LONGFORM
  "${TIER_TMUX}" -S "${TIER_INNER}" set-option -g @t_a_medium MIDFORM
  "${TIER_TMUX}" -S "${TIER_INNER}" set-option -g @t_a_compact TINY

  # Act
  run tier_cycle 250 '[LONGFORM]' 150 '[MIDFORM]' 90 '[TINY]'

  # Assert
  [[ "${output}" == "[LONGFORM] [MIDFORM] [TINY] " ]]
}
