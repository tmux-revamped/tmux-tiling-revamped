# tmux-tiling-revamped

Guidance for anyone, human or agent, changing tmux-tiling-revamped. What it is and how to use it lives in [README.md](README.md).

[FAMILY.md](FAMILY.md) holds everything this plugin shares with the rest of the tmux-revamped family, and it is the same in every member. This file holds only what is exclusive to tmux-tiling-revamped, under the same headings as the agent guide of every member. Read both before changing anything; a rule that would serve the other members goes into [`FAMILY.md`](FAMILY.md) instead of here.

## Layout

| Path | Holds |
| :----- | :------ |
| [`tiling-revamped.tmux`](tiling-revamped.tmux) | The entry point TPM runs: it runs `bin/tiling-revamped apply` |
| [`bin/tiling-revamped`](bin/tiling-revamped) | The command. Every key, hook and popup runs one of its commands |
| [`lib/tiling.sh`](lib/tiling.sh) | Reading the settings and the tmux calls the rest shares |
| [`lib/layouts.sh`](lib/layouts.sh) | The eight layouts, each one awk pass and one tmux call |
| [`lib/ops.sh`](lib/ops.sh) | The pane operations, the cycle, and undo and redo |
| [`lib/features.sh`](lib/features.sh) | Marks, presets, scratchpad, workspaces, focus history, dynamic layouts, app rules and hooks |
| [`lib/pickers.sh`](lib/pickers.sh), [`lib/previews.sh`](lib/previews.sh) | The layout, pane, swap and project pickers and their previews |
| [`lib/bindings.sh`](lib/bindings.sh) | The binding plan, key conflicts and hooks |
| [`lib/report.sh`](lib/report.sh) | The help rows, `info`, `status`, `validate`, `restore-layouts` and the help overlay |
| [`lib/state.sh`](lib/state.sh) | Every global, including `TILING_REVAMPED_SETTINGS` |
| [`lib/core.sh`](lib/core.sh) | The version |
| [`lib/`](lib) | Every other file is the shared library, identical in every member |
| [`test/layouts.bats`](test/layouts.bats), [`test/operations.bats`](test/operations.bats), [`test/features.bats`](test/features.bats), [`test/entrypoint.bats`](test/entrypoint.bats), [`test/keys.bats`](test/keys.bats) | This member's suites, on a private tmux server; keys are pressed through a second client. [`test/tiling_helpers.bash`](test/tiling_helpers.bash) holds their setup |
| [`screens/`](screens) | The tapes and the recording's tmux config |
| [`examples/`](examples) | Sample configurations |

## Names

- Settings are the tmux options `@tiling_revamped_<setting>` listed in `TILING_REVAMPED_SETTINGS`, the long options with dashes, such as `--split-ratio`, and the environment variables `TILING_REVAMPED_<SETTING>`.
- It has no status placeholders. The window option `@tiling_revamped_layout` names the applied layout.
- The version constant is `TILING_REVAMPED_VERSION`.

## Behaviour

- It owns every `M-` plus uppercase letter, listed in the family key allocation.
- A layout reads every pane with one `list-panes` and sends every change to tmux in one call separated by `;`.
- A key that cannot act says why in a tmux message; the hooks stay quiet.
- State lives in tmux user options at window, pane and global scope.
- An option set to nothing means its default; `off` or `none` as a key binds nothing.

## Domain rules

- A BSP layout is built as a binary tree, turned into a tmux layout string with the 16-bit checksum tmux expects, and placed with one `select-layout` call.
- A hook re-tiles only the window it fired for.
- The mark prompt writes the typed name to `@tiling_revamped_mark_input` and `mark-input` reads it, so a quote in a name never reaches a shell.

## Release

- `TILING_REVAMPED_VERSION` in [`lib/core.sh`](lib/core.sh) holds the version. Nobody edits it by hand.
- After a green `ci` run on `main`, [`release.yml`](.github/workflows/release.yml) runs semantic-release: a `feat` or `fix` since the last tag publishes a release, [`set-version.sh`](.github/scripts/set-version.sh) stamps the constant, and the notes go into [`CHANGELOG.md`](CHANGELOG.md).

## Gaps against FAMILY.md

As of 2026-12-29, none.
