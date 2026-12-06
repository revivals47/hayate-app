#!/bin/bash
# Copy SHA-256: an example Hayate script plugin.
#
# Right-click one or more files and choose "Copy SHA-256". The checksums go to the
# clipboard, one line per file in the form shasum prints ("<hash>  <name>"), ready to
# paste next to a download or compare with one.
#
# Hayate sends one JSON event on stdin: {"event": ..., "urls": [...], "action": ...}.
# plutil (part of macOS) reads it, so paths with quotes or accents are safe.

input=$(cat)
field() { printf '%s' "$input" | plutil -extract "$1" raw -o - - 2>/dev/null; }

event=$(field event)
count=$(field urls)          # an array gives its length
[ -n "$count" ] || exit 0

# Only offer the item when every selected item is a regular file
for ((i = 0; i < count; i++)); do
  [ -f "$(field "urls.$i")" ] || exit 0
done

case "$event" in
  contextMenu)
    echo '{"menuItems": [{"title": "Copy SHA-256", "icon": "number", "action": "sha256"}]}' ;;
  action)
    out=""
    for ((i = 0; i < count; i++)); do
      path=$(field "urls.$i")
      hash=$(shasum -a 256 "$path" | cut -d' ' -f1) || continue
      out+="$hash  $(basename "$path")"$'\n'
    done
    printf '%s' "$out" | pbcopy ;;
esac
