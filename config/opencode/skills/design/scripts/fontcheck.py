"""Reads {"loaded": [...], "stacks": [...]} (as printed by agent-browser eval)
on stdin and warns about font stacks that will not render as intended here."""
import json
import re
import subprocess
import sys

GENERIC = {"serif", "sans-serif", "monospace", "system-ui", "cursive", "fantasy", "emoji", "math",
           "ui-serif", "ui-sans-serif", "ui-monospace", "ui-rounded", "-apple-system", "blinkmacsystemfont"}


def fc(args):
    try:
        return subprocess.run(["fc-list", *args], capture_output=True, text=True, timeout=10).stdout
    except Exception:
        return ""


def match(generic):
    try:
        return subprocess.run(["fc-match", "-f", "%{family[0]}", generic], capture_output=True, text=True, timeout=10).stdout
    except Exception:
        return "?"


raw = sys.stdin.read().strip()
data = json.loads(raw)
if isinstance(data, str):  # agent-browser prints the returned string JSON-encoded
    data = json.loads(data)
loaded = {f.lower() for f in data["loaded"]}
installed = {f.strip().lower() for line in fc([":", "family"]).splitlines() for f in line.split(",")}

warnings = []
for stack in data["stacks"]:
    fams = [f.strip().strip("\"'") for f in stack.split(",") if f.strip()]
    named = [f for f in fams if f.lower() not in GENERIC]
    if any(f.lower() in loaded or f.lower() in installed for f in named):
        continue
    generic = next((f.lower() for f in fams if f.lower() in GENERIC), "serif")
    got = match("sans-serif" if generic in ("system-ui", "ui-sans-serif", "-apple-system", "blinkmacsystemfont") else generic.replace("ui-", ""))
    wrong = (
        (generic in ("serif", "ui-serif") and (re.search(r"sans", got, re.I) or not re.search(r"serif|roman|times|georgia|garamond|baskerville|palatino|book", got, re.I)))
        or (generic in ("monospace", "ui-monospace") and not re.search(r"mono|code|courier|consol", got, re.I))
    )
    if named:
        warnings.append(f"{'WRONG FACE' if wrong else 'fallback'}: {stack}  ->  none installed, renders as '{got}' ({generic})")

if warnings:
    print("FONT CHECK: some font stacks do not render as designed on this machine:")
    print("\n".join("  " + w for w in warnings))
    if any(w.startswith("WRONG") for w in warnings):
        print("  Type judgements on these elements are not trustworthy. Install fonts or say the type is unverified.")
