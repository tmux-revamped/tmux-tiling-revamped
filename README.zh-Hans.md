<h1 align="center">tmux-tiling-revamped</h1>

<div align="center">

<strong>tmux 的平铺窗口管理：八种布局，包括 BSP dwindle 和 spiral，并支持撤销布局。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; 简体中文 &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-tiling-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-tiling-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-tiling-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-tiling-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-tiling-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速开始">快速开始</a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#按键">按键</a> &nbsp;|&nbsp;
  <a href="#选项">选项</a> &nbsp;|&nbsp;
  <a href="#界面">界面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="用按键应用 dwindle、spiral 和主窗格布局，再撤销和重做的 tmux" width="800">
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

每种布局一次计算完成，一次调用交给 tmux。添加、关闭窗格或调整大小后布局保持不变，每个窗口有自己的撤销历史。

---

## 快速开始

### 前提条件

| 工具 | 版本 | 用途 |
| :------- | :------- | :------- |
| tmux | 3.2 或更高 | 更旧的 tmux 在加载时给出提示，不绑定任何按键 |
| fzf | 可选 | 各种选择器；0.53.0 及以上用 `--tmux` 打开，旧版本在弹窗中运行。没有 fzf 时布局选择器使用 gum 或编号列表 |
| fd | 可选 | 项目启动器，没有时使用 `find` |
| gum | 可选 | 绘制的界面；没有时所有命令输出纯文本 |

### 安装

```tmux
set -g @plugin 'tmux-revamped/tmux-tiling-revamped'
```

然后按 `prefix + I`。不使用 TPM 时，克隆仓库并在 `~/.tmux.conf` 中运行入口脚本：

```bash
git clone https://github.com/tmux-revamped/tmux-tiling-revamped ~/.tmux/plugins/tmux-tiling-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-tiling-revamped/tiling-revamped.tmux
```

在克隆目录中运行 `make install`，会把 `tiling-revamped` 放到 `~/.local/bin`，man 手册和补全放到 `~/.local/share`。

### 验证

```bash
~/.tmux/plugins/tmux-tiling-revamped/bin/tiling-revamped doctor
```

## 用法

每个按键都运行 `tiling-revamped` 的一个命令，所以按键、弹窗和脚本走的是同一段代码。在终端中不带参数运行会显示菜单。所有命令和设置见 `man tiling-revamped`。

```bash
tiling-revamped layout dwindle brvc
tiling-revamped rotate 180
tiling-revamped preset save dev
tiling-revamped --split-ratio 70 layout dwindle
```

