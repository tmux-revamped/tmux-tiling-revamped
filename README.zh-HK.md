<h1 align="center">tmux-tiling-revamped</h1>

<div align="center">

<strong>tmux 的平鋪視窗管理：八種版面，包括 BSP dwindle 和 spiral，並支援復原版面。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; 繁體中文（香港）

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-tiling-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-tiling-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-tiling-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-tiling-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速開始">快速開始</a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#按鍵">按鍵</a> &nbsp;|&nbsp;
  <a href="#選項">選項</a> &nbsp;|&nbsp;
  <a href="#畫面">畫面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="以按鍵套用 dwindle、spiral 和主窗格版面，再復原和重做的 tmux" width="800">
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

每種版面一次計算完成，一次呼叫交給 tmux。加入、關閉窗格或調整大小後版面保持不變，每個視窗有自己的復原紀錄。

---

## 快速開始

### 前提條件

| 工具 | 版本 | 用途 |
| :------- | :------- | :------- |
| tmux | 3.2 或以上 | 較舊的 tmux 在載入時顯示提示，不綁定任何按鍵 |
| fzf | 可選 | 各種選擇器；0.53.0 或以上以 `--tmux` 開啟，舊版本在彈出視窗中執行。沒有 fzf 時版面選擇器使用 gum 或編號清單 |
| fd | 可選 | 專案啟動器，沒有時使用 `find` |
| gum | 可選 | 繪製的畫面；沒有時所有指令輸出純文字 |

### 安裝

```tmux
set -g @plugin 'tmux-revamped/tmux-tiling-revamped'
```

然後按 `prefix + I`。不使用 TPM 時，複製儲存庫並在 `~/.tmux.conf` 中執行入口腳本：

```bash
git clone https://github.com/tmux-revamped/tmux-tiling-revamped ~/.tmux/plugins/tmux-tiling-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-tiling-revamped/tiling-revamped.tmux
```

在複製的資料夾中執行 `make install`，會把 `tiling-revamped` 放到 `~/.local/bin`，man 手冊和自動完成放到 `~/.local/share`。

### 驗證

```bash
~/.tmux/plugins/tmux-tiling-revamped/bin/tiling-revamped doctor
```

## 用法

每個按鍵都執行 `tiling-revamped` 的一個指令，所以按鍵、彈出視窗和腳本走的是同一段程式碼。在終端機中不帶參數執行會顯示選單。所有指令和設定見 `man tiling-revamped`。

```bash
tiling-revamped layout dwindle brvc
tiling-revamped rotate 180
tiling-revamped preset save dev
tiling-revamped --split-ratio 70 layout dwindle
```

