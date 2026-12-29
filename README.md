<h1 align="center">tmux-tiling-revamped</h1>

<div align="center">

<strong>Tiling window management for tmux: eight layouts including BSP dwindle and spiral, with layout undo.</strong>

English &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-tiling-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-tiling-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-tiling-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-tiling-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#quick-start">Quick start</a> &nbsp;|&nbsp;
  <a href="#usage">Usage</a> &nbsp;|&nbsp;
  <a href="#keys">Keys</a> &nbsp;|&nbsp;
  <a href="#options">Options</a> &nbsp;|&nbsp;
  <a href="#screens">Screens</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="tmux arranging panes with the dwindle, spiral and main layouts, then undoing and redoing, by key" width="800">
</p>

```console
$ tiling-revamped info
Layout:      dwindle
Panes:       4
Orientation: brvc (bottom-right, vertical, corner)
Master:      60%
BSP split:   50%
Undo depth:  0
```

Every layout is computed in one pass and reaches tmux in one call. The plugin keeps the layout when panes are added, closed or resized, and keeps an undo history per window.

---

## Quick start

### Prerequisites

| Tool | Version | Used for |
| :------- | :------- | :------- |
| tmux | 3.2 or later | an older tmux shows a message at load and binds nothing |
| fzf | optional | the pickers; 0.53.0 or later opens with `--tmux`, an older one runs in a popup. Without fzf the layout picker uses gum or a numbered list |
| fd | optional | the project launcher, which uses `find` without it |
| gum | optional | the drawn interface; without it every command prints plain text |

### Install

```tmux
set -g @plugin 'tmux-revamped/tmux-tiling-revamped'
```

Then press `prefix + I`. Without TPM, clone the repository and run its entry point from `~/.tmux.conf`:

```bash
git clone https://github.com/tmux-revamped/tmux-tiling-revamped ~/.tmux/plugins/tmux-tiling-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-tiling-revamped/tiling-revamped.tmux
```

`make install` in the clone also puts `tiling-revamped` in `~/.local/bin`, with its man page and completions under `~/.local/share`.

### Verify

```bash
~/.tmux/plugins/tmux-tiling-revamped/bin/tiling-revamped doctor
```

## Usage

Every key runs a command of `tiling-revamped`, so a key, a popup and a script reach the same code. Run with no command on a terminal, it offers a menu. `man tiling-revamped` documents every command and setting.

```bash
tiling-revamped layout dwindle brvc
tiling-revamped rotate 180
tiling-revamped preset save dev
tiling-revamped --split-ratio 70 layout dwindle
```

| Command | What it does |
| :------- | :------- |
| `tiling-revamped layout NAME [FLAGS]` | apply a layout |
| `tiling-revamped balance` | reset the splits of the current layout |
| `tiling-revamped equalize` | even the panes, ignoring the layout |
| `tiling-revamped rotate [90\|180\|270]` | turn a dwindle or spiral layout |
| `tiling-revamped flip [h\|v]` | mirror a dwindle or spiral layout |
| `tiling-revamped promote` | swap the pane with the master |
| `tiling-revamped circulate [next\|prev]` | shift every pane one place |
| `tiling-revamped autosplit` | split the pane along its longer side |
| `tiling-revamped focus-resize` | grow the focused pane |
| `tiling-revamped resize-master [grow\|shrink]` | resize the master pane |
| `tiling-revamped sync` | toggle synchronize-panes |
| `tiling-revamped swap [U\|D\|L\|R]` | swap with a neighbour |
| `tiling-revamped swap-pick` | swap with a pane chosen in fzf |
| `tiling-revamped swap-biggest` | swap with the largest pane |
| `tiling-revamped pick` | the layout picker |
| `tiling-revamped cycle [next\|prev]` | the next layout of the cycle |
| `tiling-revamped undo` | the previous layout |
| `tiling-revamped redo` | the undone layout |
| `tiling-revamped smart-borders` | hide the border of a lone pane |
| `tiling-revamped pane-jump` | jump to any pane of any session |
| `tiling-revamped mark NAME` | name the pane |
| `tiling-revamped unmark [NAME]` | remove a name |
| `tiling-revamped jump [NAME]` | go to a named pane |
| `tiling-revamped scratchpad [NAME] [COMMAND]` | a popup with its own session |
| `tiling-revamped preset save\|apply [NAME]` | save or apply a preset |
| `tiling-revamped workspace N` | window N, created when missing |
| `tiling-revamped move-to-workspace N` | move the pane to window N |
| `tiling-revamped back-and-forth` | the window last left |
| `tiling-revamped project` | open a project in a new window |
| `tiling-revamped focus-back` | the pane focused before |
| `tiling-revamped focus-forward` | the pane focused after |
| `tiling-revamped dynamic-layout` | the layout for the pane count |
| `tiling-revamped app-rules` | act on the pane's command |
| `tiling-revamped focus-record` | record the focused pane |
| `tiling-revamped restore-layouts` | apply every window's stored layout |
| `tiling-revamped info [--json]` | the layout state of this window |
| `tiling-revamped status` | the layout behind a glyph, for scripts |
| `tiling-revamped validate [fix]` | check the stored layout |
| `tiling-revamped help-overlay` | the keys, in a popup |
| `tiling-revamped apply` | bind the keys and hooks |
| `tiling-revamped doctor` | one row per dependency |
| `tiling-revamped version` | the version, then the tmux version |
| `tiling-revamped help` | the help page |

