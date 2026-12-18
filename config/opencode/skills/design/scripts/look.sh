#!/usr/bin/env bash
# Render a page in headless Chromium and save a screenshot and/or its text.
# Use for JS-only or bot-protected sites (Material 3, Dribbble, Refero, Mobbin)
# and for any gallery where the images are the point.
#
#   look.sh shot <url> [out.png] [--full] [--mobile] [--dark] [--wait ms]
#   look.sh text <url> [--wait ms]
#   look.sh both <url> [out.png] [--full] [--mobile] [--dark] [--wait ms]
#   look.sh audit <url> [--mobile] [--dark] [--wait ms]   contrast + font check
#
# Prints the screenshot path. View it with the read tool.
set -euo pipefail

mode=${1:-}; url=${2:-}
[[ -z $mode || -z $url ]] && { sed -n '2,11p' "$0"; exit 2; }
shift 2

out=""; full=""; mobile=""; dark=""; wait=3500
while (($#)); do
  case $1 in
    --full) full="--full" ;;
    --mobile) mobile=1 ;;
    --dark) dark=1 ;;
    --wait) wait=$2; shift ;;
    *) out=$1 ;;
  esac
  shift
done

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

dir=${TMPDIR:-/tmp}/design-look
mkdir -p "$dir"
[[ -z $out ]] && out="$dir/$(printf '%s' "$url" | sed -E 's#https?://##; s#[^A-Za-z0-9]+#-#g' | cut -c1-80).png"

ab open "about:blank" >/dev/null
if [[ -n $mobile ]]; then ab set device "iPhone 16 Pro" >/dev/null; else ab set viewport 1440 900 >/dev/null; fi
[[ -n $dark ]] && ab set media dark >/dev/null
ab open "$url" >/dev/null
ab wait "$wait" >/dev/null

# Best-effort consent banner dismissal so it doesn't cover the content.
# Prefers rejecting. `find` pierces shadow roots and fails instantly on a miss.
for label in "Reject all" "Reject All" "Decline" "Necessary only" "Accept all" "Accept All" "Got it" "Accept"; do
  if ab find text "$label" click >/dev/null 2>&1; then ab wait 600 >/dev/null; break; fi
done

here=$(cd "$(dirname "$0")" && pwd)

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

case $mode in
  audit) fontcheck; ab eval "$(cat "$here/contrast-audit.js")" | sed 's/^"//; s/"$//; s/\\n/\n/g; s/\\"/"/g' ;;
  shot) fontcheck; ab screenshot $full "$out" >/dev/null; echo "$out" ;;
  text) ab get text body ;;
  both) fontcheck; ab screenshot $full "$out" >/dev/null; echo "$out"; echo "-----"; ab get text body ;;
  *) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