| 指令 | 作用 |
| :------- | :------- |
| `tiling-revamped layout NAME [FLAGS]` | 套用版面 |
| `tiling-revamped balance` | 還原目前版面的分割比例 |
| `tiling-revamped equalize` | 忽略版面，平均分配窗格 |
| `tiling-revamped rotate [90\|180\|270]` | 旋轉 dwindle 或 spiral 版面 |
| `tiling-revamped flip [h\|v]` | 鏡像 dwindle 或 spiral 版面 |
| `tiling-revamped promote` | 與主窗格交換 |
| `tiling-revamped circulate [next\|prev]` | 所有窗格移動一位 |
| `tiling-revamped autosplit` | 沿較長的邊分割 |
| `tiling-revamped focus-resize` | 放大目前窗格 |
| `tiling-revamped resize-master [grow\|shrink]` | 調整主窗格大小 |
| `tiling-revamped sync` | 開關 synchronize-panes |
| `tiling-revamped swap [U\|D\|L\|R]` | 與相鄰窗格交換 |
| `tiling-revamped swap-pick` | 與 fzf 中選取的窗格交換 |
| `tiling-revamped swap-biggest` | 與最大的窗格交換 |
| `tiling-revamped pick` | 版面選擇器 |
| `tiling-revamped cycle [next\|prev]` | 循環中的下一個版面 |
| `tiling-revamped undo` | 上一個版面 |
| `tiling-revamped redo` | 已復原的版面 |
| `tiling-revamped smart-borders` | 隱藏唯一窗格的邊框 |
| `tiling-revamped pane-jump` | 跳到任何工作階段的任何窗格 |
| `tiling-revamped mark NAME` | 為窗格命名 |
| `tiling-revamped unmark [NAME]` | 刪除名稱 |
| `tiling-revamped jump [NAME]` | 跳到已命名的窗格 |
| `tiling-revamped scratchpad [NAME] [COMMAND]` | 附帶獨立工作階段的彈出視窗 |
| `tiling-revamped preset save\|apply [NAME]` | 儲存或套用預設組合 |
| `tiling-revamped workspace N` | 切換到視窗 N，不存在便建立 |
| `tiling-revamped move-to-workspace N` | 把窗格移到視窗 N |
| `tiling-revamped back-and-forth` | 回到上一個視窗 |
| `tiling-revamped project` | 在新視窗開啟專案 |
| `tiling-revamped focus-back` | 之前聚焦的窗格 |
| `tiling-revamped focus-forward` | 之後聚焦的窗格 |
| `tiling-revamped dynamic-layout` | 按窗格數目選版面 |
| `tiling-revamped app-rules` | 按窗格中的指令處理 |
| `tiling-revamped focus-record` | 記錄目前窗格 |
| `tiling-revamped restore-layouts` | 套用每個視窗已儲存的版面 |
| `tiling-revamped info [--json]` | 本視窗的版面狀態 |
| `tiling-revamped status` | 帶符號的版面名稱，供腳本使用 |
| `tiling-revamped validate [fix]` | 檢查已儲存的版面 |
| `tiling-revamped help-overlay` | 在彈出視窗顯示按鍵 |
| `tiling-revamped apply` | 綁定按鍵和掛鈎 |
| `tiling-revamped doctor` | 每個依賴一行 |
| `tiling-revamped version` | 版本和 tmux 版本 |
| `tiling-revamped help` | 說明頁 |

## 版面

| 版面 | 排列方式 |
| :------- | :------- |
| `dwindle` | 二分空間：每個新窗格佔剩餘空間的一半，向一個角收縮 |
| `spiral` | 同樣的劃分，每一層倒轉窗格次序 |
| `grid` | tmux 平均的 `tiled` 版面 |
| `main-center` | 中間一個闊窗格，左右各一欄 |
| `main-vertical` | 主窗格在左，闊度為 `@tiling_revamped_master_ratio` 百分比 |
| `main-horizontal` | 主窗格在上，高度按同一比例 |
| `monocle` | 放大目前窗格，再次執行便還原 |
| `deck` | 所有窗格佔滿高度，並排排列 |

`dwindle` 和 `spiral` 接受四個字母的旗標，預設 `brvc`：`t` 或 `b`、`l` 或 `r` 表示窗格收縮的角，`h` 或 `v` 表示第一次分割方向，`c` 為 dwindle，`s` 為 spiral。

## 按鍵

預設按鍵都是 `prefix` 之後接 `M-` 和大寫字母。這是 tmux 預設未使用的範圍，插件家族留給本插件。每個按鍵都有選項 `@tiling_revamped_key_<action>`；`off` 或 `none` 不綁定，設為空白表示預設值。