## Layouts

| Layout | Arrangement |
| :------- | :------- |
| `dwindle` | binary space partition: each new pane takes half of the remaining space, toward a corner |
| `spiral` | the same partition with the pane order reversed at each depth |
| `grid` | tmux's even `tiled` layout |
| `main-center` | a wide center pane between a left and a right column |
| `main-vertical` | the master pane on the left at `@tiling_revamped_master_ratio` percent of the width |
| `main-horizontal` | the master pane on top at the same ratio of the height |
| `monocle` | zooms the focused pane; the same command again unzooms it |
| `deck` | every pane at full height, side by side |

`dwindle` and `spiral` take a four-letter flag string, `brvc` by default: `t` or `b`, `l` or `r` for the corner the panes cascade toward, `h` or `v` for the first split, `c` for dwindle or `s` for spiral.

## Keys

Every default is `prefix` then `M-` and an uppercase letter, a range stock tmux leaves unbound and the family reserves for this plugin. Each key has an option `@tiling_revamped_key_<action>`; `off` or `none` binds nothing, and an option set to nothing means its default.

| Key | Action | Option |
| :------- | :------- | :------- |
| `M-A` | split along the longer side | `@tiling_revamped_key_autotile` |
| `M-B` | balance | `@tiling_revamped_key_balance` |
| `M-C` | circulate | `@tiling_revamped_key_circulate` |
| `M-D` | dwindle | `@tiling_revamped_key_dwindle` |
| `M-E` | equalize | `@tiling_revamped_key_equalize` |
| `M-F` | flip | `@tiling_revamped_key_flip` |
| `M-G` | grow the master pane | `@tiling_revamped_key_master_grow` |
| `M-H` | main-horizontal | `@tiling_revamped_key_main_horizontal` |
| `M-I` | help overlay | `@tiling_revamped_key_help` |
| `M-J` | jump to a mark | `@tiling_revamped_key_jump` |
| `M-K` | mark the pane | `@tiling_revamped_key_mark` |
| `M-L` | layout picker | `@tiling_revamped_key_pick_layout` |
| `M-M` | promote to master | `@tiling_revamped_key_promote` |
| `M-N` | focus forward | `@tiling_revamped_key_focus_forward` |
| `M-O` | cycle layouts | `@tiling_revamped_key_cycle` |
| `M-P` | focus back | `@tiling_revamped_key_focus_back` |
| `M-Q` | jump to any pane | `@tiling_revamped_key_pane_jump` |
| `M-R` | rotate | `@tiling_revamped_key_rotate` |
| `M-S` | spiral | `@tiling_revamped_key_spiral` |
| `M-T` | scratchpad | `@tiling_revamped_key_scratchpad` |
| `M-U` | undo | `@tiling_revamped_key_undo` |
| `M-V` | main-vertical | `@tiling_revamped_key_main_vertical` |
| `M-W` | swap with the largest pane | `@tiling_revamped_key_swap_biggest` |
| `M-X` | shrink the master pane | `@tiling_revamped_key_master_shrink` |
| `M-Y` | synchronize panes | `@tiling_revamped_key_sync` |
| `M-Z` | redo | `@tiling_revamped_key_redo` |

