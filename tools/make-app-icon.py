#!/usr/bin/env python3
"""Write the app icon as an Icon Composer document (AppIcon.icon).

V9 (owner, 2026-12-07: "ein neues app logo im neuem design … echtes natives apple
liquid glass … apples system nutzen wie icon composer"). We don't draw glass
ourselves: the document holds only flat shapes and colours, and Apple's own
renderer (Xcode's actool, Icon Composer's ictool) turns them into Liquid Glass
for every appearance: default, dark, tinted and clear.

The mark is the A of ATHLE (owner, 2026-12-07: "the letter A being the double arrow
thing where the lower arrow is smaller and is placed on the same bottom line"):
two chevrons standing on one baseline, the inner one the outer moved in by its
weight plus a gap, so every edge runs parallel. Geometry = the wordmark's
(`website/logo.py`): half-width 0.62 × height, weight 9 % of the height (a touch
more here, 10.5 %, so the glass has body), gap 12 %. The ground is the V9
training card: lemon fading to a blush at the bottom (AuraTone.training). In dark
mode the ground is charcoal and the chevrons take the lemon spark.

    python3 tools/make-app-icon.py

Then `.github/workflows/app-icon.yml` renders it with ictool on a Mac, and
`website/make-icons.py` / `tools/icon-renders.py` take those renders for the
website, the in-app logo and the Watch.
"""

from __future__ import annotations

import json
import math
import pathlib
import shutil

from PIL import Image, ImageDraw

repo = pathlib.Path(__file__).resolve().parent.parent
doc = repo / "app/StudentAthlete/Resources/AppIcon.icon"

CANVAS = 1024            # Icon Composer's design canvas, in points
SS = 4                   # draw large, downsample once
H = 500                  # the A's height on the canvas
RATIO = 0.62             # half-width / height
WEIGHT = 0.105 * H       # line weight, perpendicular to the edge
GAP = 0.12 * H           # between the two arrows, perpendicular too
BASE = 512 + H / 2 + 12  # a hair below centre: a triangle's weight sits low


def chevron_points(cx: float, base: float, height: float, w: float) -> list[tuple[float, float]]:
    """A filled chevron whose feet stand flat on `base` (same maths as website/logo.py)."""
    half = height * RATIO
    th = math.atan2(height, half)
    hx, dy = w / math.sin(th), w / math.cos(th)
    top = base - height
    return [(cx - half, base), (cx, top), (cx + half, base), (cx + half - hx, base), (cx, top + dy), (cx - half + hx, base)]


def inner_height() -> float:
    cos = math.cos(math.atan2(H, H * RATIO))
    return H - (WEIGHT + GAP) / cos


def color(hex_rgb: str, alpha: float = 1.0) -> str:
    r, g, b = (int(hex_rgb[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return f"extended-srgb:{r:.5f},{g:.5f},{b:.5f},{alpha:.5f}"


def shape(points) -> Image.Image:
    """One chevron as a white shape on a clear 1024 canvas (the layer's fill colours it)."""
    big = Image.new("L", (CANVAS * SS, CANVAS * SS), 0)
    ImageDraw.Draw(big).polygon([(x * SS, y * SS) for x, y in points], fill=255)
    alpha = big.resize((CANVAS, CANVAS), Image.LANCZOS)
    out = Image.new("RGBA", (CANVAS, CANVAS), (255, 255, 255, 0))
    out.putalpha(alpha)
    return out


CHARCOAL = "1C1B22"
SPARK = "F2EC6B"


def group(name: str, image: str, opacity: float) -> dict:
    return {
        "name": name,
        "layers": [{
            "name": name,
            "image-name": image,
            "glass": True,
            "fill-specializations": [
                {"value": {"solid": color(CHARCOAL)}},
                {"appearance": "dark", "value": {"solid": color(SPARK)}},
            ],
        }],
        "opacity": opacity,
        "lighting": "combined",
        "specular": True,
        "shadow": {"kind": "neutral", "opacity": 0.45},
        "translucency": {"enabled": True, "value": 0.35},
    }


def main() -> None:
    if doc.exists():
        shutil.rmtree(doc)
    (doc / "Assets").mkdir(parents=True)
    shape(chevron_points(512, BASE, H, WEIGHT)).save(doc / "Assets/arrow-outer.png", optimize=True)
    shape(chevron_points(512, BASE, inner_height(), WEIGHT)).save(doc / "Assets/arrow-inner.png", optimize=True)
    icon = {
        "fill-specializations": [
            {"value": {
                "linear-gradient": [color("F5F18C"), color("EEDDE3")],
                "orientation": {"start": {"x": 0.5, "y": 0.0}, "stop": {"x": 0.5, "y": 1.0}},
            }},
            {"appearance": "dark", "value": {
                "linear-gradient": [color("2B2934"), color("121117")],
                "orientation": {"start": {"x": 0.5, "y": 0.0}, "stop": {"x": 0.5, "y": 1.0}},
            }},
        ],
        # the two arrows of the A, both full: the logo draws them the same
        "groups": [group("outer", "arrow-outer.png", 1.0), group("inner", "arrow-inner.png", 1.0)],
        "supported-platforms": {"circles": ["watchOS"], "squares": "shared"},
    }
    (doc / "icon.json").write_text(json.dumps(icon, indent=2) + "\n")
    print(f"wrote {doc.relative_to(repo)}")


if __name__ == "__main__":
    main()
