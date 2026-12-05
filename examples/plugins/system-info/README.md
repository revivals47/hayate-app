# System Info Report — example Hayate plugin

Right-click any file or folder in Hayate and choose **System Info Report**. Hayate
collects details about your Mac into a text file and opens it in TextEdit: CPU,
macOS, storage, displays, audio, Bluetooth, USB, Thunderbolt, power, network,
Wi-Fi, memory, disk layout, the size of your main home folders, and Homebrew
packages over 30 MB.

`system_profiler` prints its labels in the language of your Mac, so the report
reads in your language (the `=====` headings stay in English).

Based on a script by [mrfragger](https://github.com/mrfragger), shared in
[hayate-app#19](https://github.com/revivals47/hayate-app/issues/19).

## Install

Needs Hayate 2.4.34 or later (earlier versions stop a plugin after 5 seconds; the
report takes about 10).

1. Copy the `system-info` folder into
   `~/Library/Application Support/MacExplorer/Plugins/`
2. Quit and reopen Hayate.

To remove it, delete the folder and reopen Hayate.

## How it works

Hayate sends each plugin one JSON event on standard input. This script answers a
`contextMenu` event at once with the menu item; choosing the item sends an `action`
event, which writes the report to `/tmp/sysinfo.<date>_<pid>.txt` and opens it.

Plugins run with your user's permissions but in a reduced environment:

- `HOME` and `TMPDIR` point to a temporary folder that Hayate deletes afterwards, so
  the script looks up your real home folder and writes the report to `/tmp`.
- `PATH` is `/usr/bin:/bin:/usr/local/bin`, so the script adds `/usr/sbin` and
  finds Homebrew by its full path.
- Menus and previews must answer within 5 seconds; an action you choose may run for
  60. Choosing it again while it runs does nothing.

Only install plugins you trust: a plugin can read and change any file you can.