Unbound until set: `@tiling_revamped_key_swap_up`, `@tiling_revamped_key_swap_down`, `@tiling_revamped_key_swap_left`, `@tiling_revamped_key_swap_right`, `@tiling_revamped_key_project` (with `@tiling_revamped_project_dir`) and `@tiling_revamped_key_pick_layout_alt`, a root-table Alt key for the picker that passes through inside vim or fzf. `@tiling_revamped_key_back_and_forth` is `Tab`, bound as `M-Tab` in workspace mode. When two actions hold one key, a key you set wins and the clash is reported. A default key you already bound yourself is left alone, and `doctor` says so.

## Options

Every option is also a command option with dashes, such as `--split-ratio 60`, and an environment variable, such as `TILING_REVAMPED_SPLIT_RATIO`; the command line wins over the environment, and the environment over the tmux option. `doctor` names any setting that holds a value the plugin does not know.

| tmux option | Default | Meaning |
| :------- | :------- | :------- |
| `@tiling_revamped_auto_apply` | `1` | reapply the layout when panes change |
| `@tiling_revamped_enabled` | empty | window option: `1` reapplies in that window, another value does not |
| `@tiling_revamped_dynamic_layout` | empty | space-separated `count:layout` pairs |
| `@tiling_revamped_app_rules` | empty | newline-separated `pattern:action` rules |
| `@tiling_revamped_default_layout` | empty | layout of every new window |
| `@tiling_revamped_default_orientation` | `brvc` | BSP flags of a window without them |
| `@tiling_revamped_split_ratio` | `50` | first BSP split, 20 to 80 |
| `@tiling_revamped_master_ratio` | `60` | master size, 20 to 90 |
| `@tiling_revamped_main_center_ratio` | `60` | center width, 20 to 90 |
| `@tiling_revamped_resize_step` | `5` | percent per grow or shrink, 1 to 20 |
| `@tiling_revamped_focus_resize` | `0` | `1` grows the focused pane |
| `@tiling_revamped_focus_ratio` | `62` | its size, 10 to 90 |
| `@tiling_revamped_focus_history` | `0` | `1` records focus |
| `@tiling_revamped_focus_max` | `20` | history entries, 2 to 500 |
| `@tiling_revamped_cycle_layouts` | `dwindle spiral grid main-vertical main-horizontal main-center monocle deck` | the cycle order |
| `@tiling_revamped_alt_keys` | `0` | `1` binds in the root table with Alt |
| `@tiling_revamped_navigator` | `0` | `1` binds vim-aware `M-h`, `M-j`, `M-k`, `M-l` |
| `@tiling_revamped_workspaces` | `0` | `1` binds `M-0` to `M-9`, with `alt_keys` |
| `@tiling_revamped_shiftnum` | `!@#$%^&*()` | characters on Shift plus 1 to 0 |
| `@tiling_revamped_project_dir` | empty | root of the project launcher |
| `@tiling_revamped_project_depth` | `1` | folder depth searched |
| `@tiling_revamped_scratch_width` | `80%` | scratchpad width |
| `@tiling_revamped_scratch_height` | `75%` | scratchpad height |
| `@tiling_revamped_pick_width` | `60%` | picker width |
| `@tiling_revamped_pick_height` | `40%` | picker height |
| `@tiling_revamped_pick_preview_width` | `60%` | picker preview width |
| `@tiling_revamped_jump_width` | `70%` | pane jumper width |
| `@tiling_revamped_jump_height` | `60%` | pane jumper height |
| `@tiling_revamped_jump_preview_width` | `60%` | pane jumper preview width |
| `@tiling_revamped_help_width` | `50%` | help overlay width |
| `@tiling_revamped_help_height` | `60%` | help overlay height |
| `@tiling_revamped_smart_borders` | `0` | `1` hides the border of a lone pane |
| `@tiling_revamped_border_status` | `top` | border status restored |
| `@tiling_revamped_warn_conflicts` | `1` | `0` silences key conflicts |
| `@tiling_revamped_enable_logging` | `0` | `1` logs errors to `~/.tmux/tiling-revamped-logs/` |

## Automation

