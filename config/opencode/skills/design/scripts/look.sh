#!/usr/bin/env bash
# Render pages in headless Chromium: screenshots, text, contrast audits, and
# contact sheets. Use for JS-only or bot-protected sites (Material 3,
# Dribbble, Refero, Mobbin), for any gallery where the images are the point,
# and for your own UI and mock-ups.
#
#   look.sh shot  <url> [out.png] [--full] [--mobile] [--dark] [--wait ms]
#   look.sh text  <url> [--wait ms]
#   look.sh both  <url> [out.png] [--full] [--mobile] [--dark] [--wait ms]
#   look.sh audit <url> [--mobile] [--dark] [--wait ms]   contrast + font check
#   look.sh sheet <out.png> <url> <url> ... [--mobile] [--dark] [--wait ms]
#         one browser session, one screenshot per URL, combined into a single
#         labelled contact sheet: the cheap way to scan several galleries.
#         Direct image URLs (CDN thumbnails) are placed as is, without a visit.
#
# Prints the screenshot path. View it with the read tool.
set -euo pipefail

usage() { sed -n '2,15p' "$0"; exit 2; }
mode=${1:-}; [[ -z $mode ]] && usage; shift

urls=(); out=""; full=""; mobile=""; dark=""; wait=3500
if [[ $mode == sheet ]]; then out=${1:-}; [[ -z $out ]] && usage; shift; fi
while (($#)); do
  case $1 in
    --full) full="--full" ;;
    --mobile) mobile=1 ;;
    --dark) dark=1 ;;
    --wait) wait=$2; shift ;;
    http://*|https://*|file://*) urls+=("$1") ;;
    *) out=$1 ;;
  esac
  shift
done
((${#urls[@]})) || usage
url=${urls[0]}

# The browser agent-browser downloads cannot run on NixOS; use a Nix Chromium.
if [[ -z ${AGENT_BROWSER_EXECUTABLE_PATH:-} ]]; then
  if command -v chromium >/dev/null; then
    AGENT_BROWSER_EXECUTABLE_PATH=$(command -v chromium)
  else
    AGENT_BROWSER_EXECUTABLE_PATH=$(nix build nixpkgs#chromium --no-link --print-out-paths 2>/dev/null | head -1)/bin/chromium
  fi
  export AGENT_BROWSER_EXECUTABLE_PATH
fi

session="design-look-$$"
ab() { agent-browser --session "$session" "$@"; }
trap 'ab close >/dev/null 2>&1 || true' EXIT
here=$(cd "$(dirname "$0")" && pwd)

dir=${TMPDIR:-/tmp}/design-look
mkdir -p "$dir"
slug() { printf '%s' "$1" | sed -E 's#https?://##; s#[^A-Za-z0-9]+#-#g' | cut -c1-80; }

ab open "about:blank" >/dev/null
if [[ -n $mobile ]]; then ab set device "iPhone 16 Pro" >/dev/null; else ab set viewport 1440 900 >/dev/null; fi
[[ -n $dark ]] && ab set media dark >/dev/null

visit() {
  ab open "$1" >/dev/null || return 1
  ab wait "$wait" >/dev/null
  # Best-effort consent banner dismissal so it doesn't cover the content.
  # Prefers rejecting. `find` pierces shadow roots and fails instantly on a miss.
  local btn
  for btn in "Reject all" "Reject All" "Decline" "Necessary only" "Accept all" "Accept All" "Got it" "Accept"; do
    if ab find text "$btn" click >/dev/null 2>&1; then ab wait 600 >/dev/null; break; fi
  done
}

# Warn when a font stack the page uses can't render as intended on this
# machine: no family in it is a loaded web font or installed, so it falls to
# a generic, and that generic resolves to the wrong kind of face (e.g. serif
# drawn with a sans). Visual judgements about type are then not trustworthy.
fontcheck() {
  ab eval '(() => { const loaded = new Set([...document.fonts].filter(f => f.status === "loaded").map(f => f.family.replace(/["\x27]/g, "")));
    const stacks = [...new Set([...document.querySelectorAll("body *")].map(e => getComputedStyle(e).fontFamily))];
    return JSON.stringify({ loaded: [...loaded], stacks }); })()' 2>/dev/null \
  | python3 -I "$here/fontcheck.py" >&2 || true
}

if [[ $mode == sheet ]]; then
  sd=$(mktemp -d "$dir/sheet-XXXXXX")
  cells=""
  i=0
  for u in "${urls[@]}"; do
    i=$((i + 1))
    f="$sd/$(printf '%02d' $i).png"
    label=$(printf '%s' "$u" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/"/\&quot;/g')
    # A direct image URL (a gallery's CDN thumbnail) goes in as is.
    if [[ $u =~ \.(png|jpe?g|webp|gif|avif)(\?|$) ]]; then
      cells+="<figure><img src=\"$label\"><figcaption>$i · $label</figcaption></figure>"
    elif visit "$u" && ab screenshot "$f" >/dev/null 2>&1; then
      cells+="<figure><img src=\"file://$f\"><figcaption>$i · $label</figcaption></figure>"
    else
      echo "skipped (failed to load): $u" >&2
    fi
  done
  cols=3; [[ -n $mobile ]] && cols=5
  cat > "$sd/sheet.html" <<EOF
<!doctype html><meta charset="utf-8"><style>
body{margin:0;padding:16px;background:#2b2b2b;font:13px/1.3 sans-serif;color:#eee}
main{display:grid;grid-template-columns:repeat($cols,1fr);gap:16px}
figure{margin:0}img{width:100%;display:block;border-radius:6px;background:#fff}
figcaption{padding:6px 2px;word-break:break-all}
</style><main>$cells</main>
EOF
  ab set viewport 1800 1000 >/dev/null
  ab open "file://$sd/sheet.html" >/dev/null
  ab wait 2500 >/dev/null
  ab screenshot --full "$out" >/dev/null
  echo "$out"
  exit 0
fi

[[ -z $out ]] && out="$dir/$(slug "$url").png"
visit "$url"

case $mode in
  audit) fontcheck; ab eval "$(cat "$here/contrast-audit.js")" | sed 's/^"//; s/"$//; s/\\n/\n/g; s/\\"/"/g' ;;
  shot) fontcheck; ab screenshot $full "$out" >/dev/null; echo "$out" ;;
  text) ab get text body ;;
  both) fontcheck; ab screenshot $full "$out" >/dev/null; echo "$out"; echo "-----"; ab get text body ;;
  *) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