| 命令 | 作用 |
| :------- | :------- |
| `tiling-revamped layout NAME [FLAGS]` | 应用布局 |
| `tiling-revamped balance` | 恢复当前布局的分割比例 |
| `tiling-revamped equalize` | 忽略布局，平均分配窗格 |
| `tiling-revamped rotate [90\|180\|270]` | 旋转 dwindle 或 spiral 布局 |
| `tiling-revamped flip [h\|v]` | 镜像 dwindle 或 spiral 布局 |
| `tiling-revamped promote` | 与主窗格交换 |
| `tiling-revamped circulate [next\|prev]` | 所有窗格移动一位 |
| `tiling-revamped autosplit` | 沿较长的边分割 |
| `tiling-revamped focus-resize` | 放大当前窗格 |
| `tiling-revamped resize-master [grow\|shrink]` | 调整主窗格大小 |
| `tiling-revamped sync` | 开关 synchronize-panes |
| `tiling-revamped swap [U\|D\|L\|R]` | 与相邻窗格交换 |
| `tiling-revamped swap-pick` | 与 fzf 中选择的窗格交换 |
| `tiling-revamped swap-biggest` | 与最大的窗格交换 |
| `tiling-revamped pick` | 布局选择器 |
| `tiling-revamped cycle [next\|prev]` | 循环中的下一个布局 |
| `tiling-revamped undo` | 上一个布局 |
| `tiling-revamped redo` | 撤销掉的布局 |
| `tiling-revamped smart-borders` | 隐藏唯一窗格的边框 |
| `tiling-revamped pane-jump` | 跳到任意会话的任意窗格 |
| `tiling-revamped mark NAME` | 给窗格命名 |
| `tiling-revamped unmark [NAME]` | 删除名称 |
| `tiling-revamped jump [NAME]` | 跳到已命名的窗格 |
| `tiling-revamped scratchpad [NAME] [COMMAND]` | 带独立会话的弹窗 |
| `tiling-revamped preset save\|apply [NAME]` | 保存或应用预设 |
| `tiling-revamped workspace N` | 切到窗口 N，不存在则创建 |
| `tiling-revamped move-to-workspace N` | 把窗格移到窗口 N |
| `tiling-revamped back-and-forth` | 回到上一个窗口 |
| `tiling-revamped project` | 在新窗口中打开项目 |
| `tiling-revamped focus-back` | 之前聚焦的窗格 |
| `tiling-revamped focus-forward` | 之后聚焦的窗格 |
| `tiling-revamped dynamic-layout` | 按窗格数量选布局 |
| `tiling-revamped app-rules` | 按窗格中的命令处理 |
| `tiling-revamped focus-record` | 记录当前窗格 |
| `tiling-revamped restore-layouts` | 应用每个窗口保存的布局 |
| `tiling-revamped info [--json]` | 本窗口的布局状态 |
| `tiling-revamped status` | 带符号的布局名，供脚本使用 |
| `tiling-revamped validate [fix]` | 检查保存的布局 |
| `tiling-revamped help-overlay` | 在弹窗中显示按键 |
| `tiling-revamped apply` | 绑定按键和钩子 |
| `tiling-revamped doctor` | 每个依赖一行 |
| `tiling-revamped version` | 版本和 tmux 版本 |
| `tiling-revamped help` | 帮助页 |

## 布局

| 布局 | 排列方式 |
| :------- | :------- |
| `dwindle` | 二分空间：每个新窗格占剩余空间的一半，朝一个角收缩 |
| `spiral` | 同样的划分，每一层反转窗格顺序 |
| `grid` | tmux 均匀的 `tiled` 布局 |
| `main-center` | 中间一个宽窗格，左右各一列 |
| `main-vertical` | 主窗格在左，宽度为 `@tiling_revamped_master_ratio` 百分比 |
| `main-horizontal` | 主窗格在上，高度按同一比例 |
| `monocle` | 放大当前窗格，再次执行则还原 |
| `deck` | 所有窗格占满高度，并排排列 |

`dwindle` 和 `spiral` 接受四个字母的标志，默认 `brvc`：`t` 或 `b`、`l` 或 `r` 表示窗格收缩的角，`h` 或 `v` 表示第一次分割方向，`c` 为 dwindle，`s` 为 spiral。

## 按键

默认按键都是 `prefix` 后接 `M-` 和大写字母。这是 tmux 默认未使用的范围，插件家族留给本插件。每个按键都有选项 `@tiling_revamped_key_<action>`；`off` 或 `none` 不绑定，设为空表示默认值。