With `auto_apply` on, the split, kill, exit and resize hooks reapply the window's layout. `@tiling_revamped_dynamic_layout '1:monocle 2:main-vertical 3:dwindle'` picks the layout from the pane count. `@tiling_revamped_app_rules` matches a new pane's command against globs; the first match wins, `master` promotes the pane, and `float` and `scratchpad` tag it. `@revamped_theme` sets the theme of every family tool. The layout name is in the `@tiling_revamped_layout` window option, ready for a status line. `restore-layouts` reapplies every stored layout after a session restore. Marks live in `@tiling_revamped_marks`, presets in `@tiling_revamped_preset_<name>` as `layout:flags:ratio`, and the bound keys and clashes in `@tiling_revamped_bindings` and `@tiling_revamped_conflicts`.

With `alt_keys` and `workspaces` on, `M-1` to `M-9` and `M-0` switch to windows 1 to 10, Alt with the shifted digit moves the pane there, and `M-Tab` goes back.

```mermaid
graph LR
    Key[key binding] --> Tool[bin/tiling-revamped]
    Hook[tmux hook] --> Tool
    Tool --> Lib[lib]
    Lib --> Tmux[one tmux call]
    Tmux --> State[(tmux user options)]
```

## Screens

<details>
<summary>Every screen, recorded inside a real tmux with <code>make screens</code>, with each key on the status line</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/dwindle.png" alt="tiling-revamped: dwindle"><br><sub><code>dwindle</code>, from <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/spiral.png" alt="tiling-revamped: spiral"><br><sub><code>spiral</code>, from <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/grid.png" alt="tiling-revamped: grid"><br><sub><code>grid</code>, from <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-vertical.png" alt="tiling-revamped: main-vertical"><br><sub><code>main-vertical</code>, from <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/main-horizontal.png" alt="tiling-revamped: main-horizontal"><br><sub><code>main-horizontal</code>, from <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-center.png" alt="tiling-revamped: main-center"><br><sub><code>main-center</code>, from <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/monocle.png" alt="tiling-revamped: monocle"><br><sub><code>monocle</code>, from <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/deck.png" alt="tiling-revamped: deck"><br><sub><code>deck</code>, from <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rotate.png" alt="tiling-revamped: rotate"><br><sub><code>rotate</code>, from <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/flip.png" alt="tiling-revamped: flip"><br><sub><code>flip</code>, from <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/resize.png" alt="tiling-revamped: resize"><br><sub><code>resize</code>, from <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/sync.png" alt="tiling-revamped: sync"><br><sub><code>sync</code>, from <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/undo.png" alt="tiling-revamped: undo"><br><sub><code>undo</code>, from <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/redo.png" alt="tiling-revamped: redo"><br><sub><code>redo</code>, from <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/cycle.png" alt="tiling-revamped: cycle"><br><sub><code>cycle</code>, from <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/mark.png" alt="tiling-revamped: mark"><br><sub><code>mark</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/jump.png" alt="tiling-revamped: jump"><br><sub><code>jump</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/scratchpad.png" alt="tiling-revamped: scratchpad"><br><sub><code>scratchpad</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/picker.png" alt="tiling-revamped: picker"><br><sub><code>picker</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help-overlay.png" alt="tiling-revamped: help-overlay"><br><sub><code>help-overlay</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/pane-jump.png" alt="tiling-revamped: pane-jump"><br><sub><code>pane-jump</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/project.png" alt="tiling-revamped: project"><br><sub><code>project</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/swap-pick.png" alt="tiling-revamped: swap-pick"><br><sub><code>swap-pick</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/info.png" alt="tiling-revamped: info"><br><sub><code>info</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/json.png" alt="tiling-revamped: json"><br><sub><code>json</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status.png" alt="tiling-revamped: status"><br><sub><code>status</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="tiling-revamped: doctor"><br><sub><code>doctor</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/version.png" alt="tiling-revamped: version"><br><sub><code>version</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/error.png" alt="tiling-revamped: error"><br><sub><code>error</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="tiling-revamped: menu"><br><sub><code>menu</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dynamic.png" alt="tiling-revamped: dynamic"><br><sub><code>dynamic</code>, from <code>options.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/workspaces.png" alt="tiling-revamped: workspaces"><br><sub><code>workspaces</code>, from <code>options.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="tiling-revamped: themes"><br><sub><code>themes</code>, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="tiling-revamped: help"><br><sub><code>help</code>, from <code>help.tape</code></sub></td>
</tr>
</table>

