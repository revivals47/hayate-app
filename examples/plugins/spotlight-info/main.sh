#!/bin/bash
# Spotlight Info: an example Hayate script plugin.
#
# Select a file and the preview panel shows what Spotlight has recorded about it: page
# count, length, size in pixels, codecs, and the address it was downloaded from.
# Only the values the file has are shown.
#
# Hayate sends {"event": "preview", "urls": [path]} on stdin and shows the "preview"
# object of the JSON printed back. plutil (part of macOS) reads and writes the JSON.
# Previews must answer within 5 seconds; mdls takes a fraction of one.

input=$(cat)
path=$(printf '%s' "$input" | plutil -extract urls.0 raw -o - - 2>/dev/null)
[ -e "$path" ] || exit 0

# One attribute; nothing when Spotlight has none. Lists are joined with ", ".
md() {
  mdls -raw -name "$1" "$path" 2>/dev/null | tr -d '\0' |
    sed -e '/^(null)$/d' -e 's/^(//' -e 's/)$//' -e 's/^ *"//' -e 's/",\{0,1\} *$//' -e '/^$/d' |
    awk '!seen[$0]++' | paste -sd ',' - | sed 's/,/, /g'
}

plist=$(mktemp -t spotlight-info) || exit 0
trap 'rm -f "$plist"' EXIT
plutil -create xml1 "$plist"
plutil -insert preview -dictionary "$plist"
add() { [ -n "$2" ] && plutil -insert "preview.$1" -string "$2" "$plist"; }

add Pages "$(md kMDItemNumberOfPages)"

seconds=$(md kMDItemDurationSeconds)
if [ -n "$seconds" ]; then
  s=${seconds%.*}
  add Length "$(printf '%d:%02d:%02d' $((s / 3600)) $((s % 3600 / 60)) $((s % 60)))"
fi

w=$(md kMDItemPixelWidth); h=$(md kMDItemPixelHeight)
[ -n "$w" ] && [ -n "$h" ] && add Pixels "$w × $h"

add Codecs "$(md kMDItemCodecs)"
add Downloaded "$(md kMDItemWhereFroms)"

# Print only when something was found
[ "$(plutil -extract preview raw -o - "$plist")" = "0" ] && exit 0
plutil -convert json -o - "$plist"
