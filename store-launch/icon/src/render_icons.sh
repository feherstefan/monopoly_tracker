#!/bin/zsh
# Rebuild every icon PNG from the SVG sources with headless Brave.
set -e
HERE=${0:A:h}; OUT=${HERE:h}; PORT=9463
python3 "$HERE/make_icon.py"
TMP=$(mktemp -d)
"/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" --headless=new --no-first-run \
  --user-data-dir="$TMP" --remote-debugging-port=$PORT --hide-scrollbars about:blank >/dev/null 2>&1 &
BRV=$!; trap 'kill $BRV 2>/dev/null; rm -rf "$TMP"' EXIT; sleep 3
WS=$(curl -s localhost:$PORT/json/version | python3 -c 'import sys,json;print(json.load(sys.stdin)["webSocketDebuggerUrl"])')
D=file://$HERE
r() { node "$HERE/render_png.mjs" "$WS" "$D/$1.html" $2 $2 $3 "$OUT/$4"; echo "$4"; }
r icon 1024 0 icon-1024.png
r icon 512 0 play-store-512.png
r android-background 432 0 android-background-432.png
r android-foreground 432 1 android-foreground-432.png
r monochrome 432 1 android-monochrome-432.png
