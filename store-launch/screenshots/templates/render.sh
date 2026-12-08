#!/bin/zsh
# Render every frame template to a store-sized PNG with headless Brave.
# Usage: ./render.sh [glob]   e.g. ./render.sh 'ios-6.9-en-0*'
set -e
HERE=${0:A:h}
ROOT=${HERE:h:h:h}          # repository root (fonts + sources are served from it)
OUT=${HERE:h}
HTTP_PORT=8812
CDP_PORT=9462
PATTERN=${1:-*}
python3 "$HERE/build_frames.py"
TMP=$(mktemp -d)
python3 -m http.server $HTTP_PORT --directory "$ROOT" >/dev/null 2>&1 &
SRV=$!
"/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" --headless=new --no-first-run \
  --user-data-dir="$TMP" --remote-debugging-port=$CDP_PORT --hide-scrollbars about:blank >/dev/null 2>&1 &
BRV=$!
trap 'kill $SRV $BRV 2>/dev/null; rm -rf "$TMP"' EXIT
sleep 3
WS=$(curl -s localhost:$CDP_PORT/json/version | python3 -c 'import sys,json;print(json.load(sys.stdin)["webSocketDebuggerUrl"])')
for f in "$HERE"/frames/${~PATTERN}.html; do
  name=${f:t:r}                      # e.g. ios-6.9-en-01
  device=${name%-*-*}; rest=${name#$device-}; lang=${rest%-*}; id=${rest#*-}
  case $device in
    ios-6.9) W=1320; H=2868;;
    ipad-13) W=2064; H=2752;;
    android-phone) W=1080; H=2160;;
  esac
  mkdir -p "$OUT/$device/$lang"
  node "$HERE/cdp_shot.mjs" "$WS" "http://localhost:$HTTP_PORT/store-launch/screenshots/templates/frames/${f:t}" $W $H 1 0 "$OUT/$device/$lang/$id.png"
  echo "rendered $device/$lang/$id.png"
done
