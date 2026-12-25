#!/bin/bash
# @vicinae.schemaVersion 1
# @vicinae.title Workspace Layout
# @vicinae.mode silent
# @vicinae.icon 🪟
# @vicinae.keywords ["tiling", "scrolling", "floating", "dwindle", "window"]

# "Tiling" is what the bar calls Hyprland's dwindle.
current=$(omarchy-hyprland-workspace-layout-current)
[[ $current == "dwindle" ]] && current=tiling

# The current layout goes first.
pick=$({
  echo "${current^}"
  printf '%s\n' Tiling Scrolling Floating | grep -vx "${current^}"
} | vicinae dmenu --navigation-title "Workspace Layout" --section-title "Current: ${current^}" --placeholder "Layout")

[[ -n $pick ]] || exit 0
mode=${pick,,}
[[ $mode == "tiling" ]] && mode=dwindle
omarchy-hyprland-workspace-layout-toggle "$mode" >/dev/null 2>&1 && echo "$pick" || echo "Couldn't set $pick"
