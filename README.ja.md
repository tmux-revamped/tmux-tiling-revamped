<h1 align="center">tmux-tiling-revamped</h1>

<div align="center">

<strong>tmuxのタイル型ウィンドウ管理です。BSPのdwindleとspiralを含む8つのレイアウトと、レイアウトの取り消しがあります。</strong>

[English](README.md) &nbsp;|&nbsp; 日本語 &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-tiling-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-tiling-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-tiling-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-tiling-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#クイックスタート">クイックスタート</a> &nbsp;|&nbsp;
  <a href="#使い方">使い方</a> &nbsp;|&nbsp;
  <a href="#キー">キー</a> &nbsp;|&nbsp;
  <a href="#オプション">オプション</a> &nbsp;|&nbsp;
  <a href="#画面">画面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="キー操作で dwindle、spiral、main の各レイアウトを適用し、取り消してやり直す tmux" width="800">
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

レイアウトは 1 回の処理で計算し、tmux には 1 回の呼び出しで送ります。ペインの追加、終了、サイズ変更の後もレイアウトを保ち、ウィンドウごとに取り消しの履歴を持ちます。

---

## クイックスタート

### 前提条件

| ツール | バージョン | 用途 |
| :------- | :------- | :------- |
| tmux | 3.2 以降 | 古い tmux では読み込み時にメッセージを出し、何も割り当てません |
| fzf | 任意 | 各種の選択画面。0.53.0 以降は `--tmux` で開き、古い版はポップアップで動きます。fzf がなければレイアウト選択は gum か番号の一覧を使います |
| fd | 任意 | プロジェクト起動。なければ `find` を使います |
| gum | 任意 | 装飾付きの画面。なければすべてのコマンドが素のテキストを出します |

### インストール

```tmux
set -g @plugin 'tmux-revamped/tmux-tiling-revamped'
```

そのあと `prefix + I` を押します。TPM を使わない場合は、リポジトリを clone して `~/.tmux.conf` からエントリーポイントを実行します。

```bash
git clone https://github.com/tmux-revamped/tmux-tiling-revamped ~/.tmux/plugins/tmux-tiling-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-tiling-revamped/tiling-revamped.tmux
```

clone したフォルダで `make install` を実行すると、`tiling-revamped` が `~/.local/bin` に、man ページと補完が `~/.local/share` に入ります。

### 確認

```bash
~/.tmux/plugins/tmux-tiling-revamped/bin/tiling-revamped doctor
```

## 使い方

どのキーも `tiling-revamped` のコマンドを実行するので、キー、ポップアップ、スクリプトは同じコードに届きます。端末で引数なしに実行するとメニューが出ます。すべてのコマンドと設定は `man tiling-revamped` に書いてあります。

```bash
tiling-revamped layout dwindle brvc
tiling-revamped rotate 180
tiling-revamped preset save dev
tiling-revamped --split-ratio 70 layout dwindle
```

