# Example Hayate plugins

| Plugin | What it does |
|---|---|
| [system-info](system-info) | Right-click → **System Info Report**: hardware, network, disk and Homebrew details in a text file, opened in TextEdit |
| [checksum](checksum) | Right-click files → **Copy SHA-256**: their checksums to the clipboard |
| [spotlight-info](spotlight-info) | Preview panel: pages, length, size in pixels, codecs and download address, from Spotlight |

## Install

Paste this into Terminal, with the plugin's name in the first line:

```bash
name=system-info
d="$HOME/Library/Application Support/MacExplorer/Plugins/$name"
mkdir -p "$d" && for f in plugin.json main.sh; do
  curl -fsSL -o "$d/$f" "https://raw.githubusercontent.com/revivals47/hayate-app/main/examples/plugins/$name/$f" || break
done && chmod +x "$d/main.sh" && echo "Installed $name. Quit and reopen Hayate."
```

Then quit and reopen Hayate. To remove a plugin, delete its folder and reopen Hayate.

Downloading the files from the GitHub page with the browser saves the web page
instead of the file; Hayate 2.4.35 and later say so in the Plugins menu. Use the
command above, or the **Raw** button on each file.

## Writing your own

A plugin is a folder with `plugin.json` and a script. Hayate sends the script one
JSON event on standard input and reads JSON back:

| Hook | Sent when | The script prints |
|---|---|---|
| `contextMenu` | the right-click menu opens | `{"menuItems": [{"title": …, "icon": <SF Symbol>, "action": …}]}` |
| `action` | one of those items is chosen | nothing needed |
| `preview` | a file is selected | `{"preview": {"Label": "value", …}}` |
| `fileSelect`, `directoryChange` | the selection or folder changes | nothing needed |

The event looks like `{"event": "contextMenu", "urls": ["/path", …], "action": "…"}`.
`plutil` (part of macOS) reads it safely in a shell script, as these examples show.

Plugins run with your user's permissions in a reduced environment: `HOME` and
`TMPDIR` are a temporary folder deleted afterwards, and `PATH` is
`/usr/bin:/bin:/usr/local/bin`. Hooks must answer within 5 seconds; an action you
choose may run for 60 (Hayate 2.4.34 and later).

Only install plugins you trust: a plugin can read and change any file you can.
