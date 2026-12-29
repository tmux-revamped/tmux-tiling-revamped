#!/bin/sh

[ -n "${TILING_REVAMPED_TILING_LOADED:-}" ] && return 0
TILING_REVAMPED_TILING_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/tmux.sh
. "${REVAMPED_LIB}/tmux.sh"
# shellcheck source=SCRIPTDIR/../lib/log.sh
REVAMPED_LOG_NS=tiling-revamped . "${REVAMPED_LIB}/log.sh"

tiling_revamped_format() {
  tiling_revamped_format_out="" tiling_revamped_format_sep=""
  for tiling_revamped_format_name in ${TILING_REVAMPED_NAMES}; do
    tiling_revamped_format_out="${tiling_revamped_format_out}${tiling_revamped_format_sep}#{@tiling_revamped_${tiling_revamped_format_name}}"
    tiling_revamped_format_sep="	"
  done
  while IFS='	' read -r tiling_revamped_format_name tiling_revamped_format_item; do
    tiling_revamped_format_out="${tiling_revamped_format_out}	${tiling_revamped_format_item}"
  done <<STATE
${TILING_REVAMPED_STATE}
STATE
}

tiling_revamped_resolve() {
  tiling_revamped_rows="${TILING_REVAMPED_SETTINGS}" tiling_revamped_state="${TILING_REVAMPED_STATE}" tiling_revamped_live="$1" awk "${REVAMPED_TMUX_CODEC}"'
    BEGIN {
      count = split(ENVIRON["tiling_revamped_rows"], rows, "\n")
      split(ENVIRON["tiling_revamped_live"], live, "\t")
      for (i = 1; i <= count; i++) {
        split(rows[i] "\t", field, "\t")
        from = (live[i] != "") ? 1 : 0
        value = from ? live[i] : revamped_encode(field[2])
        key = "TILING_REVAMPED_" toupper(field[1])
        if (key in ENVIRON) { value = revamped_encode(ENVIRON[key]); from = 2 }
        if (field[1] ~ /^key_/ && (value == "off" || value == "none")) { value = "" }
        print "S_" field[1] "\t" from "\t" value
      }
      states = split(ENVIRON["tiling_revamped_state"], rows, "\n")
      for (i = 1; i <= states; i++) {
        split(rows[i], field, "\t")
        print "W_" field[1] "\t0\t" live[count + i]
      }
    }
  '
}

revamped_log_enabled() {
  tiling_revamped_log_on="${TILING_REVAMPED_S_enable_logging}"
  [ -n "${tiling_revamped_log_on}" ] || tiling_revamped_log_on=$(revamped_tmux_get @tiling_revamped_enable_logging)
  [ "${tiling_revamped_log_on}" = 1 ]
}

tiling_revamped_load() {
  tiling_revamped_format
  tiling_revamped_load_live=$(revamped_tmux_fields "${tiling_revamped_format_out}") || return
  tiling_revamped_load_rows=$(tiling_revamped_resolve "${tiling_revamped_load_live}") || return
  TILING_REVAMPED_RIDE="" TILING_REVAMPED_SET=" "
  while IFS='	' read -r tiling_revamped_load_name tiling_revamped_load_from tiling_revamped_load_value; do
    revamped_tmux_decode "${tiling_revamped_load_value}" || return
    eval "TILING_REVAMPED_${tiling_revamped_load_name}=\${REVAMPED_TMUX_VALUE}"
    [ "${tiling_revamped_load_from}" = 0 ] || TILING_REVAMPED_SET="${TILING_REVAMPED_SET}${tiling_revamped_load_name#S_} "
    [ "${tiling_revamped_load_from}" != 2 ] || tiling_revamped_ride "${tiling_revamped_load_name#S_}" "${REVAMPED_TMUX_VALUE}"
  done <<ROWS
${tiling_revamped_load_rows}
ROWS
}

tiling_revamped_quote() {
  revamped_tmux_swap "'" "'\\''" "$1"
  revamped_tmux_swap "#" "'\"\$(printf '%b' '\\0043')\"'" "${REVAMPED_TMUX_VALUE}"
  REVAMPED_TMUX_VALUE="'${REVAMPED_TMUX_VALUE}'"
}