| 按鍵 | 操作 | 選項 |
| :------- | :------- | :------- |
| `M-A` | 沿較長邊分割 | `@tiling_revamped_key_autotile` |
| `M-B` | 平衡 | `@tiling_revamped_key_balance` |
| `M-C` | 輪換 | `@tiling_revamped_key_circulate` |
| `M-D` | dwindle | `@tiling_revamped_key_dwindle` |
| `M-E` | 均分 | `@tiling_revamped_key_equalize` |
| `M-F` | 翻轉 | `@tiling_revamped_key_flip` |
| `M-G` | 放大主窗格 | `@tiling_revamped_key_master_grow` |
| `M-H` | main-horizontal | `@tiling_revamped_key_main_horizontal` |
| `M-I` | 按鍵說明 | `@tiling_revamped_key_help` |
| `M-J` | 跳到標記 | `@tiling_revamped_key_jump` |
| `M-K` | 標記窗格 | `@tiling_revamped_key_mark` |
| `M-L` | 版面選擇器 | `@tiling_revamped_key_pick_layout` |
| `M-M` | 提升為主窗格 | `@tiling_revamped_key_promote` |
| `M-N` | 焦點前進 | `@tiling_revamped_key_focus_forward` |
| `M-O` | 循環版面 | `@tiling_revamped_key_cycle` |
| `M-P` | 焦點後退 | `@tiling_revamped_key_focus_back` |
| `M-Q` | 跳到任何窗格 | `@tiling_revamped_key_pane_jump` |
| `M-R` | 旋轉 | `@tiling_revamped_key_rotate` |
| `M-S` | spiral | `@tiling_revamped_key_spiral` |
| `M-T` | 暫存視窗 | `@tiling_revamped_key_scratchpad` |
| `M-U` | 復原 | `@tiling_revamped_key_undo` |
| `M-V` | main-vertical | `@tiling_revamped_key_main_vertical` |
| `M-W` | 與最大窗格交換 | `@tiling_revamped_key_swap_biggest` |
| `M-X` | 縮小主窗格 | `@tiling_revamped_key_master_shrink` |
| `M-Y` | 同步窗格 | `@tiling_revamped_key_sync` |
| `M-Z` | 重做 | `@tiling_revamped_key_redo` |

設定之前不綁定：`@tiling_revamped_key_swap_up`、`@tiling_revamped_key_swap_down`、`@tiling_revamped_key_swap_left`、`@tiling_revamped_key_swap_right`、`@tiling_revamped_key_project`（還需要 `@tiling_revamped_project_dir`）和 `@tiling_revamped_key_pick_layout_alt`（root 表中的 Alt 鍵開啟選擇器，在 vim 或 fzf 中按鍵原樣傳遞）。`@tiling_revamped_key_back_and_forth` 預設 `Tab`，在工作區模式下為 `M-Tab`。兩個操作佔用同一按鍵時，你設定的按鍵優先，並報告衝突。你自己已經綁定的預設按鍵保持不變，`doctor` 會說明。

## 選項

每個選項亦可用帶連字號的指令參數提供，例如 `--split-ratio 60`，或用環境變數，例如 `TILING_REVAMPED_SPLIT_RATIO`；指令列優先於環境變數，環境變數優先於 tmux 選項。`doctor` 會指出插件不認識的值。

