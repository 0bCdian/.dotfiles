#!/bin/bash
# Region screenshot that can cross monitors: pick with slurp, grab with grim,
# then annotate in tensaku.

dir=${OMARCHY_SCREENSHOT_DIR:-$(xdg-user-dir PICTURES)/Screenshots}
file="$dir/screenshot-$(date +%F_%H-%M-%S)-span.png"

# First line is the freeze PID, printed even when the pick is cancelled.
{ read -r freeze; read -r geo; } < <(omarchy-capture-region region --keep-freeze)
trap '[[ -n $freeze ]] && kill "$freeze" 2>/dev/null' EXIT
[[ -n $geo ]] || exit 1

mkdir -p "$dir" && grim -g "$geo" "$file" || exit 1
[[ -n $freeze ]] && kill "$freeze" 2>/dev/null
wl-copy --type image/png <"$file"
exec tensaku-edit "$file"