| 按键 | 操作 | 选项 |
| :------- | :------- | :------- |
| `M-A` | 沿较长边分割 | `@tiling_revamped_key_autotile` |
| `M-B` | 均衡 | `@tiling_revamped_key_balance` |
| `M-C` | 轮换 | `@tiling_revamped_key_circulate` |
| `M-D` | dwindle | `@tiling_revamped_key_dwindle` |
| `M-E` | 均分 | `@tiling_revamped_key_equalize` |
| `M-F` | 翻转 | `@tiling_revamped_key_flip` |
| `M-G` | 放大主窗格 | `@tiling_revamped_key_master_grow` |
| `M-H` | main-horizontal | `@tiling_revamped_key_main_horizontal` |
| `M-I` | 按键帮助 | `@tiling_revamped_key_help` |
| `M-J` | 跳到标记 | `@tiling_revamped_key_jump` |
| `M-K` | 标记窗格 | `@tiling_revamped_key_mark` |
| `M-L` | 布局选择器 | `@tiling_revamped_key_pick_layout` |
| `M-M` | 提升为主窗格 | `@tiling_revamped_key_promote` |
| `M-N` | 焦点前进 | `@tiling_revamped_key_focus_forward` |
| `M-O` | 循环布局 | `@tiling_revamped_key_cycle` |
| `M-P` | 焦点后退 | `@tiling_revamped_key_focus_back` |
| `M-Q` | 跳到任意窗格 | `@tiling_revamped_key_pane_jump` |
| `M-R` | 旋转 | `@tiling_revamped_key_rotate` |
| `M-S` | spiral | `@tiling_revamped_key_spiral` |
| `M-T` | 草稿窗 | `@tiling_revamped_key_scratchpad` |
| `M-U` | 撤销 | `@tiling_revamped_key_undo` |
| `M-V` | main-vertical | `@tiling_revamped_key_main_vertical` |
| `M-W` | 与最大窗格交换 | `@tiling_revamped_key_swap_biggest` |
| `M-X` | 缩小主窗格 | `@tiling_revamped_key_master_shrink` |
| `M-Y` | 同步窗格 | `@tiling_revamped_key_sync` |
| `M-Z` | 重做 | `@tiling_revamped_key_redo` |

设置前不绑定：`@tiling_revamped_key_swap_up`、`@tiling_revamped_key_swap_down`、`@tiling_revamped_key_swap_left`、`@tiling_revamped_key_swap_right`、`@tiling_revamped_key_project`（还需要 `@tiling_revamped_project_dir`）和 `@tiling_revamped_key_pick_layout_alt`（root 表中的 Alt 键打开选择器，在 vim 或 fzf 中按键原样传递）。`@tiling_revamped_key_back_and_forth` 默认 `Tab`，在工作区模式下为 `M-Tab`。两个操作占用同一按键时，你设置的按键优先，并报告冲突。你自己已经绑定的默认按键保持不变，`doctor` 会说明。

## 选项

每个选项也可以用带连字符的命令参数给出，如 `--split-ratio 60`，或用环境变量，如 `TILING_REVAMPED_SPLIT_RATIO`；命令行优先于环境变量，环境变量优先于 tmux 选项。`doctor` 会指出插件不认识的取值。