tiling_revamped_ride() {
  tiling_revamped_ride_name=$(printf '%s\n' "$1" | tr '_' '-') || return
  tiling_revamped_quote "$2"
  TILING_REVAMPED_RIDE="${TILING_REVAMPED_RIDE} --${tiling_revamped_ride_name}=${REVAMPED_TMUX_VALUE}"
}

tiling_revamped_command() {
  tiling_revamped_quote "${TILING_REVAMPED_TOOL}"
  TILING_REVAMPED_COMMAND="${REVAMPED_TMUX_VALUE}${TILING_REVAMPED_RIDE} $1"
}

tiling_revamped_on() {
  case "$1" in
  1 | true) return 0 ;;
  *) return 1 ;;
  esac
}

tiling_revamped_number() {
  case "$1" in
  '' | *[!0-9]*) TILING_REVAMPED_NUMBER="$2" ;;
  *)
    TILING_REVAMPED_NUMBER="$1"
    [ "${TILING_REVAMPED_NUMBER}" -ge "$3" ] || TILING_REVAMPED_NUMBER="$3"
    [ "${TILING_REVAMPED_NUMBER}" -le "$4" ] || TILING_REVAMPED_NUMBER="$4"
    ;;
  esac
}

tiling_revamped_say() {
  tmux display-message "tiling-revamped: $1" 2>/dev/null || :
}

tiling_revamped_fail() {
  revamped_log_error "$1" "$2"
  printf 'tiling-revamped: %s\n' "$2" >&2
  return 1
}

tiling_revamped_emit() {
  for tiling_revamped_emit_arg in "$@"; do
    revamped_tmux_word "${tiling_revamped_emit_arg}"
    TILING_REVAMPED_PLAN="${TILING_REVAMPED_PLAN}${REVAMPED_TMUX_VALUE:-${TILING_REVAMPED_EMPTY}}
"
  done
  TILING_REVAMPED_PLAN="${TILING_REVAMPED_PLAN}
"
}

tiling_revamped_word() {
  tiling_revamped_word_line="$1"
  [ "${tiling_revamped_word_line}" != "${TILING_REVAMPED_EMPTY}" ] || tiling_revamped_word_line=""
  revamped_tmux_unword "${tiling_revamped_word_line}" || return
  case "${REVAMPED_TMUX_VALUE}" in
  *\;) REVAMPED_TMUX_VALUE="${REVAMPED_TMUX_VALUE%;}\\;" ;;
  *) : ;;
  esac
}

tiling_revamped_flush() {
  set --
  tiling_revamped_flush_sep=""
  while IFS= read -r tiling_revamped_flush_line; do
    if [ -z "${tiling_revamped_flush_line}" ]; then
      [ "$#" -eq 0 ] || tiling_revamped_flush_sep=";"
      continue
    fi
    [ -z "${tiling_revamped_flush_sep}" ] || set -- "$@" "${tiling_revamped_flush_sep}"
    tiling_revamped_flush_sep=""
    tiling_revamped_word "${tiling_revamped_flush_line}" || return
    set -- "$@" "${REVAMPED_TMUX_VALUE}"
  done <<PLAN
${TILING_REVAMPED_PLAN}
PLAN
  TILING_REVAMPED_PLAN=""
  [ "$#" -gt 0 ] || return 0
  tmux "$@" 2>/dev/null
}

tiling_revamped_window_option() {
  tiling_revamped_emit set-option -wq "@tiling_revamped_$1" "$2"
}

tiling_revamped_pane_ids() {
  tiling_revamped_pane_ids_raw=$(tmux list-panes -F '#{pane_id}' 2>/dev/null) || tiling_revamped_pane_ids_raw=""
  TILING_REVAMPED_PANES=""
  for tiling_revamped_pane_ids_one in ${tiling_revamped_pane_ids_raw}; do
    TILING_REVAMPED_PANES="${TILING_REVAMPED_PANES}${TILING_REVAMPED_PANES:+ }${tiling_revamped_pane_ids_one}"
  done
}
