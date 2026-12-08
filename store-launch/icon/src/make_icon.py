#!/usr/bin/env python3
"""Generate the Carnet icon SVGs (passbook cover with an embossed "C").

Writes icon.svg (1024, full bleed, opaque), android-background.svg,
android-foreground.svg (mark only, transparent, inside the 66% safe zone)
and monochrome.svg (Android 13 themed icon layer).
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
MINT = "#E4EEE6"
SHADOW = "#082E22"


def rosette(cx, cy, r0, r1, n, lobes, color, op, sw):
    """Banknote-style guilloche rosette: n phase-shifted lobed rings."""
    out = []
    for k in range(n):
        ph = 2 * math.pi * k / n
        pts = []
        for i in range(721):
            t = 2 * math.pi * i / 720
            r = (r0 + r1) / 2 + (r1 - r0) / 2 * math.sin(lobes * t + ph)
            pts.append(f"{cx + r * math.cos(t):.1f},{cy + r * math.sin(t):.1f}")
        out.append(f'<polyline points="{" ".join(pts)}" fill="none" stroke="{color}" '
                   f'stroke-opacity="{op}" stroke-width="{sw}"/>')
    return "\n".join(out)


def arc_c(cx, cy, r, w, color, dx=0.0, dy=0.0):
    a0, a1 = math.radians(42), math.radians(318)
    x0, y0 = cx + dx + r * math.cos(a0), cy + dy + r * math.sin(a0)
    x1, y1 = cx + dx + r * math.cos(a1), cy + dy + r * math.sin(a1)
    return (f'<path d="M{x0:.1f},{y0:.1f} A{r:.1f},{r:.1f} 0 1 1 {x1:.1f},{y1:.1f}" '
            f'fill="none" stroke="{color}" stroke-width="{w:.1f}" stroke-linecap="butt"/>')


def ledger_lines(cx, cy, s, uid, op=0.30):
    """Faint passbook ruling inside the counter of the C (vanishes at small sizes)."""
    inner = s * 0.64 - s * 0.04
    lines = []
    for k in range(-3, 4):
        y = cy + k * inner * 0.27
        lines.append(f'<line x1="{cx - inner:.1f}" y1="{y:.1f}" x2="{cx + inner:.1f}" y2="{y:.1f}" '
                     f'stroke="{MINT}" stroke-opacity="{op}" stroke-width="{s * 0.018:.1f}"/>')
    return (f'<clipPath id="{uid}"><circle cx="{cx}" cy="{cy}" r="{inner:.1f}"/></clipPath>'
            f'<g clip-path="url(#{uid})">{"".join(lines)}</g>')


def mark(cx, cy, s, shadow=True, lines=True, uid="c"):
    """s = outer radius of the C."""
    w = s * 0.36
    r = s - w / 2
    g = []
    if lines:
        g.append(ledger_lines(cx, cy, s, uid))
    if shadow:
        g.append(arc_c(cx, cy, r, w, SHADOW, dx=s * 0.025, dy=s * 0.035))
    g.append(arc_c(cx, cy, r, w, MINT))
    return "\n".join(g)


BG = ('<defs><radialGradient id="g" cx="50%" cy="42%" r="70%"><stop offset="0" stop-color="#156147"/>'
      '<stop offset="1" stop-color="#0B3F2F"/></radialGradient></defs><rect width="{S}" height="{S}" fill="url(#g)"/>')


def svg(S, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" '
            f'viewBox="0 0 {S} {S}">{body}</svg>')


def main():
    S = 1024
    c = S / 2
    m = S * 0.075
    body = [BG.format(S=S),
            rosette(c, c, S * 0.33, S * 0.47, 10, 9, MINT, 0.10, S * 0.0022),
            f'<rect x="{m}" y="{m}" width="{S - 2 * m}" height="{S - 2 * m}" rx="{S * 0.05}" fill="none" '
            f'stroke="{MINT}" stroke-opacity="0.28" stroke-width="{S * 0.008}"/>',
            mark(c, c, S * 0.30)]
    (HERE / "icon.svg").write_text(svg(S, "\n".join(body)))

    S = 432
    c = S / 2
    (HERE / "android-background.svg").write_text(
        svg(S, BG.format(S=S) + rosette(c, c, S * 0.30, S * 0.47, 10, 9, MINT, 0.10, 1.1)))
    # Outer radius 0.26*432 = 112 px (+4 px shadow) < 132 px safe-zone radius (66 of 108 dp).
    (HERE / "android-foreground.svg").write_text(svg(S, mark(c, c, S * 0.26)))
    (HERE / "monochrome.svg").write_text(svg(S, mark(c, c, S * 0.26, shadow=False, lines=False)))
    print("icon SVGs written")


if __name__ == "__main__":
    main()