| tmux 选项 | 默认值 | 含义 |
| :------- | :------- | :------- |
| `@tiling_revamped_auto_apply` | `1` | 窗格变化时重新应用布局 |
| `@tiling_revamped_enabled` | 空 | 窗口选项：`1` 表示该窗口重新应用，其他值则不 |
| `@tiling_revamped_dynamic_layout` | 空 | 以空格分隔的 `count:layout` 对 |
| `@tiling_revamped_app_rules` | 空 | 按行分隔的 `pattern:action` 规则 |
| `@tiling_revamped_default_layout` | 空 | 每个新窗口的布局 |
| `@tiling_revamped_default_orientation` | `brvc` | 没有标志的窗口使用的 BSP 标志 |
| `@tiling_revamped_split_ratio` | `50` | 第一次 BSP 分割，20 到 80 |
| `@tiling_revamped_master_ratio` | `60` | 主窗格大小，20 到 90 |
| `@tiling_revamped_main_center_ratio` | `60` | 中间宽度，20 到 90 |
| `@tiling_revamped_resize_step` | `5` | 每次缩放的百分比，1 到 20 |
| `@tiling_revamped_focus_resize` | `0` | `1` 放大当前窗格 |
| `@tiling_revamped_focus_ratio` | `62` | 放大后的大小，10 到 90 |
| `@tiling_revamped_focus_history` | `0` | `1` 记录焦点 |
| `@tiling_revamped_focus_max` | `20` | 历史条数，2 到 500 |
| `@tiling_revamped_cycle_layouts` | `dwindle spiral grid main-vertical main-horizontal main-center monocle deck` | 循环顺序 |
| `@tiling_revamped_alt_keys` | `0` | `1` 在 root 表中用 Alt 绑定 |
| `@tiling_revamped_navigator` | `0` | `1` 绑定识别 vim 的 `M-h`、`M-j`、`M-k`、`M-l` |
| `@tiling_revamped_workspaces` | `0` | `1` 与 `alt_keys` 一起绑定 `M-0` 到 `M-9` |
| `@tiling_revamped_shiftnum` | `!@#$%^&*()` | Shift 加 1 到 0 的字符 |
| `@tiling_revamped_project_dir` | 空 | 项目启动器的根目录 |
| `@tiling_revamped_project_depth` | `1` | 搜索的目录深度 |
| `@tiling_revamped_scratch_width` | `80%` | 草稿窗宽度 |
| `@tiling_revamped_scratch_height` | `75%` | 草稿窗高度 |
| `@tiling_revamped_pick_width` | `60%` | 选择器宽度 |
| `@tiling_revamped_pick_height` | `40%` | 选择器高度 |
| `@tiling_revamped_pick_preview_width` | `60%` | 选择器预览宽度 |
| `@tiling_revamped_jump_width` | `70%` | 窗格跳转宽度 |
| `@tiling_revamped_jump_height` | `60%` | 窗格跳转高度 |
| `@tiling_revamped_jump_preview_width` | `60%` | 窗格跳转预览宽度 |
| `@tiling_revamped_help_width` | `50%` | 按键帮助宽度 |
| `@tiling_revamped_help_height` | `60%` | 按键帮助高度 |
| `@tiling_revamped_smart_borders` | `0` | `1` 隐藏唯一窗格的边框 |
| `@tiling_revamped_border_status` | `top` | 恢复时的边框位置 |
| `@tiling_revamped_warn_conflicts` | `1` | `0` 不提示按键冲突 |
| `@tiling_revamped_enable_logging` | `0` | `1` 把错误记到 `~/.tmux/tiling-revamped-logs/` |

## 自动化

`auto_apply` 开启时，分割、关闭、退出和调整大小的钩子会重新应用窗口布局。`@tiling_revamped_dynamic_layout '1:monocle 2:main-vertical 3:dwindle'` 按窗格数量选布局。`@tiling_revamped_app_rules` 用通配符匹配新窗格的命令，第一条匹配生效；`master` 提升窗格，`float` 和 `scratchpad` 打标签。`@revamped_theme` 设置整个家族的主题。布局名在窗口选项 `@tiling_revamped_layout` 中，可用于状态栏。`restore-layouts` 在恢复会话后重新应用所有布局。标记在 `@tiling_revamped_marks`，预设以 `layout:flags:ratio` 存在 `@tiling_revamped_preset_<name>`，已绑定的按键和冲突在 `@tiling_revamped_bindings` 和 `@tiling_revamped_conflicts`。

`alt_keys` 和 `workspaces` 开启时，`M-1` 到 `M-9` 和 `M-0` 切换到窗口 1 到 10，Alt 加 Shift 数字把窗格移过去，`M-Tab` 返回。

```mermaid
graph LR
    Key[key binding] --> Tool[bin/tiling-revamped]
    Hook[tmux hook] --> Tool
    Tool --> Lib[lib]
    Lib --> Tmux[one tmux call]
    Tmux --> State[(tmux user options)]
```

## 界面