| tmux 選項 | 預設值 | 含義 |
| :------- | :------- | :------- |
| `@tiling_revamped_auto_apply` | `1` | 窗格變化時重新套用版面 |
| `@tiling_revamped_enabled` | 空白 | 視窗選項：`1` 表示該視窗重新套用，其他值則不 |
| `@tiling_revamped_dynamic_layout` | 空白 | 以空格分隔的 `count:layout` 組合 |
| `@tiling_revamped_app_rules` | 空白 | 按行分隔的 `pattern:action` 規則 |
| `@tiling_revamped_default_layout` | 空白 | 每個新視窗的版面 |
| `@tiling_revamped_default_orientation` | `brvc` | 沒有旗標的視窗使用的 BSP 旗標 |
| `@tiling_revamped_split_ratio` | `50` | 第一次 BSP 分割，20 至 80 |
| `@tiling_revamped_master_ratio` | `60` | 主窗格大小，20 至 90 |
| `@tiling_revamped_main_center_ratio` | `60` | 中間闊度，20 至 90 |
| `@tiling_revamped_resize_step` | `5` | 每次縮放的百分比，1 至 20 |
| `@tiling_revamped_focus_resize` | `0` | `1` 放大目前窗格 |
| `@tiling_revamped_focus_ratio` | `62` | 放大後的大小，10 至 90 |
| `@tiling_revamped_focus_history` | `0` | `1` 記錄焦點 |
| `@tiling_revamped_focus_max` | `20` | 紀錄數目，2 至 500 |
| `@tiling_revamped_cycle_layouts` | `dwindle spiral grid main-vertical main-horizontal main-center monocle deck` | 循環次序 |
| `@tiling_revamped_alt_keys` | `0` | `1` 在 root 表中用 Alt 綁定 |
| `@tiling_revamped_navigator` | `0` | `1` 綁定識別 vim 的 `M-h`、`M-j`、`M-k`、`M-l` |
| `@tiling_revamped_workspaces` | `0` | `1` 與 `alt_keys` 一併綁定 `M-0` 至 `M-9` |
| `@tiling_revamped_shiftnum` | `!@#$%^&*()` | Shift 加 1 至 0 的字元 |
| `@tiling_revamped_project_dir` | 空白 | 專案啟動器的根資料夾 |
| `@tiling_revamped_project_depth` | `1` | 搜尋的資料夾深度 |
| `@tiling_revamped_scratch_width` | `80%` | 暫存視窗闊度 |
| `@tiling_revamped_scratch_height` | `75%` | 暫存視窗高度 |
| `@tiling_revamped_pick_width` | `60%` | 選擇器闊度 |
| `@tiling_revamped_pick_height` | `40%` | 選擇器高度 |
| `@tiling_revamped_pick_preview_width` | `60%` | 選擇器預覽闊度 |
| `@tiling_revamped_jump_width` | `70%` | 窗格跳轉闊度 |
| `@tiling_revamped_jump_height` | `60%` | 窗格跳轉高度 |
| `@tiling_revamped_jump_preview_width` | `60%` | 窗格跳轉預覽闊度 |
| `@tiling_revamped_help_width` | `50%` | 按鍵說明闊度 |
| `@tiling_revamped_help_height` | `60%` | 按鍵說明高度 |
| `@tiling_revamped_smart_borders` | `0` | `1` 隱藏唯一窗格的邊框 |
| `@tiling_revamped_border_status` | `top` | 還原時的邊框位置 |
| `@tiling_revamped_warn_conflicts` | `1` | `0` 不提示按鍵衝突 |
| `@tiling_revamped_enable_logging` | `0` | `1` 把錯誤記錄到 `~/.tmux/tiling-revamped-logs/` |

## 自動化

`auto_apply` 開啟時，分割、關閉、結束和調整大小的掛鈎會重新套用視窗版面。`@tiling_revamped_dynamic_layout '1:monocle 2:main-vertical 3:dwindle'` 按窗格數目選版面。`@tiling_revamped_app_rules` 以萬用字元比對新窗格的指令，第一條相符的生效；`master` 提升窗格，`float` 和 `scratchpad` 加上標籤。`@revamped_theme` 設定整個家族的主題。版面名稱在視窗選項 `@tiling_revamped_layout` 中，可用於狀態列。`restore-layouts` 在還原工作階段後重新套用所有版面。標記在 `@tiling_revamped_marks`，預設組合以 `layout:flags:ratio` 存於 `@tiling_revamped_preset_<name>`，已綁定的按鍵和衝突在 `@tiling_revamped_bindings` 和 `@tiling_revamped_conflicts`。

`alt_keys` 和 `workspaces` 開啟時，`M-1` 至 `M-9` 和 `M-0` 切換到視窗 1 至 10，Alt 加 Shift 數字把窗格移過去，`M-Tab` 返回。

```mermaid
graph LR
    Key[key binding] --> Tool[bin/tiling-revamped]
    Hook[tmux hook] --> Tool
    Tool --> Lib[lib]
    Lib --> Tmux[one tmux call]
    Tmux --> State[(tmux user options)]
```

## 畫面

