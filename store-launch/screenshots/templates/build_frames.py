#!/usr/bin/env python3
"""Generate one HTML template per store screenshot frame.

Output: templates/frames/<device>-<lang>-<nn>.html
Each page is exactly the store pixel size at deviceScaleFactor 1 and is
rendered to PNG by render.sh (headless Brave via the DevTools protocol).

Paths inside the pages are absolute from the repository root, so serve the
repository root (not this folder) with:  python3 -m http.server 8812
"""
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
FRAMES = HERE / "frames"
FRAMES.mkdir(exist_ok=True)

GREEN = "#0F4D3A"
PAPER = "#E4EEE6"
INK = "#1A2420"
VIOLET = "#5B3A8C"
RED = "#B3261E"

# Source captures (../source/) are the app's own review captures from
# .impeccable/review: phones 390x844 pt at 2x (780x1688), tablet 834x1194 pt at 2x (1668x2388).
PHONE_RATIO = 780 / 1688
TABLET_RATIO = 1668 / 2388

DEVICES = {
    "ios-6.9": dict(W=1320, H=2868, band=760, pad=100, label=38, h=112, s=50, gap=70, bottom=56,
                    bezel=22, r_out=112, r_in=90, stamp=40, ratio=PHONE_RATIO, set="frames"),
    "android-phone": dict(W=1080, H=2160, band=580, pad=76, label=30, h=88, s=40, gap=52, bottom=44,
                          bezel=16, r_out=70, r_in=54, stamp=32, ratio=PHONE_RATIO, set="frames"),
    "ipad-13": dict(W=2064, H=2752, band=800, pad=140, label=44, h=120, s=54, gap=64, bottom=64,
                    bezel=28, r_out=72, r_in=46, stamp=46, ratio=TABLET_RATIO, set="ipad"),
}

LABEL = {"en": "CARNET", "ro": "CARNET"}


def guilloche(color, opacity, w=640, h=96, lines=7, amp=10, stroke=1.2):
    """A seamless tile of interleaved sine strands, like passbook security paper."""
    paths = []
    for i in range(lines):
        y0 = (i + 0.5) * h / lines
        phase = i * math.pi / 3
        pts = []
        for x in range(0, w + 1, 8):
            y = y0 + amp * math.sin(2 * math.pi * x / (w / 2) + phase) \
                + amp * 0.35 * math.sin(2 * math.pi * x / (w / 5))
            pts.append(f"{x},{y:.2f}")
        paths.append(f'<polyline points="{" ".join(pts)}" fill="none" '
                     f'stroke="{color}" stroke-opacity="{opacity}" stroke-width="{stroke}"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
            f'viewBox="0 0 {w} {h}">{"".join(paths)}</svg>')


(HERE / "guilloche-paper.svg").write_text(guilloche("#0F4D3A", 0.10))
(HERE / "guilloche-green.svg").write_text(guilloche("#E4EEE6", 0.06, stroke=1.6))