<details>
<summary>所有界面，用 <code>make screens</code> 在真实的 tmux 中录制，按键显示在状态行上</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/dwindle.png" alt="tiling-revamped: dwindle"><br><sub><code>dwindle</code>，来自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/spiral.png" alt="tiling-revamped: spiral"><br><sub><code>spiral</code>，来自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/grid.png" alt="tiling-revamped: grid"><br><sub><code>grid</code>，来自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-vertical.png" alt="tiling-revamped: main-vertical"><br><sub><code>main-vertical</code>，来自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/main-horizontal.png" alt="tiling-revamped: main-horizontal"><br><sub><code>main-horizontal</code>，来自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/main-center.png" alt="tiling-revamped: main-center"><br><sub><code>main-center</code>，来自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/monocle.png" alt="tiling-revamped: monocle"><br><sub><code>monocle</code>，来自 <code>layouts.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/deck.png" alt="tiling-revamped: deck"><br><sub><code>deck</code>，来自 <code>layouts.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rotate.png" alt="tiling-revamped: rotate"><br><sub><code>rotate</code>，来自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/flip.png" alt="tiling-revamped: flip"><br><sub><code>flip</code>，来自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/resize.png" alt="tiling-revamped: resize"><br><sub><code>resize</code>，来自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/sync.png" alt="tiling-revamped: sync"><br><sub><code>sync</code>，来自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/undo.png" alt="tiling-revamped: undo"><br><sub><code>undo</code>，来自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/redo.png" alt="tiling-revamped: redo"><br><sub><code>redo</code>，来自 <code>operations.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/cycle.png" alt="tiling-revamped: cycle"><br><sub><code>cycle</code>，来自 <code>operations.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/mark.png" alt="tiling-revamped: mark"><br><sub><code>mark</code>，来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/jump.png" alt="tiling-revamped: jump"><br><sub><code>jump</code>，来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/scratchpad.png" alt="tiling-revamped: scratchpad"><br><sub><code>scratchpad</code>，来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/picker.png" alt="tiling-revamped: picker"><br><sub><code>picker</code>，来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help-overlay.png" alt="tiling-revamped: help-overlay"><br><sub><code>help-overlay</code>，来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/pane-jump.png" alt="tiling-revamped: pane-jump"><br><sub><code>pane-jump</code>，来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/project.png" alt="tiling-revamped: project"><br><sub><code>project</code>，来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/swap-pick.png" alt="tiling-revamped: swap-pick"><br><sub><code>swap-pick</code>，来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/info.png" alt="tiling-revamped: info"><br><sub><code>info</code>，来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/json.png" alt="tiling-revamped: json"><br><sub><code>json</code>，来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status.png" alt="tiling-revamped: status"><br><sub><code>status</code>，来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="tiling-revamped: doctor"><br><sub><code>doctor</code>，来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/version.png" alt="tiling-revamped: version"><br><sub><code>version</code>，来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/error.png" alt="tiling-revamped: error"><br><sub><code>error</code>，来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="tiling-revamped: menu"><br><sub><code>menu</code>，来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dynamic.png" alt="tiling-revamped: dynamic"><br><sub><code>dynamic</code>，来自 <code>options.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/workspaces.png" alt="tiling-revamped: workspaces"><br><sub><code>workspaces</code>，来自 <code>options.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="tiling-revamped: themes"><br><sub><code>themes</code>，来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="tiling-revamped: help"><br><sub><code>help</code>，来自 <code>help.tape</code></sub></td>
</tr>
</table>

</details>

## 可移植性

插件是 POSIX `sh`。CI 在下面每一行上运行全部测试。

| Shell | 状态 |
| :------ | :------- |
| `dash`、macOS 上的 `/bin/sh` | 支持 |
| `bash` 3.2 和 5.x、系统自带的 `zsh` 和 Homebrew 的 `zsh` | 支持 |

| 系统 | 状态 |
| :------- | :------- |
| macOS | Apple Silicon 上的 Tahoe，使用系统自带的工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 开发

