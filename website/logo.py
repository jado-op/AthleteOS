#!/usr/bin/env python3
"""The ATHLE wordmark and its A, as outlines (owner, 2026-12-07; idea 1, A at 9 %).

    python3 website/logo.py        (needs fontTools)

The A is two chevrons on one baseline: the inner one is the outer moved in by its
weight plus a gap, so every edge runs parallel. "THLE" is Michroma (SIL OFL,
website/art/fonts/), set wide (+0.08 em). Everything is drawn as paths, so the
logo looks the same where the font isn't loaded. Writes:

    src/assets/logo/athle.svg        the wordmark (fill: currentColor)
    src/assets/logo/athle-mark.svg   the A alone   (fill: currentColor)
    src/assets/logo/athle-winter.svg       winter edition on light: dark A, white snow, a fine dark outline
    src/assets/logo/athle-winter-web.svg   winter edition inlined on the site (text colour, ids per use)
    src/assets/logo/athle-winter-dark.svg  winter edition on dark: white A, white snow, a fine dark outline

Winter (owner, 2026-12-07, "W5"): snow only on the outer peak, not symmetrical, always
white; the outline keeps the snow readable on both grounds.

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

# ---- winter: white snow on the outer peak (same snow line as tools/make-app-icon.py)
SNOW = [(-0.62, 0.52), (-0.40, 0.40), (-0.34, 0.55), (-0.29, 0.42), (-0.22, 0.47), (-0.14, 0.34), (-0.05, 0.38),
        (0.04, 0.30), (0.12, 0.33), (0.20, 0.24), (0.27, 0.29), (0.33, 0.22), (0.62, 0.26)]
half = H * RATIO
outer_path = chevron(half, H, H, WEIGHT * H)
cap = [(half - H, -H * 0.2), (half + H, -H * 0.2)] + [(half + x * H, y * H) for x, y in SNOW][::-1]
cap_path = "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in cap) + " Z"
EDGE = 0.028 * H


def winter_svg(ink, edge):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-EDGE:.2f} {-EDGE:.2f} {W + 2 * EDGE:.2f} {H + 2 * EDGE:.2f}" role="img" aria-label="ATHLE">'
            f'<defs><clipPath id="peak"><path d="{outer_path}"/></clipPath>'
            f'<clipPath id="cap"><path d="{cap_path}"/></clipPath></defs>'
            f'<path fill="{ink}" d="{" ".join([a_path] + letters)}"/>'
            # the outline: the snow shape (outer arrow ∩ cap) stroked, then filled white on top
            f'<g clip-path="url(#cap)"><path d="{outer_path}" fill="none" stroke="{edge}" stroke-width="{2 * EDGE:.2f}" stroke-linejoin="round"/></g>'
            f'<g clip-path="url(#peak)"><path d="{cap_path}" fill="none" stroke="{edge}" stroke-width="{2 * EDGE:.2f}" stroke-linejoin="round"/></g>'
            f'<g clip-path="url(#peak)"><path d="{cap_path}" fill="#ffffff" transform=""/></g>'
            f'</svg>\n')


def winter_web():
    """Inline winter wordmark for the website: same box as athle.svg, ink = currentColor, outline = --wm-edge, ids get a suffix."""
    edge = 'style="stroke:var(--wm-edge,currentColor)"'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W:.2f} {H:.2f}" overflow="visible">'
            f'<defs><clipPath id="peak-ID"><path d="{outer_path}"/></clipPath>'
            f'<clipPath id="cap-ID"><path d="{cap_path}"/></clipPath></defs>'
            f'<path fill="currentColor" d="{" ".join([a_path] + letters)}"/>'
            f'<g clip-path="url(#cap-ID)"><path d="{outer_path}" fill="none" {edge} stroke-width="{2 * EDGE:.2f}" stroke-linejoin="round"/></g>'
            f'<g clip-path="url(#peak-ID)"><path d="{cap_path}" fill="none" {edge} stroke-width="{2 * EDGE:.2f}" stroke-linejoin="round"/></g>'
            f'<g clip-path="url(#peak-ID)"><path d="{cap_path}" fill="#ffffff"/></g>'
            f'</svg>\n')


(out / "athle-winter-web.svg").write_text(winter_web())
(out / "athle.svg").write_text(svg([a_path] + letters, W, "ATHLE"))
(out / "athle-mark.svg").write_text(svg([a_path], a_w, "ATHLE"))
(out / "athle-winter.svg").write_text(winter_svg("#1a1820", "#1a1820"))
(out / "athle-winter-dark.svg").write_text(winter_svg("#ffffff", "#16151b"))
print(f"athle.svg {W:.1f}×{H:.0f}, athle-mark.svg {a_w:.1f}×{H:.0f}")