| コマンド | 内容 |
| :------- | :------- |
| `tiling-revamped layout NAME [FLAGS]` | レイアウトを適用する |
| `tiling-revamped balance` | 現在のレイアウトの分割を元に戻す |
| `tiling-revamped equalize` | レイアウトを無視してペインを均等にする |
| `tiling-revamped rotate [90\|180\|270]` | dwindle か spiral を回転する |
| `tiling-revamped flip [h\|v]` | dwindle か spiral を反転する |
| `tiling-revamped promote` | ペインをマスターと入れ替える |
| `tiling-revamped circulate [next\|prev]` | すべてのペインを 1 つずつずらす |
| `tiling-revamped autosplit` | 長い辺の方向に分割する |
| `tiling-revamped focus-resize` | フォーカス中のペインを広げる |
| `tiling-revamped resize-master [grow\|shrink]` | マスターの大きさを変える |
| `tiling-revamped sync` | synchronize-panes を切り替える |
| `tiling-revamped swap [U\|D\|L\|R]` | 隣のペインと入れ替える |
| `tiling-revamped swap-pick` | fzf で選んだペインと入れ替える |
| `tiling-revamped swap-biggest` | 最も大きいペインと入れ替える |
| `tiling-revamped pick` | レイアウト選択 |
| `tiling-revamped cycle [next\|prev]` | サイクルの次のレイアウト |
| `tiling-revamped undo` | 前のレイアウト |
| `tiling-revamped redo` | 取り消したレイアウト |
| `tiling-revamped smart-borders` | 1 枚だけのペインの枠を隠す |
| `tiling-revamped pane-jump` | 全セッションの任意のペインへ移動する |
| `tiling-revamped mark NAME` | ペインに名前を付ける |
| `tiling-revamped unmark [NAME]` | 名前を外す |
| `tiling-revamped jump [NAME]` | 名前を付けたペインへ移動する |
| `tiling-revamped scratchpad [NAME] [COMMAND]` | 専用セッションを持つポップアップ |
| `tiling-revamped preset save\|apply [NAME]` | プリセットを保存または適用する |
| `tiling-revamped workspace N` | ウィンドウ N へ移り、なければ作る |
| `tiling-revamped move-to-workspace N` | ペインをウィンドウ N へ移す |
| `tiling-revamped back-and-forth` | 直前に離れたウィンドウへ戻る |
| `tiling-revamped project` | プロジェクトを新しいウィンドウで開く |
| `tiling-revamped focus-back` | 前にフォーカスしたペイン |
| `tiling-revamped focus-forward` | 後にフォーカスしたペイン |
| `tiling-revamped dynamic-layout` | ペイン数に応じたレイアウト |
| `tiling-revamped app-rules` | ペインのコマンドに応じて処理する |
| `tiling-revamped focus-record` | フォーカス中のペインを記録する |
| `tiling-revamped restore-layouts` | 全ウィンドウの保存済みレイアウトを適用する |
| `tiling-revamped info [--json]` | このウィンドウのレイアウト状態 |
| `tiling-revamped status` | 記号付きのレイアウト名、スクリプト向け |
| `tiling-revamped validate [fix]` | 保存されたレイアウトを確認する |
| `tiling-revamped help-overlay` | キーの一覧をポップアップで表示する |
| `tiling-revamped apply` | キーとフックを登録する |
| `tiling-revamped doctor` | 依存ツールを 1 行ずつ表示する |
| `tiling-revamped version` | バージョンと tmux のバージョン |
| `tiling-revamped help` | ヘルプ |

## レイアウト

| レイアウト | 配置 |
| :------- | :------- |
| `dwindle` | 二分割の繰り返し。新しいペインは残りの半分を使い、角に向かって並びます |
| `spiral` | 同じ分割で、深さごとにペインの順番を逆にします |
| `grid` | tmux の均等な `tiled` レイアウト |
| `main-center` | 中央の広いペインを左右の列が挟みます |
| `main-vertical` | 左に幅 `@tiling_revamped_master_ratio` パーセントのマスター |
| `main-horizontal` | 上に同じ割合の高さのマスター |
| `monocle` | フォーカス中のペインを拡大し、もう一度実行すると戻します |
| `deck` | すべてのペインを全高で横に並べます |

`dwindle` と `spiral` は 4 文字のフラグを取ります。既定は `brvc` です。ペインが向かう角を `t` か `b` と `l` か `r` で、最初の分割を `h` か `v` で、dwindle を `c`、spiral を `s` で指定します。

## キー

既定のキーはすべて `prefix` のあとに `M-` と英大文字です。tmux 標準では未使用の範囲で、ファミリーがこのプラグインに割り当てています。各キーには `@tiling_revamped_key_<action>` があります。`off` か `none` は何も割り当てず、空の値は既定値を意味します。

