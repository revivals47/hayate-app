#!/bin/bash
# System Info Report: an example Hayate script plugin.
# Based on a script by mrfragger (https://github.com/revivals47/hayate-app/issues/19).
#
# Hayate sends one JSON event on stdin. On "contextMenu" this answers at once with a menu
# item; choosing it sends "action", which writes the report and opens it in TextEdit.
# Hayate stops a plugin after 5 seconds, and an action the user chose after 60.
#
# Inside a plugin HOME and TMPDIR point to a folder Hayate deletes afterwards, and PATH
# is /usr/bin:/bin:/usr/local/bin. So /usr/sbin is added, the real home folder is looked
# up, Homebrew is found by its full path, and the report goes to /tmp.
# system_profiler and the labels it prints follow the language of your Mac.

input=$(cat)

case "$input" in
  *'"contextMenu"'*)
    echo '{"menuItems": [{"title": "System Info Report", "icon": "info.circle", "action": "report"}]}'
    exit 0 ;;
  *'"action"'*) ;;
  *) exit 0 ;;
esac

# sysctl, networksetup and diskutil live in /usr/sbin
PATH="$PATH:/usr/sbin:/sbin"
home=$(eval echo "~$(id -un)")
tmpfile="/tmp/sysinfo.$(date +%Y%m%d_%H%M%S)_$$.txt"

section() {
  echo "========= $1 =========" >> "$tmpfile"
  echo >> "$tmpfile"
}

section "Date"
date >> "$tmpfile"
echo >> "$tmpfile"

section "CPU"
sysctl -n machdep.cpu.brand_string >> "$tmpfile"
echo >> "$tmpfile"

for s in SPSoftwareDataType SPStorageDataType SPDisplaysDataType SPAudioDataType SPBluetoothDataType \
         SPUSBDataType SPThunderboltDataType SPPowerDataType SPNetworkDataType; do
  section "$s"
  system_profiler -timeout 10 "$s" >> "$tmpfile" 2>/dev/null
  echo >> "$tmpfile"
done

section "Network Hardware Ports"
networksetup -listallhardwareports >> "$tmpfile"
echo >> "$tmpfile"

section "Wi-Fi Info"
networksetup -getinfo Wi-Fi >> "$tmpfile"
echo >> "$tmpfile"

section "Wi-Fi DNS Servers"
networksetup -getdnsservers Wi-Fi >> "$tmpfile"
echo >> "$tmpfile"

section "Memory (vm_stat)"
vm_stat >> "$tmpfile"
echo >> "$tmpfile"

section "Disk Layout (diskutil list)"
diskutil list >> "$tmpfile"
echo >> "$tmpfile"

section "Home Folder Sizes"
( cd "$home" && du -sh Desktop Music Documents Downloads Pictures Movies 2>/dev/null | sort -rh ) >> "$tmpfile"
echo >> "$tmpfile"

brew=""
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && brew="$b" && break
done
if [ -n "$brew" ]; then
  section "Brew Installed Apps (30MB+)"
  brew_cellar=$(HOME="$home" "$brew" --cellar)
  du -sk "$brew_cellar"/*/* 2>/dev/null | awk -v min=30720 '$1 >= min' | sort -rn | awk -F'/' '{
    split($0, a, "\t")
    size_kb = a[1]
    path = $0
    sub(/^[0-9]+\t/, "", path)
    n = split(path, parts, "/")
    name = parts[n-1] " " parts[n]
    if (size_kb >= 1048576) {
      printf "%-20s %.1fG\n", name, size_kb/1048576
    } else {
      printf "%-20s %dM\n", name, size_kb/1024
    }
  }' >> "$tmpfile"
  echo >> "$tmpfile"
fi

[ -n "$SYSINFO_NO_OPEN" ] || open -a TextEdit "$tmpfile"
