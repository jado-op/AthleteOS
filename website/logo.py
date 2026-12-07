#!/usr/bin/env python3
"""The ATHLE wordmark and its A, as outlines (owner, 2026-12-07; idea 1, A at 9 %).

    python3 website/logo.py        (needs fontTools)

The A is two chevrons on one baseline: the inner one is the outer moved in by its
weight plus a gap, so every edge runs parallel. "THLE" is Michroma (SIL OFL,
website/art/fonts/), set wide (+0.08 em). Everything is drawn as paths, so the
logo looks the same where the font isn't loaded. Writes:

    src/assets/logo/athle.svg        the wordmark (fill: currentColor)
    src/assets/logo/athle-mark.svg   the A alone   (fill: currentColor)

tools/make-app-icon.py draws the same A (a touch heavier) for the app icon.
"""
import math
import pathlib

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

here = pathlib.Path(__file__).resolve().parent
out = here / "src/assets/logo"
out.mkdir(parents=True, exist_ok=True)

RATIO, WEIGHT, GAP = 0.62, 0.09, 0.12   # of the cap height
TRACK = 0.08                            # letter spacing, em
A_GAP = 0.06                            # space after the A, of the cap height


def chevron(cx, base, height, w):
    half = height * RATIO
    th = math.atan2(height, half)
    hx, dy = w / math.sin(th), w / math.cos(th)
    top = base - height
    pts = [(cx - half, base), (cx, top), (cx + half, base), (cx + half - hx, base), (cx, top + dy), (cx - half + hx, base)]
    return "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + " Z"


def mark(H, x0=0.0):
    """The A with its feet on y = H, apex at y = 0, left edge at x0. Returns (path, width)."""
    half = H * RATIO
    cos = math.cos(math.atan2(H, half))
    w = WEIGHT * H
    inner = H - (w + GAP * H) / cos
    cx = x0 + half
    return chevron(cx, H, H, w) + " " + chevron(cx, H, inner, w), 2 * half


font = TTFont(here / "art/fonts/Michroma-Regular.ttf")
upm = font["head"].unitsPerEm
cap = font["OS/2"].sCapHeight
glyphs = font.getGlyphSet()
cmap = font.getBestCmap()

H = 100.0                    # cap height in the SVG's units
k = H / cap                  # font units → SVG units
a_path, a_w = mark(H)
x = a_w + A_GAP * H
letters = []
for i, ch in enumerate("THLE"):
    name = cmap[ord(ch)]
    pen = SVGPathPen(glyphs)
    # flip y: font baseline at y = H, cap height at y = 0
    glyphs[name].draw(TransformPen(pen, (k, 0, 0, -k, x, H)))
    letters.append(pen.getCommands())
    x += glyphs[name].width * k + (TRACK * upm * k if i < 3 else 0)
# the last letter's right side bearing isn't part of the logo
last = font["glyf"][cmap[ord("E")]]
right = x - (glyphs[cmap[ord("E")]].width - last.xMax) * k
W = right

def svg(paths, width, label):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width:.2f} {H:.0f}" role="img" aria-label="{label}">'
            f'<path fill="currentColor" d="{" ".join(paths)}"/></svg>\n')

(out / "athle.svg").write_text(svg([a_path] + letters, W, "ATHLE"))
(out / "athle-mark.svg").write_text(svg([a_path], a_w, "ATHLE"))
print(f"athle.svg {W:.1f}×{H:.0f}, athle-mark.svg {a_w:.1f}×{H:.0f}")
