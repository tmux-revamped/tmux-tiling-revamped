#!/bin/sh

[ -n "${REVAMPED_TMUX_LOADED:-}" ] && return 0
REVAMPED_TMUX_LOADED=1
REVAMPED_TMUX_VALUE=''
REVAMPED_TMUX_LINES='revamped-lines:'
REVAMPED_TMUX_NEWLINE='
'
REVAMPED_TMUX_CODEC='
function revamped_swap(text, from, to,   out, at) {
  out = ""
  while ((at = index(text, from)) > 0) {
    out = out substr(text, 1, at - 1) to
    text = substr(text, at + 1)
  }
  return out text
}
function revamped_encode(text) {
  return revamped_swap(revamped_swap(revamped_swap(text, "\\", "\\\\"), "\t", "\\t"), "\n", "\\n")
}
'

revamped_tmux_get() {
  if [ -n "${REVAMPED_TICKER_PREFIX:-}" ]; then
    revamped_ticker_get_option "$@" || return
    return
  fi
  revamped_tmux_get_value=$(tmux show-option -gqv "$1" 2>/dev/null) || revamped_tmux_get_value=""
  if [ -n "${revamped_tmux_get_value}" ] || [ -z "${2:-}" ]; then
    printf '%s\n' "${revamped_tmux_get_value}"
    return 0
  fi
  revamped_tmux_get_line=$(tmux show-option -gq "$1" 2>/dev/null) || revamped_tmux_get_line=""
  if [ -n "${revamped_tmux_get_line}" ]; then
    printf '\n'
    return 0
  fi
  printf '%s\n' "$2"
}

revamped_tmux_set() {
  if [ -n "${REVAMPED_TICKER_PREFIX:-}" ]; then
    revamped_ticker_set_option "$@" || return
    return
  fi
  tmux set-option -gq "$1" "$2" 2>/dev/null
}

revamped_tmux_unset() {
  tmux set-option -gqu "$1" 2>/dev/null
}

revamped_tmux_get_window() {
  revamped_tmux_get_window_value=$(tmux show-option -wqv "$1" 2>/dev/null) || revamped_tmux_get_window_value=""
  printf '%s\n' "${revamped_tmux_get_window_value:-${2:-}}"
}

revamped_tmux_set_window() {
  tmux set-option -wq "$1" "$2" 2>/dev/null
}

revamped_tmux_get_pane() {
  if [ -n "${3:-}" ]; then
    revamped_tmux_get_pane_value=$(tmux show-option -pqv -t "$3" "$1" 2>/dev/null) || revamped_tmux_get_pane_value=""
  else
    revamped_tmux_get_pane_value=$(tmux show-option -pqv "$1" 2>/dev/null) || revamped_tmux_get_pane_value=""
  fi
  printf '%s\n' "${revamped_tmux_get_pane_value:-${2:-}}"
}

revamped_tmux_set_pane() {
  if [ -n "${3:-}" ]; then
    tmux set-option -pq -t "$3" "$1" "$2" 2>/dev/null
  else
    tmux set-option -pq "$1" "$2" 2>/dev/null
  fi
}

revamped_tmux_display() {
  if [ -n "${2:-}" ]; then
    tmux display-message -p -t "$2" "$1" 2>/dev/null || printf '%s\n' "${3:-}"
  else
    tmux display-message -p "$1" 2>/dev/null || printf '%s\n' "${3:-}"
  fi
}

revamped_tmux_fields_each() {
  revamped_tmux_fields_each_rest="${revamped_tmux_fields_format}	"
  revamped_tmux_fields_each_sep=""
  while [ -n "${revamped_tmux_fields_each_rest}" ]; do
    revamped_tmux_fields_each_item="${revamped_tmux_fields_each_rest%%	*}"
    revamped_tmux_fields_each_rest="${revamped_tmux_fields_each_rest#*	}"
    revamped_tmux_fields_each_value=$(tmux display-message -p "$@" "${revamped_tmux_fields_each_item}" 2>/dev/null) || revamped_tmux_fields_each_value=""
    printf '%s' "${revamped_tmux_fields_each_sep}"
    REVAMPED_TMUX_RAW="${revamped_tmux_fields_each_value}" awk "${REVAMPED_TMUX_CODEC}"'BEGIN { printf "%s", revamped_encode(ENVIRON["REVAMPED_TMUX_RAW"]) }' || return
    revamped_tmux_fields_each_sep="	"
  done
  printf '\n'
}

