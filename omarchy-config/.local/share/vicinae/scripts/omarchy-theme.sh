#!/bin/bash
# @vicinae.schemaVersion 1
# @vicinae.title Omarchy Theme
# @vicinae.mode silent
# @vicinae.icon 🎨
# @vicinae.keywords ["appearance", "colors", "style"]

# Vicinae labels a file with its name and previews it, so each theme is a link
# to its preview named after the theme.
links="${XDG_CACHE_HOME:-$HOME/.cache}/omarchy/vicinae-themes"
current=$(omarchy-theme-current)

rm -rf "$links" && mkdir -p "$links" || exit 1
while read -r folder && read -r name <&3; do
  for dir in "$HOME/.config/omarchy/themes" "$OMARCHY_PATH/themes"; do
    [[ -f $dir/$folder/preview.png ]] && ln -s "$dir/$folder/preview.png" "$links/$name" && break
  done || echo "$name"
done < <(omarchy-theme-list --folders) 3< <(omarchy-theme-list) >"$links/.plain"

# The current theme goes first.
pick=$({
  find "$links" -type l -name "$current"
  grep -x "$current" "$links/.plain"
  { find "$links" -type l; cat "$links/.plain"; } | grep -v -e "/$current\$" -e "^$current\$" | sort
} | vicinae dmenu --navigation-title "Omarchy Theme" --section-title "Current: $current" --placeholder "Theme")

[[ -n $pick ]] || exit 0
omarchy-theme-set "${pick##*/}" >/dev/null 2>&1 && echo "${pick##*/}" || echo "Couldn't set ${pick##*/}"