</details>

## Portability

The plugin is POSIX `sh`. CI runs every suite on each row below.

| Shell | Status |
| :------ | :------- |
| `dash`, `/bin/sh` on macOS | Supported |
| `bash` 3.2 and 5.x, the system's `zsh` and Homebrew's | Supported |

| System | Status |
| :------- | :------- |
| macOS | Tahoe on Apple Silicon, with the tools it ships, Homebrew's GNU tools and Homebrew's uutils |
| Linux | Ubuntu 26.04 on x86_64 and arm64, with GNU coreutils, uutils and BusyBox |

## Development

| Command | What it runs |
| :-------- | :------------- |
| `make fmt` | shfmt `-i 2` on every script |
| `make lint` | shfmt, ShellCheck, mandoc, yamllint and actionlint, at zero findings |
| `make test` | The bats suites under the system `sh` |
| `make test-all` | The suites under every installed shell, both builds of bash and zsh on macOS |
| `make test-linux` | The suites in an Ubuntu container |
| `make coverage` | bashcov on this Mac and in the Ubuntu container, merged and gated at 100 percent |
| `make screens` | The screens above, recorded from the real plugin inside tmux with VHS, on macOS |
| `make install` | The command, its man page and completions under `PREFIX` |

On macOS, `brew bundle` installs every tool these targets call, from the [`Brewfile`](Brewfile).

Commits follow the conventional commit format and go straight to `main`. After a green `ci` run on `main`, `release.yml` runs semantic-release: every `feat` or `fix` since the last tag publishes a release, stamps the version constant and adds the notes to [`CHANGELOG.md`](CHANGELOG.md).

## License

[MIT](LICENSE), copyright Gustavo Franco.

<!-- family:begin -->

## The tmux-revamped family

This plugin is one member of the tmux-revamped family. Every member carries the same contract in [`FAMILY.md`](FAMILY.md) and the same shared library, and they are built to be installed together: no member claims a key or a tmux option that another member claims.

A defect found in one member is hunted across all of them before the fix is called done.

| Member | What it does |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | Edit your tmux config, save, and watch it reload itself, no key, no command |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | Battery status for your tmux status bar, without ever blocking the status render |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | Every connected Bluetooth device and its battery in your tmux status bar, without blocking the render |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPU load, temperature, and frequency in your tmux status bar, without ever blocking the render |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | Disk usage for your tmux status bar, without ever blocking the status render |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | Pick a URL, path, hash or any other token off the screen with fzf and type it at the cursor, in pure shell |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | Switch to, kill, rename or create tmux sessions, windows and panes from fzf pickers in a popup |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | Show the active pane's git branch, changes and provider counts in the tmux status bar without blocking it |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | GPU load, temperature, clock, power and memory in the tmux status bar, from NVIDIA, AMD, Intel and Apple GPUs |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | Current Kubernetes context and namespace in the tmux status bar, parsed from kubeconfig without kubectl |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | Open any terminal app in a tmux popup, window or split from one menu, starting at the project root |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | Capture any pane to a file: live logging, full scrollback, or a one-shot screenshot |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | Now playing in your tmux status bar, without ever blocking the status render |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | Network throughput in your tmux status bar, without ever blocking the render |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | Pane and window management bindings for tmux, version aware, vim friendly, every prefix key can be disabled |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | Save every tmux session, window and pane, auto-save on a timer, and restore it all after a reboot |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | The starting point for a tmux-revamped plugin: shared library, bats harness and CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | A Pomodoro timer in the tmux status bar that keeps all of its state in tmux options, with no temp files |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM, swap and memory pressure in the tmux status bar, sampled in the background so the render never waits |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | Drag a window tab along the tmux status bar with the mouse to move that window |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | Send the mouse wheel to apps that scroll themselves and into tmux copy-mode everywhere else |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | Sensible tmux defaults, gated by tmux version and terminal, that leave the options you set alone |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | **this plugin**, Tiling window management for tmux: eight layouts including BSP dwindle and spiral, with layout undo |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | Local and world clocks for the tmux status bar, colored by time of day, with countdowns and a DST warning |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | Weather for the tmux status bar from wttr.in, fetched in the background so the status line never waits |

<!-- family:end -->
