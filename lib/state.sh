#!/bin/sh

[ -n "${TILING_REVAMPED_STATE_LOADED:-}" ] && return 0
TILING_REVAMPED_STATE_LOADED=1

TILING_REVAMPED_SETTINGS='auto_apply	1
dynamic_layout	
app_rules	
default_layout	
default_orientation	brvc
split_ratio	50
master_ratio	60
main_center_ratio	60
resize_step	5
focus_resize	0
focus_ratio	62
focus_history	0
focus_max	20
cycle_layouts	dwindle spiral grid main-vertical main-horizontal main-center monocle deck
alt_keys	0
navigator	0
workspaces	0
shiftnum	!@#$%^&*()
project_dir	
project_depth	1
scratch_width	80%
scratch_height	75%
pick_width	60%
pick_height	40%
pick_preview_width	60%
jump_width	70%
jump_height	60%
jump_preview_width	60%
help_width	50%
help_height	60%
smart_borders	0
border_status	top
warn_conflicts	1
enable_logging	0
key_dwindle	M-D
key_spiral	M-S
key_balance	M-B
key_equalize	M-E
key_promote	M-M
key_rotate	M-R
key_flip	M-F
key_circulate	M-C
key_autotile	M-A
key_cycle	M-O
key_mark	M-K
key_jump	M-J
key_scratchpad	M-T
key_main_vertical	M-V
key_main_horizontal	M-H
key_master_grow	M-G
key_master_shrink	M-X
key_sync	M-Y
key_swap_up	
key_swap_down	
key_swap_left	
key_swap_right	
key_pick_layout	M-L
key_pick_layout_alt	
key_undo	M-U
key_redo	M-Z
key_help	M-I
key_swap_biggest	M-W
key_focus_back	M-P
key_focus_forward	M-N
key_pane_jump	M-Q
key_project	
key_back_and_forth	Tab'
TILING_REVAMPED_NAMES='auto_apply dynamic_layout app_rules default_layout default_orientation split_ratio master_ratio main_center_ratio resize_step focus_resize focus_ratio focus_history focus_max cycle_layouts alt_keys navigator workspaces shiftnum project_dir project_depth scratch_width scratch_height pick_width pick_height pick_preview_width jump_width jump_height jump_preview_width help_width help_height smart_borders border_status warn_conflicts enable_logging key_dwindle key_spiral key_balance key_equalize key_promote key_rotate key_flip key_circulate key_autotile key_cycle key_mark key_jump key_scratchpad key_main_vertical key_main_horizontal key_master_grow key_master_shrink key_sync key_swap_up key_swap_down key_swap_left key_swap_right key_pick_layout key_pick_layout_alt key_undo key_redo key_help key_swap_biggest key_focus_back key_focus_forward key_pane_jump key_project key_back_and_forth'
TILING_REVAMPED_KINDS='auto_apply	1 true 0 false
default_layout	dwindle spiral grid main-vertical main-horizontal main-center monocle deck
split_ratio	number 20 80
master_ratio	number 20 90
main_center_ratio	number 20 90
resize_step	number 1 20
focus_resize	1 true 0 false
focus_ratio	number 10 90
focus_history	1 true 0 false
focus_max	number 2 500
alt_keys	1 true 0 false
navigator	1 true 0 false
workspaces	1 true 0 false
project_depth	number 1
smart_borders	1 true 0 false
border_status	off top bottom
warn_conflicts	1 true 0 false
enable_logging	1 0'
TILING_REVAMPED_PLAN=""
TILING_REVAMPED_SET=" "
TILING_REVAMPED_EMPTY="''"
TILING_REVAMPED_RIDE=""
TILING_REVAMPED_TOOL=""
TILING_REVAMPED_IN_POPUP=0
TILING_REVAMPED_AUTOMATIC=0
TILING_REVAMPED_REPLAYING=0
TILING_REVAMPED_UNDO_DEPTH=10
TILING_REVAMPED_FZF_MIN=0.53.0
TILING_REVAMPED_SWAP_PICK_WIDTH=70%
TILING_REVAMPED_SWAP_PICK_HEIGHT=60%
TILING_REVAMPED_PROJECT_PICK_WIDTH=60%
TILING_REVAMPED_PROJECT_PICK_HEIGHT=40%
TILING_REVAMPED_LAYOUTS='dwindle spiral grid main-vertical main-horizontal main-center monocle deck'
TILING_REVAMPED_STATE='window	#{window_id}
pane	#{pane_id}
panes	#{window_panes}
width	#{window_width}
height	#{window_height}
pane_width	#{pane_width}
pane_height	#{pane_height}
zoomed	#{window_zoomed_flag}
layout	#{@tiling_revamped_layout}
orientation	#{@tiling_revamped_orientation}
history	#{@tiling_revamped_layout_history}
redo	#{@tiling_revamped_layout_redo}
monocle_prev	#{@tiling_revamped_monocle_prev_layout}
enabled	#{@tiling_revamped_enabled}
command	#{pane_current_command}'
TILING_REVAMPED_S_auto_apply=''
TILING_REVAMPED_S_dynamic_layout=''
TILING_REVAMPED_S_app_rules=''
TILING_REVAMPED_S_default_layout=''
TILING_REVAMPED_S_default_orientation=''
TILING_REVAMPED_S_split_ratio=''
TILING_REVAMPED_S_master_ratio=''
TILING_REVAMPED_S_main_center_ratio=''
TILING_REVAMPED_S_resize_step=''
TILING_REVAMPED_S_focus_resize=''
TILING_REVAMPED_S_focus_ratio=''
TILING_REVAMPED_S_focus_history=''
TILING_REVAMPED_S_focus_max=''
TILING_REVAMPED_S_cycle_layouts=''
TILING_REVAMPED_S_alt_keys=''
TILING_REVAMPED_S_navigator=''
TILING_REVAMPED_S_workspaces=''
TILING_REVAMPED_S_shiftnum=''
TILING_REVAMPED_S_project_dir=''
TILING_REVAMPED_S_project_depth=''
TILING_REVAMPED_S_scratch_width=''
TILING_REVAMPED_S_scratch_height=''
TILING_REVAMPED_S_pick_width=''
TILING_REVAMPED_S_pick_height=''
TILING_REVAMPED_S_pick_preview_width=''
TILING_REVAMPED_S_jump_width=''
TILING_REVAMPED_S_jump_height=''
TILING_REVAMPED_S_jump_preview_width=''
TILING_REVAMPED_S_help_width=''
TILING_REVAMPED_S_help_height=''
TILING_REVAMPED_S_smart_borders=''
TILING_REVAMPED_S_border_status=''
TILING_REVAMPED_S_warn_conflicts=''
TILING_REVAMPED_S_enable_logging=''
TILING_REVAMPED_S_key_pick_layout_alt=''
TILING_REVAMPED_S_key_project=''
TILING_REVAMPED_S_key_back_and_forth=''
for tiling_revamped_state_key in dwindle spiral balance equalize promote rotate flip circulate autotile cycle mark jump scratchpad main_vertical main_horizontal master_grow master_shrink sync swap_up swap_down swap_left swap_right pick_layout undo redo help swap_biggest focus_back focus_forward pane_jump; do
  eval "TILING_REVAMPED_S_key_${tiling_revamped_state_key}=''"
done
TILING_REVAMPED_W_window=''
TILING_REVAMPED_W_pane=''
TILING_REVAMPED_W_panes=''
TILING_REVAMPED_W_width=''
TILING_REVAMPED_W_height=''
TILING_REVAMPED_W_pane_width=''
TILING_REVAMPED_W_pane_height=''
TILING_REVAMPED_W_zoomed=''
TILING_REVAMPED_W_layout=''
TILING_REVAMPED_W_orientation=''
TILING_REVAMPED_W_history=''
TILING_REVAMPED_W_redo=''
TILING_REVAMPED_W_monocle_prev=''
TILING_REVAMPED_W_enabled=''
TILING_REVAMPED_W_command=''