CSS = """
@font-face { font-family: Archivo; src: url(/assets/fonts/Archivo.ttf); font-weight: 100 900; font-stretch: 62%% 125%%; }
@font-face { font-family: JBM; src: url(/assets/fonts/JetBrainsMono.ttf); font-weight: 100 800; }
* { margin: 0; padding: 0; box-sizing: border-box; }
html, body { width: %(W)dpx; height: %(H)dpx; overflow: hidden; }
body { background: %(GREEN)s url(/store-launch/screenshots/templates/guilloche-green.svg); position: relative;
       font-family: Archivo, sans-serif; -webkit-font-smoothing: antialiased; }
.band { position: absolute; left: 0; top: 0; width: 100%%; height: %(band)dpx;
        background: %(PAPER)s url(/store-launch/screenshots/templates/guilloche-paper.svg);
        border-bottom: %(rule)dpx solid %(GREEN)s; padding: %(padTop)dpx %(pad)dpx 0; }
.band::after { content: ""; position: absolute; left: %(pad)dpx; right: %(pad)dpx; bottom: %(rule2)dpx;
        border-bottom: %(rule3)dpx solid %(GREEN)s; }
.label { font-family: JBM; font-weight: 600; font-size: %(label)dpx; letter-spacing: .14em; color: %(GREEN)s;
         display: flex; align-items: center; gap: 24px; height: %(stampH)dpx; }
.stamp { position: absolute; right: %(pad)dpx; top: %(stampTop)dpx; font-family: Archivo; font-weight: 800;
         font-size: %(stamp)dpx; letter-spacing: .16em; padding: .28em .6em .24em .76em; border: %(stampB)dpx solid currentColor;
         border-radius: .3em; transform: rotate(-7deg); opacity: .92; }
h1 { margin-top: %(hTop)dpx; font-weight: 820; font-size: %(h)dpx; line-height: 1.02; letter-spacing: -.025em;
     color: %(INK)s; font-stretch: 100%%; max-width: %(hMax)dpx; text-wrap: balance; }
p { margin-top: %(sTop)dpx; font-weight: 500; font-size: %(s)dpx; line-height: 1.28; color: #33443D; max-width: %(sMax)dpx; text-wrap: pretty; }
.phone { position: absolute; left: %(phoneX)dpx; top: %(phoneY)dpx; width: %(phoneW)dpx; height: %(phoneH)dpx;
         background: %(INK)s; border-radius: %(r_out)dpx; padding: %(bezel)dpx;
         box-shadow: 0 %(sh1)dpx %(sh2)dpx rgba(0,0,0,.38), 0 0 0 2px rgba(228,238,230,.16); }
.phone img { display: block; width: %(scrW)dpx; height: %(scrH)dpx; border-radius: %(r_in)dpx; }
"""


def page(device, lang, fr):
    d = DEVICES[device]
    W, H = d["W"], d["H"]
    phone_y = d["band"] + d["gap"]
    phone_h = H - phone_y - d["bottom"]
    scr_h = phone_h - 2 * d["bezel"]
    scr_w = round(scr_h * d["ratio"])
    phone_w = scr_w + 2 * d["bezel"]
    k = W / 1320
    vals = dict(d, GREEN=GREEN, PAPER=PAPER, INK=INK,
                rule=round(10 * k), rule2=round(16 * k), rule3=round(3 * k) or 2,
                padTop=round(92 * k), stampH=round(80 * k), stampTop=round(84 * k),
                stampB=max(3, round(6 * k)), hTop=round(40 * k), sTop=round(30 * k),
                hMax=W - 2 * d["pad"], sMax=W - 2 * d["pad"] - round(60 * k),
                phoneX=(W - phone_w) // 2, phoneY=phone_y, phoneW=phone_w, phoneH=phone_h,
                scrW=scr_w, scrH=scr_h, sh1=round(40 * k), sh2=round(90 * k))
    css = CSS % vals
    color = VIOLET if fr["stampColor"] == "violet" else RED
    txt = fr[lang]
    src = f"/store-launch/screenshots/source/{fr['screen']}-{lang}.png"
    return f"""<!doctype html><html lang="{lang}"><head><meta charset="utf-8">
<title>{device} {lang} {fr['id']}</title><style>{css}</style></head><body>
<section class="band">
  <div class="label">{LABEL[lang]}</div>
  <div class="stamp" style="color:{color}">{fr['stamp']}</div>
  <h1>{txt['h']}</h1>
  <p>{txt['s']}</p>
</section>
<div class="phone"><img src="{src}" alt=""></div>
</body></html>
"""


def main():
    copy = json.loads((HERE / "copy.json").read_text())
    n = 0
    for device in DEVICES:
        for lang in ("en", "ro"):
            for fr in copy[DEVICES[device]["set"]]:
                if lang not in fr.get("langs", ["en", "ro"]):
                    continue
                (FRAMES / f"{device}-{lang}-{fr['id']}.html").write_text(page(device, lang, fr))
                n += 1
    print(f"wrote {n} frame templates to {FRAMES}")


if __name__ == "__main__":
    main()