| キー | 操作 | オプション |
| :------- | :------- | :------- |
| `M-A` | 長い辺の方向に分割 | `@tiling_revamped_key_autotile` |
| `M-B` | バランス | `@tiling_revamped_key_balance` |
| `M-C` | 循環 | `@tiling_revamped_key_circulate` |
| `M-D` | dwindle | `@tiling_revamped_key_dwindle` |
| `M-E` | 均等化 | `@tiling_revamped_key_equalize` |
| `M-F` | 反転 | `@tiling_revamped_key_flip` |
| `M-G` | マスターを広げる | `@tiling_revamped_key_master_grow` |
| `M-H` | main-horizontal | `@tiling_revamped_key_main_horizontal` |
| `M-I` | キー一覧 | `@tiling_revamped_key_help` |
| `M-J` | マークへ移動 | `@tiling_revamped_key_jump` |
| `M-K` | マークを付ける | `@tiling_revamped_key_mark` |
| `M-L` | レイアウト選択 | `@tiling_revamped_key_pick_layout` |
| `M-M` | マスターへ昇格 | `@tiling_revamped_key_promote` |
| `M-N` | フォーカスを進める | `@tiling_revamped_key_focus_forward` |
| `M-O` | レイアウトを順に切り替え | `@tiling_revamped_key_cycle` |
| `M-P` | フォーカスを戻す | `@tiling_revamped_key_focus_back` |
| `M-Q` | 任意のペインへ移動 | `@tiling_revamped_key_pane_jump` |
| `M-R` | 回転 | `@tiling_revamped_key_rotate` |
| `M-S` | spiral | `@tiling_revamped_key_spiral` |
| `M-T` | スクラッチパッド | `@tiling_revamped_key_scratchpad` |
| `M-U` | 取り消し | `@tiling_revamped_key_undo` |
| `M-V` | main-vertical | `@tiling_revamped_key_main_vertical` |
| `M-W` | 最大のペインと入れ替え | `@tiling_revamped_key_swap_biggest` |
| `M-X` | マスターを縮める | `@tiling_revamped_key_master_shrink` |
| `M-Y` | ペインの同期 | `@tiling_revamped_key_sync` |
| `M-Z` | やり直し | `@tiling_revamped_key_redo` |

設定するまで未割り当て: `@tiling_revamped_key_swap_up`、`@tiling_revamped_key_swap_down`、`@tiling_revamped_key_swap_left`、`@tiling_revamped_key_swap_right`、`@tiling_revamped_key_project`（`@tiling_revamped_project_dir` も必要）、`@tiling_revamped_key_pick_layout_alt`（root テーブルの Alt キーで選択画面を開き、vim や fzf の中ではキーをそのまま渡します）。`@tiling_revamped_key_back_and_forth` は `Tab` で、ワークスペースモードで `M-Tab` になります。2 つの操作が同じキーになると、自分で設定したキーが優先され、衝突を知らせます。自分で割り当て済みの既定キーは変更せず、`doctor` が報告します。

## オプション

どのオプションも、`--split-ratio 60` のようなコマンドオプションと、`TILING_REVAMPED_SPLIT_RATIO` のような環境変数でも指定できます。コマンドラインが環境変数より、環境変数が tmux オプションより優先されます。知らない値を持つ設定は `doctor` が示します。

