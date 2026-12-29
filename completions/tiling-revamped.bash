# shellcheck shell=bash

_tiling_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_tiling_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _tiling_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  --auto-apply | --dynamic-layout | --app-rules | --default-layout | --default-orientation | --split-ratio | --master-ratio | --main-center-ratio | --resize-step | --focus-resize | --focus-ratio | --focus-history | --focus-max | --cycle-layouts | --alt-keys | --navigator | --workspaces | --shiftnum | --project-dir | --project-depth | --scratch-width | --scratch-height | --pick-width | --pick-height | --pick-preview-width | --jump-width | --jump-height | --jump-preview-width | --help-width | --help-height | --smart-borders | --border-status | --warn-conflicts | --enable-logging | --key-dwindle | --key-spiral | --key-balance | --key-equalize | --key-promote | --key-rotate | --key-flip | --key-circulate | --key-autotile | --key-cycle | --key-mark | --key-jump | --key-scratchpad | --key-main-vertical | --key-main-horizontal | --key-master-grow | --key-master-shrink | --key-sync | --key-swap-up | --key-swap-down | --key-swap-left | --key-swap-right | --key-pick-layout | --key-pick-layout-alt | --key-undo | --key-redo | --key-help | --key-swap-biggest | --key-focus-back | --key-focus-forward | --key-pane-jump | --key-project | --key-back-and-forth)
    COMPREPLY=()
    return
    ;;
  *) ;;
  esac

  _tiling_revamped_reply -W "layout balance equalize rotate flip promote circulate autosplit focus-resize resize-master sync swap swap-pick swap-biggest pick cycle undo redo smart-borders pane-jump mark unmark jump scratchpad preset workspace move-to-workspace back-and-forth project focus-back focus-forward dynamic-layout app-rules focus-record restore-layouts info status validate help-overlay apply doctor version help --json --theme --auto-apply --dynamic-layout --app-rules --default-layout --default-orientation --split-ratio --master-ratio --main-center-ratio --resize-step --focus-resize --focus-ratio --focus-history --focus-max --cycle-layouts --alt-keys --navigator --workspaces --shiftnum --project-dir --project-depth --scratch-width --scratch-height --pick-width --pick-height --pick-preview-width --jump-width --jump-height --jump-preview-width --help-width --help-height --smart-borders --border-status --warn-conflicts --enable-logging --key-dwindle --key-spiral --key-balance --key-equalize --key-promote --key-rotate --key-flip --key-circulate --key-autotile --key-cycle --key-mark --key-jump --key-scratchpad --key-main-vertical --key-main-horizontal --key-master-grow --key-master-shrink --key-sync --key-swap-up --key-swap-down --key-swap-left --key-swap-right --key-pick-layout --key-pick-layout-alt --key-undo --key-redo --key-help --key-swap-biggest --key-focus-back --key-focus-forward --key-pane-jump --key-project --key-back-and-forth" -- "${cur}" || :
}

complete -F _tiling_revamped tiling-revamped
