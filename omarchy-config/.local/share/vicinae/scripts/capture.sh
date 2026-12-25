#!/bin/bash
# @vicinae.schemaVersion 1
# @vicinae.title Capture
# @vicinae.mode silent
# @vicinae.icon 📷
# @vicinae.keywords ["screenshot", "record", "screenrecord", "ocr", "text", "qr", "color", "scroll"]

options() {
  omarchy-capture-screenrecording --status >/dev/null 2>&1 && echo "Stop recording"
  printf '%s\n' "Region" "Window" "Full screen" "Scrolling" "Text" "QR code" "Color" \
    "Record" "Record with desktop audio" "Record with desktop audio and microphone"
  omarchy-hw-webcam && echo "Record with audio and webcam"
}

pick=$(options | vicinae dmenu --navigation-title "Capture" --no-section --placeholder "Capture")

record=omarchy-capture-screenrecording
case $pick in
"Stop recording") cmd=($record --stop-recording) ;;
"Region") cmd=(omarchy-capture-screenshot) ;;
"Window") cmd=(omarchy-capture-screenshot window) ;;
"Full screen") cmd=(omarchy-capture-screenshot fullscreen) ;;
"Scrolling")
  # tensaku stitches these, so they open in its editor; Enter copies and saves.
  dir=${OMARCHY_SCREENSHOT_DIR:-$(xdg-user-dir PICTURES)/Screenshots}
  cmd=(tensaku --scroll-capture --copy-command wl-copy --save-after-copy --early-exit
    --actions-on-enter save-to-clipboard
    --output-filename "$dir/screenshot-%Y-%m-%d_%H-%M-%S.png")
  ;;
"Text") cmd=(omarchy-capture-text) ;;
"QR code") cmd=(omarchy-capture-qr) ;;
"Color") cmd=(omarchy-capture-color) ;;
"Record") cmd=($record) ;;
"Record with desktop audio") cmd=($record --with-desktop-audio) ;;
"Record with desktop audio and microphone") cmd=($record --with-desktop-audio --with-microphone-audio) ;;
"Record with audio and webcam") cmd=(omarchy-capture-screenrecording-with-webcam) ;;
*) exit 0 ;;
esac

sleep 0.3 # let vicinae's window fade out of the shot
setsid -f "${cmd[@]}" >/dev/null 2>&1