| tmux オプション | 既定値 | 意味 |
| :------- | :------- | :------- |
| `@tiling_revamped_auto_apply` | `1` | ペインが変わったらレイアウトを適用し直す |
| `@tiling_revamped_enabled` | 空 | ウィンドウオプション。`1` ならそのウィンドウで適用し、他の値ならしない |
| `@tiling_revamped_dynamic_layout` | 空 | 空白区切りの `count:layout` の組 |
| `@tiling_revamped_app_rules` | 空 | 改行区切りの `pattern:action` ルール |
| `@tiling_revamped_default_layout` | 空 | 新しいウィンドウのレイアウト |
| `@tiling_revamped_default_orientation` | `brvc` | フラグのないウィンドウの BSP フラグ |
| `@tiling_revamped_split_ratio` | `50` | BSP の最初の分割、20 から 80 |
| `@tiling_revamped_master_ratio` | `60` | マスターの大きさ、20 から 90 |
| `@tiling_revamped_main_center_ratio` | `60` | 中央の幅、20 から 90 |
| `@tiling_revamped_resize_step` | `5` | 1 回の拡大縮小のパーセント、1 から 20 |
| `@tiling_revamped_focus_resize` | `0` | `1` でフォーカス中のペインを広げる |
| `@tiling_revamped_focus_ratio` | `62` | その大きさ、10 から 90 |
| `@tiling_revamped_focus_history` | `0` | `1` でフォーカスを記録する |
| `@tiling_revamped_focus_max` | `20` | 履歴の件数、2 から 500 |
| `@tiling_revamped_cycle_layouts` | `dwindle spiral grid main-vertical main-horizontal main-center monocle deck` | 切り替えの順番 |
| `@tiling_revamped_alt_keys` | `0` | `1` で root テーブルに Alt で割り当てる |
| `@tiling_revamped_navigator` | `0` | `1` で vim を考慮した `M-h`、`M-j`、`M-k`、`M-l` |
| `@tiling_revamped_workspaces` | `0` | `1` で `alt_keys` と併せて `M-0` から `M-9` |
| `@tiling_revamped_shiftnum` | `!@#$%^&*()` | Shift と 1 から 0 の文字 |
| `@tiling_revamped_project_dir` | 空 | プロジェクト起動の基点 |
| `@tiling_revamped_project_depth` | `1` | 検索するフォルダの深さ |
| `@tiling_revamped_scratch_width` | `80%` | スクラッチパッドの幅 |
| `@tiling_revamped_scratch_height` | `75%` | スクラッチパッドの高さ |
| `@tiling_revamped_pick_width` | `60%` | 選択画面の幅 |
| `@tiling_revamped_pick_height` | `40%` | 選択画面の高さ |
| `@tiling_revamped_pick_preview_width` | `60%` | 選択画面のプレビュー幅 |
| `@tiling_revamped_jump_width` | `70%` | ペイン移動の幅 |
| `@tiling_revamped_jump_height` | `60%` | ペイン移動の高さ |
| `@tiling_revamped_jump_preview_width` | `60%` | ペイン移動のプレビュー幅 |
| `@tiling_revamped_help_width` | `50%` | キー一覧の幅 |
| `@tiling_revamped_help_height` | `60%` | キー一覧の高さ |
| `@tiling_revamped_smart_borders` | `0` | `1` で 1 枚だけのペインの枠を隠す |
| `@tiling_revamped_border_status` | `top` | 戻す枠の表示位置 |
| `@tiling_revamped_warn_conflicts` | `1` | `0` でキーの衝突の通知を止める |
| `@tiling_revamped_enable_logging` | `0` | `1` でエラーを `~/.tmux/tiling-revamped-logs/` に記録する |

## 自動化

`auto_apply` が有効なら、分割、終了、サイズ変更のフックがウィンドウのレイアウトを適用し直します。`@tiling_revamped_dynamic_layout '1:monocle 2:main-vertical 3:dwindle'` はペイン数からレイアウトを選びます。`@tiling_revamped_app_rules` は新しいペインのコマンドをグロブで照合し、最初の一致が有効です。`master` は昇格し、`float` と `scratchpad` はタグを付けます。`@revamped_theme` はファミリー全体のテーマです。レイアウト名はウィンドウオプション `@tiling_revamped_layout` にあり、ステータスラインで使えます。`restore-layouts` はセッション復元の後に全レイアウトを適用します。マークは `@tiling_revamped_marks`、プリセットは `@tiling_revamped_preset_<name>` に `layout:flags:ratio` の形で、割り当てたキーと衝突は `@tiling_revamped_bindings` と `@tiling_revamped_conflicts` にあります。

`alt_keys` と `workspaces` が有効なら、`M-1` から `M-9` と `M-0` でウィンドウ 1 から 10 へ移り、Alt と Shift を付けた数字でペインを移し、`M-Tab` で戻ります。

```mermaid
graph LR
    Key[key binding] --> Tool[bin/tiling-revamped]
    Hook[tmux hook] --> Tool
    Tool --> Lib[lib]
    Lib --> Tmux[one tmux call]
    Tmux --> State[(tmux user options)]
```

## 画面

