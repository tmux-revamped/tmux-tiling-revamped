#!/bin/sh

[ -n "${TILING_REVAMPED_PREVIEWS_LOADED:-}" ] && return 0
TILING_REVAMPED_PREVIEWS_LOADED=1

tiling_revamped_preview() {
  case "$1" in
  dwindle)
    cat <<'PREVIEW'
Dwindle Layout (4 panes)
┌───────────────────┬───────────────────┐
│                   │                   │
│                   │         2         │
│         1         │                   │
│                   ├─────────┬─────────┤
│                   │         │         │
│                   │    3    │    4    │
└───────────────────┴─────────┴─────────┘
BSP cascade toward corner
PREVIEW
    ;;
  spiral)
    cat <<'PREVIEW'
Spiral Layout (4 panes)
┌───────────────────┬───────────────────┐
│                   │                   │
│                   │         2         │
│         1         │                   │
│                   ├─────────┬─────────┤
│                   │         │         │
│                   │    4    │    3    │
└───────────────────┴─────────┴─────────┘
BSP with spiral trajectory
PREVIEW
    ;;
  grid)
    cat <<'PREVIEW'
Grid Layout (4 panes)
┌───────────────────┬───────────────────┐
│                   │                   │
│         1         │         2         │
│                   │                   │
├───────────────────┼───────────────────┤
│                   │                   │
│         3         │         4         │
│                   │                   │
└───────────────────┴───────────────────┘
Even N x M grid distribution
PREVIEW
    ;;
  main-center)
    cat <<'PREVIEW'
Main-Center (6 panes)
┌─────────┬───────────────────┬─────────┐
│    2    │                   │    4    │
├─────────┤                   ├─────────┤
│    3    │         1         │    5    │
│         │                   ├─────────┤
│         │                   │    6    │
└─────────┴───────────────────┴─────────┘
Balanced sides, wide center pane
PREVIEW
    ;;
  main-vertical)
    cat <<'PREVIEW'
Main-Vertical (4 panes)
┌───────────────────┬───────────────────┐
│                   │         2         │
│                   ├───────────────────┤
│         1         │         3         │
│                   ├───────────────────┤
│                   │         4         │
│                   │                   │
└───────────────────┴───────────────────┘
Master left, stack right
PREVIEW
    ;;
  main-horizontal)
    cat <<'PREVIEW'
Main-Horizontal (4 panes)
┌───────────────────────────────────────┐
│                                       │
│                  1                    │
│                                       │
├───────────┬───────────┬───────────────┤
│     2     │     3     │       4       │
└───────────┴───────────┴───────────────┘
Master top, stack bottom
PREVIEW
    ;;
  monocle)
    cat <<'PREVIEW'
Monocle Layout
┌───────────────────────────────────────┐
│                                       │
│                                       │
│                  1                    │
│              [ZOOMED]                 │
│                                       │
│                                       │
└───────────────────────────────────────┘
Zoom focused pane to fullscreen
(other panes hidden behind)
PREVIEW
    ;;
  deck)
    cat <<'PREVIEW'
Deck Layout (4 panes)
┌─────────┬─────────┬─────────┬─────────┐
│         │         │         │         │
│         │         │         │         │
│    1    │    2    │    3    │    4    │
│         │         │         │         │
│         │         │         │         │
└─────────┴─────────┴─────────┴─────────┘
Full-height equal-width cards
PREVIEW
    ;;
  *) printf '%s\n' "No preview available" ;;
  esac
}