<details>
<summary>所有畫面，以 <code>make screens</code> 在真實的 tmux 中錄製，按鍵顯示在狀態行上</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/dwindle.png" alt="tiling-revamped: dwindle"><br><sub><code>dwindle</code>，來自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/spiral.png" alt="tiling-revamped: spiral"><br><sub><code>spiral</code>，來自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/grid.png" alt="tiling-revamped: grid"><br><sub><code>grid</code>，來自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-vertical.png" alt="tiling-revamped: main-vertical"><br><sub><code>main-vertical</code>，來自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/main-horizontal.png" alt="tiling-revamped: main-horizontal"><br><sub><code>main-horizontal</code>，來自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-center.png" alt="tiling-revamped: main-center"><br><sub><code>main-center</code>，來自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/monocle.png" alt="tiling-revamped: monocle"><br><sub><code>monocle</code>，來自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/deck.png" alt="tiling-revamped: deck"><br><sub><code>deck</code>，來自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rotate.png" alt="tiling-revamped: rotate"><br><sub><code>rotate</code>，來自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/flip.png" alt="tiling-revamped: flip"><br><sub><code>flip</code>，來自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/resize.png" alt="tiling-revamped: resize"><br><sub><code>resize</code>，來自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/sync.png" alt="tiling-revamped: sync"><br><sub><code>sync</code>，來自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/undo.png" alt="tiling-revamped: undo"><br><sub><code>undo</code>，來自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/redo.png" alt="tiling-revamped: redo"><br><sub><code>redo</code>，來自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/cycle.png" alt="tiling-revamped: cycle"><br><sub><code>cycle</code>，來自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/mark.png" alt="tiling-revamped: mark"><br><sub><code>mark</code>，來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/jump.png" alt="tiling-revamped: jump"><br><sub><code>jump</code>，來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/scratchpad.png" alt="tiling-revamped: scratchpad"><br><sub><code>scratchpad</code>，來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/picker.png" alt="tiling-revamped: picker"><br><sub><code>picker</code>，來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help-overlay.png" alt="tiling-revamped: help-overlay"><br><sub><code>help-overlay</code>，來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/pane-jump.png" alt="tiling-revamped: pane-jump"><br><sub><code>pane-jump</code>，來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/project.png" alt="tiling-revamped: project"><br><sub><code>project</code>，來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/swap-pick.png" alt="tiling-revamped: swap-pick"><br><sub><code>swap-pick</code>，來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/info.png" alt="tiling-revamped: info"><br><sub><code>info</code>，來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/json.png" alt="tiling-revamped: json"><br><sub><code>json</code>，來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status.png" alt="tiling-revamped: status"><br><sub><code>status</code>，來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="tiling-revamped: doctor"><br><sub><code>doctor</code>，來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/version.png" alt="tiling-revamped: version"><br><sub><code>version</code>，來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/error.png" alt="tiling-revamped: error"><br><sub><code>error</code>，來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="tiling-revamped: menu"><br><sub><code>menu</code>，來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dynamic.png" alt="tiling-revamped: dynamic"><br><sub><code>dynamic</code>，來自 <code>options.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/workspaces.png" alt="tiling-revamped: workspaces"><br><sub><code>workspaces</code>，來自 <code>options.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="tiling-revamped: themes"><br><sub><code>themes</code>，來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="tiling-revamped: help"><br><sub><code>help</code>，來自 <code>help.tape</code></sub></td>
</tr>
</table>

</details>

## 可攜性

插件是 POSIX `sh`。CI 在下列每一行上執行全部測試。

| Shell | 狀態 |
| :------ | :------- |
| `dash`、macOS 上的 `/bin/sh` | 支援 |
| `bash` 3.2 和 5.x、系統內建的 `zsh` 和 Homebrew 的 `zsh` | 支援 |

| 系統 | 狀態 |
| :------- | :------- |
| macOS | Apple Silicon 上的 Tahoe，使用內建的工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 開發