<details>
<summary>すべての画面。<code>make screens</code> で本物の tmux の中で録画し、キーはステータス行に表示されます</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/dwindle.png" alt="tiling-revamped: dwindle"><br><sub><code>dwindle</code>、<code>layouts.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/spiral.png" alt="tiling-revamped: spiral"><br><sub><code>spiral</code>、<code>layouts.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/grid.png" alt="tiling-revamped: grid"><br><sub><code>grid</code>、<code>layouts.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/main-vertical.png" alt="tiling-revamped: main-vertical"><br><sub><code>main-vertical</code>、<code>layouts.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/main-horizontal.png" alt="tiling-revamped: main-horizontal"><br><sub><code>main-horizontal</code>、<code>layouts.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/main-center.png" alt="tiling-revamped: main-center"><br><sub><code>main-center</code>、<code>layouts.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/monocle.png" alt="tiling-revamped: monocle"><br><sub><code>monocle</code>、<code>layouts.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/deck.png" alt="tiling-revamped: deck"><br><sub><code>deck</code>、<code>layouts.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rotate.png" alt="tiling-revamped: rotate"><br><sub><code>rotate</code>、<code>operations.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/flip.png" alt="tiling-revamped: flip"><br><sub><code>flip</code>、<code>operations.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/resize.png" alt="tiling-revamped: resize"><br><sub><code>resize</code>、<code>operations.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/sync.png" alt="tiling-revamped: sync"><br><sub><code>sync</code>、<code>operations.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/undo.png" alt="tiling-revamped: undo"><br><sub><code>undo</code>、<code>operations.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/redo.png" alt="tiling-revamped: redo"><br><sub><code>redo</code>、<code>operations.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/cycle.png" alt="tiling-revamped: cycle"><br><sub><code>cycle</code>、<code>operations.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/mark.png" alt="tiling-revamped: mark"><br><sub><code>mark</code>、<code>features.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/jump.png" alt="tiling-revamped: jump"><br><sub><code>jump</code>、<code>features.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/scratchpad.png" alt="tiling-revamped: scratchpad"><br><sub><code>scratchpad</code>、<code>features.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/picker.png" alt="tiling-revamped: picker"><br><sub><code>picker</code>、<code>features.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/help-overlay.png" alt="tiling-revamped: help-overlay"><br><sub><code>help-overlay</code>、<code>features.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/pane-jump.png" alt="tiling-revamped: pane-jump"><br><sub><code>pane-jump</code>、<code>features.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/project.png" alt="tiling-revamped: project"><br><sub><code>project</code>、<code>features.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/swap-pick.png" alt="tiling-revamped: swap-pick"><br><sub><code>swap-pick</code>、<code>stills.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/info.png" alt="tiling-revamped: info"><br><sub><code>info</code>、<code>stills.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/json.png" alt="tiling-revamped: json"><br><sub><code>json</code>、<code>stills.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/status.png" alt="tiling-revamped: status"><br><sub><code>status</code>、<code>stills.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="tiling-revamped: doctor"><br><sub><code>doctor</code>、<code>stills.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/version.png" alt="tiling-revamped: version"><br><sub><code>version</code>、<code>stills.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/error.png" alt="tiling-revamped: error"><br><sub><code>error</code>、<code>stills.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="tiling-revamped: menu"><br><sub><code>menu</code>、<code>stills.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dynamic.png" alt="tiling-revamped: dynamic"><br><sub><code>dynamic</code>、<code>options.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/workspaces.png" alt="tiling-revamped: workspaces"><br><sub><code>workspaces</code>、<code>options.tape</code> より</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="tiling-revamped: themes"><br><sub><code>themes</code>、<code>themes.tape</code> より</sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="tiling-revamped: help"><br><sub><code>help</code>、<code>help.tape</code> より</sub></td>
</tr>
</table>

</details>

## 移植性

プラグインは POSIX `sh` です。CI は下の各行ですべてのテストを実行します。

| シェル | 状態 |
| :------ | :------- |
| `dash`、macOS の `/bin/sh` | 対応 |
| `bash` 3.2 と 5.x、システムの `zsh` と Homebrew の `zsh` | 対応 |

| システム | 状態 |
| :------- | :------- |
| macOS | Apple Silicon の Tahoe。付属のツール、Homebrew の GNU ツール、Homebrew の uutils で確認 |
| Linux | x86_64 と arm64 の Ubuntu 26.04。GNU coreutils、uutils、BusyBox で確認 |

## 開発

| コマンド | 実行内容 |
| :-------- | :------------- |
| `make fmt` | すべてのスクリプトに shfmt `-i 2` をかけます |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint、actionlint を、指摘ゼロで通します |
| `make test` | システムの `sh` で bats のテスト |
| `make test-all` | インストール済みのすべてのシェルでテスト。macOS では bash と zsh の両方のビルドを含みます |
| `make test-linux` | Ubuntu のコンテナでテスト |
| `make coverage` | この Mac と Ubuntu のコンテナで bashcov を実行し、合算して 100 パーセントで判定します |
| `make screens` | 上の画面を、本物のプラグインから tmux の中で VHS で録画します。macOS で実行します |
| `make install` | コマンド、manページ、補完を `PREFIX` の下に置きます |

