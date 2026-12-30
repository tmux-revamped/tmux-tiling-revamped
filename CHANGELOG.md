# Changelog

## [4.0.0](https://github.com/tmux-revamped/tmux-tiling-revamped/compare/v3.0.5...v4.0.0) (2026-12-30)

### Build System

* **release:** read breaking-change footers ([b01fd55](https://github.com/tmux-revamped/tmux-tiling-revamped/commit/b01fd55272b8660d0668e0033efa738180b213f0))

### BREAKING CHANGES

* **release:** 3.0.5 already holds the POSIX rewrite, which moved
  the entry point from tmux-tiling-revamped.tmux to tiling-revamped.tmux
  and replaced the scripts under src/ with bin/tiling-revamped;
  [@tiling](https://github.com/tiling)_revamped_auto_apply defaults to 1, and a tmux option set to
  nothing means its default. This release marks that break with a major
  version.

## [3.0.5](https://github.com/tmux-revamped/tmux-tiling-revamped/compare/v3.0.4...v3.0.5) (2026-12-30)

### Bug Fixes

* **ci:** take the family Gemfile.lock ([d676e13](https://github.com/tmux-revamped/tmux-tiling-revamped/commit/d676e13661b32ee453194ed5c6ede3bbc6f41068))

## [3.0.4](https://github.com/tmux-revamped/tmux-tiling-revamped/compare/v3.0.3...v3.0.4) (2026-11-19)

### Bug Fixes

* say why a key cannot act ([bcdf6c7](https://github.com/tmux-revamped/tmux-tiling-revamped/commit/bcdf6c7bc7a5d3887e7fd9ff72cb1a63c33b5838))

## [3.0.3] - 2026-11-17

### Fixed

* The project launcher opened the wrong folder when the project's path held
  a `#` that tmux reads as a format, such as `#S`. The folder is now handed
  to tmux with each `#` doubled.
* The vim navigator and the alternate layout picker key did not recognise
  vim by its process name where `ps` is BusyBox's, which cannot list a TTY.
  They now fall back to the pane's foreground command.

## [3.0.2] - 2026-11-17

### Fixed

* A popup wrote a `#` of the checkout path, of the scratchpad command or of
  a key in the help overlay into its command as it was, which a tmux that
  expands formats there reads as a format. Each `#` is now written through
  `printf '%b'`, so the popups read the same on every tmux version.
* A scratchpad command holding a single quote no longer breaks the popup.

## [3.0.1] - 2026-10-27

### Fixed

* The help overlay prints a key, action or conflict holding a single quote on
  every bash. The escape was built with a pattern substitution whose
  replacement held a backslash, which bash 3.2, the `/bin/bash` on macOS,
  processes differently from bash 4 and later, so the popup command broke.
* The project launcher lists projects when `@tiling_revamped_project_dir`
  contains a `|`, a `[` or another `sed` metacharacter. The directory prefix was
  stripped with a `sed` expression built from the path; it is now removed as
  plain text.
* A `~` in `@tiling_revamped_project_dir` expands to a home directory that
  contains an `&`. On bash 5.2 and later an unquoted `&` in a substitution's
  replacement stands for the matched text, so the tilde came back unexpanded.

## [3.0.0] - 2026-10-17

### Fixed

* Key bindings and hooks work when the plugin lives in a directory whose path
  contains a space, a quote or a `#`. The path is now shell-quoted and
  `#`-escaped in every `run-shell` command; before, `/bin/sh` split it and every
  key answered with exit 127.
* Jumping to a mark or applying a preset without a name opens the fzf picker in
  a popup. It used to start fzf inside the `run-shell` job, which has no
  terminal, so the picker never appeared.
* Directional swap moves the pane. It asked tmux for the targets `{U}`, `{D}`,
  `{L}` and `{R}`, which tmux does not know, so the lookup failed and nothing
  was swapped. It now uses `{up-of}`, `{down-of}`, `{left-of}` and `{right-of}`.
* The layout picker, pane jumper, swap picker and project launcher check for
  fzf 0.53.0, the first release with `--tmux`. The picker used to accept
  0.44.0 and the other three never checked, so fzf 0.44 to 0.52 failed on the
  unknown flag. An older fzf now runs inside a `display-popup` instead.
* The mark prompt passes the typed name through `%%%`, which escapes quotes for
  tmux. A name containing a double quote used to break the command string.
* Undo steps back to the layout you chose before. Every split, kill and resize
  hook re-applied the layout through the same path as a user change and pushed
  a history entry each time, so undo mostly replayed the current layout. Hooks
  no longer record history, re-applying the same layout records nothing, and an
  entry equal to the head of the history is not pushed twice.
* The guard that stops hooks from re-tiling while a layout is being applied is
  now kept per window and expires after 10 seconds. It was one server-wide flag,
  so applying a layout in one window suppressed re-tiling in every other, and a
  run killed mid-apply left it set and turned auto-tiling off until restart.
* A pane closing or splitting in a background window no longer re-tiles the
  window you are looking at. The hooks now pass the window they fired for, and
  the handler skips the re-tile when that is not the active window.
* The pane jumper reaches panes in sessions whose names contain spaces, and no
  longer lands in the wrong session when one name is a prefix of another. It
  split each entry on spaces and targeted the session by name, which tmux
  prefix-matches. It now carries the pane, window and session ids in
  `|`-separated fields and targets those.
* `restore-layouts` re-applies stored layouts in every session, not only the
  current one, and leaves each session on the window it was showing. Each
  window's layout is applied with `TMUX_PANE` set to that window's active pane,
  so the layout commands act on the window being restored.
* The README no longer documents `@tiling_revamped_min_pane_width` and
  `@tiling_revamped_min_pane_height`. Nothing called the size guard that read
  them, so no layout ever refused to apply. The guard and the unused
  deprecation helper are removed.
* `doctor` reports FAIL for tmux 3.0 and 3.1. It compared only the major
  version, so anything from 3.0 up passed although the plugin needs 3.2.

### Changed

* **Breaking:** every default key moved to `M-` plus an uppercase letter, a
  range stock tmux leaves unbound and the tmux-revamped family reserves for
  this plugin, so no default replaces a tmux key or another family plugin's
  key. Old -> new: dwindle `d` -> `M-D`, spiral `D` -> `M-S`, balance `b` ->
  `M-B`, equalize `B` -> `M-E`, promote `m` -> `M-M`, rotate `.` -> `M-R`, flip
  `,` -> `M-F`, circulate `C-r` -> `M-C`, autotile `C-d` -> `M-A`, cycle `o` ->
  `M-O`, mark `M` -> `M-K`, jump `j` -> `M-J`, scratchpad `g` -> `M-T`,
  main-vertical `v` -> `M-V`, main-horizontal `V` -> `M-H`, master grow `+` ->
  `M-G`, master shrink `-` -> `M-X`, sync `S` -> `M-Y`, layout picker `p` ->
  `M-L`, undo `u` -> `M-U`, redo `r` -> `M-Z`, help `?` -> `M-I`, swap with
  biggest `=` -> `M-W`, focus back `[` -> `M-P`, focus forward `]` -> `M-N`,
  pane jumper `P` -> `M-Q`. Set `@tiling_revamped_key_<action>` to the old key
  to keep it, for example `set -g @tiling_revamped_key_dwindle "d"`.
* With `@tiling_revamped_alt_keys 1`, a key that already starts with `M-` binds
  as itself in the root table rather than as `M-M-<key>`.
* Every key press and hook runs faster. Each library module resolved its own
  directory through a subshell, about forty per call; the dispatcher now
  resolves the library directory once and the modules reuse it.

## [2.3.0] - 2026-09-23

### Fixed

* A key that two features both resolved to no longer disables one of them
  without saying so. Every binding is now collected before any of it reaches
  tmux, a key you set outranks one the plugin defaulted, and the losing action
  stays unbound instead of overwriting the winner. Setting
  `@tiling_revamped_key_pick_layout` to `P` silently lost the layout picker to
  the pane jumper's default `P`, because the jumper was bound later.
* The navigator, workspace, project and vim-aware picker bindings went straight
  to `bind-key` and could overwrite each other in the same way. They now go
  through the same registry.
* With `@tiling_revamped_alt_keys` and `@tiling_revamped_navigator` both on, the
  navigator's `M-j` took the jump-to-mark key and nothing said so. The navigator
  still wins, and the collision is now reported.
* The entry point loads on the bash 3.2 that macOS ships as `/bin/bash`
  instead of printing a raw `declare: -A: invalid option` and binding nothing.
  Associative arrays were declared at file scope, above the version guard meant
  to prevent exactly that, and the guard used `return` outside a function, which
  is invalid when TPM runs the file through `run-shell` rather than sourcing it,
  so it never stopped anything.
* The test helper no longer exports its `tmux` override and socket path to every
  child process. A real tmux server could pick them up and run your installed
  plugins against a test socket that is deleted when the run ends, leaving those
  plugins blocked on it indefinitely.

### Added

* `@tiling_revamped_conflicts` holds every resolved key conflict after start, so
  a clobbered binding is diagnosable once the start-up message is gone.
* `@tiling_revamped_warn_conflicts` (default `1`) silences that message.

## [2.2.0] - 2026-06-30

### Added

* Dynamic layout by pane count. Map pane-count thresholds to layouts with
  `@tiling_revamped_dynamic_layout` (for example `1:monocle 2:main-vertical
  3:dwindle 5:grid`). The auto-apply hook selects the layout whose threshold is
  the greatest value not exceeding the current pane count.
* App-aware tiling rules. List newline-delimited `command:action` rules in
  `@tiling_revamped_app_rules` to auto-assign an action (`master`, `float`, or
  `scratchpad`) to a new pane based on its running command.
* Focus history stack. A capped back/forward stack of focused pane ids lives in
  a window option. Enable it with `@tiling_revamped_focus_history` and walk it
  with the focus-back (`[`) and focus-forward (`]`) keys. Closed panes are
  skipped when navigating.
* Global pane jumper. Press `P` for an fzf popup over every pane across all
  sessions with capture-pane previews. It degrades to `choose-tree` when fzf or
  a popup-capable tmux is unavailable.

## [2.1.0] - 2026-06-30

### Added

* Status-line layout indicator. The active layout name lives in the
  `@tiling_revamped_layout` window option, and a new `status` command renders it
  with a per-layout glyph for use in `status-right`.
* Help overlay. Press `?` to see every resolved keybinding in a popup that
  reflects your custom keys. Falls back to a message on tmux older than 3.2.
* Swap with biggest pane. The `swap-biggest` command swaps the focused pane with
  the largest pane by area, bound to `=` by default.
* Smart borders. With `@tiling_revamped_smart_borders` enabled, pane border
  chrome hides while a window holds one pane and returns when a second appears.
* Layout redo. The `redo` command re-applies an undone layout, bound to `r`. The
  redo stack clears on a fresh layout change.
* Workspace back-and-forth. One key toggles between the current window and the
  one most recently left.

## [2.0.2] - 2026-06-24

### Internal

* Added a `coverage` make target and a CI coverage job so line coverage is now
  gated at 95 percent, matching the rest of the plugin family.
* Moved the eight layout ASCII previews into a single `previews.sh`, excluded
  from coverage measurement, and deepened the operations and features tests.
  Coverage rose from 82 to 95 percent.
* Cleared the actionlint warnings in the workflow: dropped the unused shell
  variables and replaced an `ls` pipeline with `find`.

## [2.0.1] - 2026-06-22

### Fixed

* Setting a `@tiling_revamped_key_*` option to an empty string now disables that
  binding, as the README documents. Option lookup treated an explicit blank the
  same as unset and fell back to the default key, so keys such as `pick_layout`
  could not be disabled.
* A blank standard key no longer leaves the default bound or emits an "unknown
  key" error. Empty keys are skipped during binding.

## [2.0.0] - 2026-04-04

### Added

* Layout undo/redo with 10-entry history stack per window (prefix+u)
* Configurable BSP split ratio via `@tiling_revamped_split_ratio` (20-80)
* Workspace switching: Alt+1-9 switches windows, Alt+Shift+1-9 moves panes
* International keyboard support via `@tiling_revamped_shiftnum`
* Project launcher: fzf popup for opening project directories in new windows
* Interactive layout picker with ASCII diagram previews (from PR #2 by @shivamashtikar)
* tmux-resurrect integration: `restore-layouts` re-applies stored layouts
* Layout validation: `validate` detects and fixes stale layout metadata
* Health check: `doctor` verifies bash, tmux, fzf, and plugin state
* Layout info: `info` shows current layout, orientation, and undo depth
* Pane swap with fzf preview: `swap-pick` lists panes for targeted swapping
* Pane minimum size guard with configurable thresholds
* Help command: `tiling.sh help` prints usage reference in terminal
* 48 balance invariant tests covering all 8 layouts at pane counts 1-10
* Hook deduplication prevents accumulation on config reload
* Bash 4.0+ and tmux 3.2+ version gates with fail-fast messages
* Deprecation framework for future option migrations
* CONTRIBUTING.md with guidelines for adding layouts and operations

### Changed

* main-center layout distributes panes evenly between left and right columns
* BSP split ratio applies at depth 0 only, deeper levels remain 50/50
* Extracted `_reapply_current_layout` shared helper, deduplicated 3 operation files
* Spiral ASCII art aligned with dwindle frame structure (same geometry, different numbering)
* ASCII previews moved from .txt files to exported variables in layout modules
* Deck added to default cycle layout order
* README diagrams updated to match source preview variables

### Fixed

* BSP orientation normalization in pick-layout, cycle, presets, and new-window hook
* fzf version check validates 0.44.0 (--tmux requirement) instead of 0.19.0
* fzf preview uses inline variable expansion (exported functions don't survive tmux popup)
* Missing main-vertical/main-horizontal in presets apply_preset
* flip.sh flag replacement uses direct substitution
* Default key `p` conflict with tmux previous-window documented in conflict table

## [1.1.0] - 2026-03-25

### Added

* Layouts: main-vertical (master left, stack right) and main-horizontal (master top, stack bottom)
* Operations: resize-master (grow/shrink master pane by configurable step), sync (toggle synchronize-panes), swap-direction (swap pane with directional neighbor)
* Default layout for new windows via `@tiling_revamped_default_layout` option and `after-new-window` hook
* Alt keybinding mode via `@tiling_revamped_alt_keys` (binds all actions to `Alt+<key>` without prefix)
* Vim-aware pane navigation via `@tiling_revamped_navigator` (M-h/j/k/l with vim/nvim/fzf detection)
* Integration test suite (60 tests against a real tmux server)
* New keybindings: `v` (main-vertical), `V` (main-horizontal), `+` (grow master), `-` (shrink master), `S` (sync)
* New options: `@tiling_revamped_master_ratio`, `@tiling_revamped_resize_step`

### Fixed

* Spiral pane ordering: `_bsp_fix_pane_order()` is now called after `select-layout` so panes occupy correct BSP depth positions
* Balance operation re-applies the correct layout instead of destroying BSP topology with `even-vertical`
* Main-center layout re-resizes center pane after `move-pane` resets widths
* Scratchpad session name and command are now properly quoted
* Promote and circulate now use recursion guards when re-applying grid/deck layouts
* Grid and deck layouts use `trap RETURN` for the recursion guard, preventing leaked state on early exit
* Unmark by name now clears the pane option on the target pane

### Changed

* Default cycle order includes main-vertical and main-horizontal
* README "How It Works" rewritten to describe the actual BSP algorithm (layout string computation, not flatten-rearrange-size)

## [1.0.0] - 2026-03-20

### Added

* BSP layouts: dwindle (16 orientations) and spiral
* Built-in layouts: grid, main-center, monocle, deck
* Auto-reapplication via tmux hooks (after-split-window, after-kill-pane, pane-exited, window-resized)
* Layout operations: balance, equalize, rotate (90/180/270), flip (h/v)
* Pane operations: promote/demote, circulate (next/prev), autosplit (smart split direction)
* Focus-resize: expand focused pane toward golden ratio on focus change
* Layout cycling through configurable layout list
* Named pane marks with fzf jump-to-mark
* Named scratchpad popups via display-popup (tmux 3.2+)
* Layout presets: save and restore named configurations
* All keybindings configurable via @tiling_revamped_key_* options
* Per-window layout memory via tmux user options
* Recursion guard for hook-based auto-reapplication
* bats-core test suite
* CI for Ubuntu and macOS