| 命令 | 运行内容 |
| :-------- | :------------- |
| `make fmt` | 对每个脚本运行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，零告警 |
| `make test` | 在系统 `sh` 下运行 bats 测试 |
| `make test-all` | 在每个已安装的 shell 下运行测试，macOS 上包括 bash 和 zsh 的两种构建 |
| `make test-linux` | 在 Ubuntu 容器中运行测试 |
| `make coverage` | 在这台 Mac 和 Ubuntu 容器中运行 bashcov，合并后以 100% 为门槛 |
| `make screens` | 用 VHS 在 tmux 中从真实插件录制上面的界面，在 macOS 上运行 |
| `make install` | 把命令、man 手册和补全安装到 `PREFIX` 下 |

在 macOS 上，运行 `brew bundle` 会根据 [`Brewfile`](Brewfile) 安装这些目标用到的所有工具。

提交遵循 Conventional Commits 格式，直接进入 `main`。`main` 上的 `ci` 通过后，`release.yml` 运行 semantic-release：自上一个标签以来的每个 `feat` 或 `fix` 都会发布新版本，更新版本常量，并把说明写进 [`CHANGELOG.md`](CHANGELOG.md)。

## 许可证

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

这个插件是 tmux-revamped 插件家族的一员。每个成员都带有 [`FAMILY.md`](FAMILY.md) 中相同的约定和相同的共享库，并且设计为一起安装：没有成员占用另一个成员占用的按键或 tmux 选项。

在一个成员中发现的缺陷，要在全部成员中排查之后才算修复完成。

| 成员 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 编辑并保存 tmux 配置后，它会自动重新加载，无需按键，也无需命令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 状态栏显示电池状态，从不阻塞状态栏渲染 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 状态栏显示每个已连接的蓝牙设备及其电量，不阻塞渲染 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 状态栏显示 CPU 负载、温度和频率，从不阻塞渲染 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 状态栏显示磁盘用量，从不阻塞状态栏渲染 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 从屏幕上挑选 URL、路径、哈希或任意其他词元，并输入到光标处，全部用纯 shell 实现 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在弹出窗口中的 fzf 选择器里切换、关闭、重命名或创建 tmux 会话、窗口和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | 在 tmux 状态栏中显示活动窗格的 git 分支、改动和托管平台计数，且不阻塞渲染 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | 在 tmux 状态栏中显示 NVIDIA、AMD、Intel 和 Apple GPU 的负载、温度、频率、功耗和显存 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 状态栏中显示当前的 Kubernetes 上下文和命名空间，不依赖 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在弹出窗口或新窗口中启动任意 TUI 应用，从当前窗格的目录开始，每个应用可配置一个按键 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 将任意窗格保存到文件：实时日志、完整回滚缓冲区或一次性截图 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 状态栏显示正在播放的曲目，从不阻塞状态栏渲染 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 状态栏显示网络吞吐量，从不阻塞渲染 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和窗口管理按键，适配 tmux 版本，兼容 vim，每个 prefix 按键都可禁用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 保存 tmux 的所有会话、窗口和窗格，按定时器自动保存，并在重启后全部恢复 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起点：共享库、bats 测试框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 状态栏中的番茄钟计时器，所有状态都保存在 tmux 选项中，不使用临时文件 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 状态栏显示内存、交换空间和内存压力，在后台采样，渲染从不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用鼠标在 tmux 状态栏上拖动窗口标签来移动该窗口 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 将鼠标滚轮交给能自行滚动的应用，其他情况下进入 tmux 复制模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和终端区分的合理默认设置，不改动你自己设置的选项 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | **本插件**，tmux 的平铺窗口管理：八种布局，包括 BSP dwindle 和 spiral，并支持撤销布局 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 状态栏中的本地时钟和世界时钟，按一天中的时段着色，并提供倒计时和夏令时提醒 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在后台从 wttr.in 获取天气并显示在状态栏，状态栏无需等待 |

<!-- family:end -->