macOS では、`brew bundle` を実行すると、これらのターゲットが使うツールがすべて [`Brewfile`](Brewfile) からインストールされます。

コミットは Conventional Commits の形式に従い、そのまま `main` に入ります。`main` で `ci` が成功すると、`release.yml` が semantic-release を実行します。前回のタグ以降に `feat` か `fix` があればリリースを公開し、バージョン定数を更新し、変更内容を [`CHANGELOG.md`](CHANGELOG.md) に追加します。

## ライセンス

[MIT](LICENSE)、copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped ファミリー

このプラグインは tmux-revamped ファミリーの一員です。すべてのメンバーが [`FAMILY.md`](FAMILY.md) の同じ規約と同じ共有ライブラリを持ちます。メンバーは一緒にインストールする前提で作られており、ほかのメンバーが使うキーや tmux オプションを使うメンバーはありません。

あるメンバーで見つかった不具合は、修正完了とする前に全メンバーで同じ不具合を探します。

| メンバー | 機能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | tmuxの設定を編集して保存するだけで、キーもコマンドも使わずに自動で再読み込みされます |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | tmuxのステータスバーに電池の状態を表示し、ステータスの描画を一切止めません |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 接続中のすべてのBluetooth機器とその電池残量をtmuxのステータスバーに表示し、描画を止めません |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPUの負荷、温度、周波数をtmuxのステータスバーに表示し、描画を一切止めません |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | tmuxのステータスバーにディスク使用量を表示し、ステータスの描画を一切止めません |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 画面上の URL、パス、ハッシュなどのトークンを fzf で選び、カーソル位置に入力します。純粋なシェルだけで動きます |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | ポップアップ内の fzf ピッカーから、tmux のセッション、ウィンドウ、ペインの切り替え、終了、名前変更、作成を行います |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | アクティブなペインのgitブランチ、変更、プロバイダーの件数を、描画を止めずにtmuxのステータスバーに表示します |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | NVIDIA、AMD、Intel、Apple の GPU の負荷、温度、クロック、電力、メモリを tmux のステータスバーに表示します |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 現在の Kubernetes コンテキストと名前空間を、kubectl を使わずに kubeconfig から解析して tmux のステータスバーに表示します |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 任意の TUI アプリを、現在のペインのディレクトリでポップアップまたはウィンドウとして起動します。アプリごとにキーを設定できます |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 任意のペインをファイルに保存します。ライブのログ記録、スクロールバック全体、1 回限りのスクリーンショットに対応します |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 再生中の曲をステータスバーに表示し、ステータスの描画を止めません |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | ネットワークのスループットをステータスバーに表示し、描画を止めません |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux のペインとウィンドウの操作キー。tmux のバージョンに対応し、vim と共存でき、どの prefix キーも無効にできます |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | tmuxのすべてのセッション、ウィンドウ、ペインを保存し、タイマーで自動保存して、再起動後にすべて復元します |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revampedプラグインの出発点です。共有ライブラリ、batsハーネス、CIを含みます |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | すべての状態をtmuxオプションに保持し、一時ファイルを使わない、tmuxステータスバーのポモドーロタイマーです |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM、スワップ、メモリプレッシャーをtmuxのステータスバーに表示します。計測はバックグラウンドで行うため描画を待たせません |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | tmuxのステータスバー上でウィンドウのタブをマウスでドラッグして、そのウィンドウを移動します |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 自分でスクロールできるアプリにはマウスホイールを渡し、それ以外ではtmuxのコピーモードに入ります |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | tmuxのバージョンと端末に合わせて適用され、ユーザーが設定したオプションには触れない、妥当な初期設定です |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | **このプラグイン**、tmuxのタイル型ウィンドウ管理です。BSPのdwindleとspiralを含む8つのレイアウトと、レイアウトの取り消しがあります |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | ステータスバーにローカル時計と世界時計を時間帯ごとの色で表示し、カウントダウンと夏時間の警告も出します |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | wttr.inの天気をバックグラウンドで取得し、ステータスバーを待たせずに表示します |

<!-- family:end -->