| 指令 | 執行內容 |
| :-------- | :------------- |
| `make fmt` | 對每個腳本執行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，零警告 |
| `make test` | 在系統 `sh` 下執行 bats 測試 |
| `make test-all` | 在每個已安裝的 shell 下執行測試，macOS 上包括 bash 和 zsh 的兩種版本 |
| `make test-linux` | 在 Ubuntu 容器中執行測試 |
| `make coverage` | 在這部 Mac 和 Ubuntu 容器中執行 bashcov，合併後以 100% 為門檻 |
| `make screens` | 以 VHS 在 tmux 中從真實插件錄製上述畫面，在 macOS 上執行 |
| `make install` | 把指令、man 手冊和自動完成安裝到 `PREFIX` 下 |

在 macOS 上，執行 `brew bundle` 會根據 [`Brewfile`](Brewfile) 安裝這些目標用到的所有工具。

提交遵循 Conventional Commits 格式，直接進入 `main`。`main` 上的 `ci` 通過後，`release.yml` 會執行 semantic-release：自上一個標籤以來的每個 `feat` 或 `fix` 都會發佈新版本，更新版本常數，並把說明寫入 [`CHANGELOG.md`](CHANGELOG.md)。

## 授權

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

這個插件是 tmux-revamped 插件家族的一員。每個成員都帶有 [`FAMILY.md`](FAMILY.md) 中相同的約定和相同的共用程式庫，並且設計為一起安裝：沒有成員佔用另一個成員佔用的按鍵或 tmux 選項。

在一個成員中發現的缺陷，要在全部成員中排查後才算修正完成。

| 成員 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 編輯並儲存 tmux 設定後，它會自動重新載入，毋須按鍵，也毋須指令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 狀態列顯示電池狀態，從不阻塞狀態列繪製 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 狀態列顯示每部已連接的藍牙裝置及其電量，不阻塞繪製 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 狀態列顯示 CPU 負載、溫度及頻率，從不阻塞繪製 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 狀態列顯示磁碟用量，從不阻塞狀態列繪製 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 從畫面上揀選 URL、路徑、雜湊值或任何其他字詞，並輸入到游標位置，全部以純 shell 實現 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在彈出視窗的 fzf 選擇器中切換、關閉、重新命名或建立 tmux 工作階段、視窗和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | 在 tmux 狀態列顯示當前窗格的 git 分支、改動和託管平台數目，而不會阻塞顯示 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | 在 tmux 狀態列顯示 NVIDIA、AMD、Intel 及 Apple GPU 的負載、溫度、時脈、功耗及記憶體 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 狀態列顯示目前的 Kubernetes 上下文及命名空間，毋須 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在彈出視窗或新視窗中啟動任何 TUI 應用程式，從目前窗格的目錄開始，每個應用程式可設定一個按鍵 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 將任何窗格儲存到檔案：即時記錄、完整捲動緩衝區或一次性截圖 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 狀態列顯示正在播放的歌曲，從不阻塞狀態列的繪製 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 狀態列顯示網絡傳輸量，從不阻塞繪製 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和視窗管理按鍵，配合 tmux 版本，與 vim 相容，每個 prefix 按鍵都可停用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 儲存 tmux 的所有工作階段、視窗及窗格，按計時器自動儲存，並在重新開機後全部還原 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起點：共用程式庫、bats 測試框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 狀態列中的番茄鐘計時器，所有狀態都儲存在 tmux 選項中，不使用暫存檔 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 狀態列顯示記憶體、交換空間及記憶體壓力，在背景取樣，繪製從不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用滑鼠在 tmux 狀態列上拖動視窗標籤來移動該視窗 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 將滑鼠滾輪交給能自行捲動的應用程式，其他情況下進入 tmux 複製模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和終端機區分的合理預設設定，不會改動你自己設定的選項 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | **本插件**，tmux 的平鋪視窗管理：八種版面，包括 BSP dwindle 和 spiral，並支援復原版面 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 狀態列中的本地時鐘和世界時鐘，按一天中的時段著色，並提供倒數和夏令時間提示 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在背景從 wttr.in 取得天氣並顯示在狀態列，狀態列毋須等待 |

<!-- family:end -->