revamped_tmux_fields() {
  revamped_tmux_fields_format="$1"
  if [ -n "${2:-}" ]; then
    set -- -t "$2"
  else
    set --
  fi
  revamped_tmux_fields_raw=$(tmux display-message -p "$@" "${revamped_tmux_fields_format}" 2>/dev/null) || revamped_tmux_fields_raw=""
  revamped_tmux_fields_status=0
  REVAMPED_TMUX_FORMAT="${revamped_tmux_fields_format}" REVAMPED_TMUX_RAW="${revamped_tmux_fields_raw}" awk "${REVAMPED_TMUX_CODEC}"'
    BEGIN {
      want = split(ENVIRON["REVAMPED_TMUX_FORMAT"], item, "\t")
      raw = ENVIRON["REVAMPED_TMUX_RAW"]
      have = (raw == "") ? want : split(raw, field, "[\t]")
      if (have != want) { exit 3 }
      for (i = 1; i <= want; i++) { printf "%s%s", (i > 1 ? "\t" : ""), revamped_encode(field[i]) }
      printf "\n"
    }
  ' || revamped_tmux_fields_status=$?
  case "${revamped_tmux_fields_status}" in
  0) return 0 ;;
  3) revamped_tmux_fields_each "$@" ;;
  *) return 1 ;;
  esac
}

revamped_tmux_decode() {
  case "$1" in
  *\\*)
    REVAMPED_TMUX_VALUE=$(printf '%b.' "$1") || return
    REVAMPED_TMUX_VALUE="${REVAMPED_TMUX_VALUE%.}"
    ;;
  *) REVAMPED_TMUX_VALUE="$1" ;;
  esac
}

revamped_tmux_swap() {
  revamped_tmux_swap_rest="$3"
  REVAMPED_TMUX_VALUE=""
  while :; do
    case "${revamped_tmux_swap_rest}" in
    *"$1"*)
      REVAMPED_TMUX_VALUE="${REVAMPED_TMUX_VALUE}${revamped_tmux_swap_rest%%"$1"*}$2"
      revamped_tmux_swap_rest="${revamped_tmux_swap_rest#*"$1"}"
      ;;
    *) break ;;
    esac
  done
  REVAMPED_TMUX_VALUE="${REVAMPED_TMUX_VALUE}${revamped_tmux_swap_rest}"
}

revamped_tmux_word() {
  case "$1" in
  *"${REVAMPED_TMUX_NEWLINE}"* | "${REVAMPED_TMUX_LINES}"*)
    revamped_tmux_swap "\\" "\\\\" "$1"
    revamped_tmux_swap "${REVAMPED_TMUX_NEWLINE}" "\\n" "${REVAMPED_TMUX_VALUE}"
    REVAMPED_TMUX_VALUE="${REVAMPED_TMUX_LINES}${REVAMPED_TMUX_VALUE}"
    ;;
  *) REVAMPED_TMUX_VALUE="$1" ;;
  esac
}

revamped_tmux_unword() {
  case "$1" in
  "${REVAMPED_TMUX_LINES}"*) revamped_tmux_decode "${1#"${REVAMPED_TMUX_LINES}"}" || return ;;
  *) REVAMPED_TMUX_VALUE="$1" ;;
  esac
}

revamped_tmux_current_pane() {
  revamped_tmux_display '#{pane_id}'
}

revamped_tmux_current_window() {
  revamped_tmux_display '#{window_id}'
}

revamped_tmux_pane_count() {
  revamped_tmux_display '#{window_panes}' '' 0
}

revamped_tmux_pane_width() {
  revamped_tmux_display '#{pane_width}' "${1:-}" 0
}

revamped_tmux_pane_height() {
  revamped_tmux_display '#{pane_height}' "${1:-}" 0
}

revamped_tmux_window_width() {
  revamped_tmux_display '#{window_width}' '' 0
}

revamped_tmux_window_height() {
  revamped_tmux_display '#{window_height}' '' 0
}
