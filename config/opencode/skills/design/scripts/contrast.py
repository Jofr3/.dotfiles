#!/usr/bin/env python3
"""WCAG 2.2 contrast checker for colour pairs.

    contrast.py FG BG [FG BG ...] [--large] [--ui]

Colours: #rgb, #rrggbb, #rrggbbaa, rgb()/rgba(), hsl()/hsla(), oklch().
A translucent FG is composited over BG; a translucent BG over white.

Thresholds (AA): normal text 4.5, large text (>=24px or >=18.66px bold) 3.0,
UI components / focus rings / meaningful graphics (--ui, SC 1.4.11) 3.0.
AAA text: 7.0 normal, 4.5 large. Exit code 1 if any pair fails AA.
"""
import math
import re
import sys


def parse(s):
    s = s.strip().lower()
    if s.startswith("#"):
        h = s[1:]
        if len(h) in (3, 4):
            h = "".join(c * 2 for c in h)
        if len(h) not in (6, 8):
            raise ValueError(s)
        r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
        a = int(h[6:8], 16) / 255 if len(h) == 8 else 1.0
        return r, g, b, a
    m = re.fullmatch(r"(rgba?|hsla?|oklch)\((.*)\)", s)
    if not m:
        raise ValueError(f"unsupported colour: {s}")
    fn, body = m.groups()
    parts = [p for p in re.split(r"[\s,/]+", body.strip()) if p]

    def num(p, scale=1.0):
        return float(p[:-1]) / 100 * scale if p.endswith("%") else float(p)

    alpha = num(parts[3]) if len(parts) > 3 else 1.0
    if fn.startswith("rgb"):
        r, g, b = (num(p, 255) / 255 for p in parts[:3])
        return r, g, b, alpha
    if fn.startswith("hsl"):
        h = float(parts[0].replace("deg", "")) % 360
        sat, lig = num(parts[1]), num(parts[2])
        if not parts[1].endswith("%"):
            sat, lig = sat / 100, lig / 100
        c = (1 - abs(2 * lig - 1)) * sat
        x = c * (1 - abs((h / 60) % 2 - 1))
        mm = lig - c / 2
        r, g, b = [(c, x, 0), (x, c, 0), (0, c, x), (0, x, c), (x, 0, c), (c, 0, x)][int(h // 60) % 6]
        return r + mm, g + mm, b + mm, alpha
    # oklch(L C H): L as 0-1 or %, H in degrees
    L = num(parts[0]) if parts[0].endswith("%") else float(parts[0])
    C = float(parts[1][:-1]) / 100 * 0.4 if parts[1].endswith("%") else float(parts[1])
    H = math.radians(float(parts[2].replace("deg", ""))) if parts[2] != "none" else 0.0
    a_, b_ = C * math.cos(H), C * math.sin(H)
    l = (L + 0.3963377774 * a_ + 0.2158037573 * b_) ** 3
    m_ = (L - 0.1055613458 * a_ - 0.0638541728 * b_) ** 3
    s_ = (L - 0.0894841775 * a_ - 1.2914855480 * b_) ** 3
    lin = (
        4.0767416621 * l - 3.3077115913 * m_ + 0.2309699292 * s_,
        -1.2684380046 * l + 2.6097574011 * m_ - 0.3413193965 * s_,
        -0.0041960863 * l - 0.7034186147 * m_ + 1.7076147010 * s_,
    )

    def enc(v):
        v = min(max(v, 0.0), 1.0)
        return 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055

    r, g, b = (enc(v) for v in lin)
    return r, g, b, alpha


def over(top, bottom):
    r, g, b, a = top
    return tuple(a * t + (1 - a) * u for t, u in zip((r, g, b), bottom[:3])) + (1.0,)


def lum(c):
    def ch(v):
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

    r, g, b = (ch(v) for v in c[:3])
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(fg, bg):
    bg = over(bg, (1, 1, 1, 1)) if bg[3] < 1 else bg
    fg = over(fg, bg) if fg[3] < 1 else fg
    a, b = sorted((lum(fg), lum(bg)), reverse=True)
    return (a + 0.05) / (b + 0.05)


def main(argv):
    large = "--large" in argv
    ui = "--ui" in argv
    cols = [a for a in argv if not a.startswith("--")]
    if not cols or len(cols) % 2:
        print(__doc__.strip())
        return 2
    need = 3.0 if (large or ui) else 4.5
    kind = "ui" if ui else ("large text" if large else "text")
    failed = False
    for fg, bg in zip(cols[::2], cols[1::2]):
        r = ratio(parse(fg), parse(bg))
        ok = r >= need
        failed |= not ok
        aaa = "" if ui else ("  AAA" if r >= (4.5 if large else 7.0) else "")
        print(f"{'PASS' if ok else 'FAIL'}  {r:5.2f}:1  {fg} on {bg}  ({kind}, AA needs {need}){aaa}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
