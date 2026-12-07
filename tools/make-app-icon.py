#!/usr/bin/env python3
"""Write the app icon as an Icon Composer document (AppIcon.icon).

V9 (owner, 2026-12-07: "ein neues app logo im neuem design … echtes natives apple
liquid glass … apples system nutzen wie icon composer"). We don't draw glass
ourselves: the document holds only flat shapes and colours, and Apple's own
renderer (Xcode's actool, Icon Composer's ictool) turns them into Liquid Glass
for every appearance: default, dark, tinted and clear.

The mark stays the doubled ascending chevron ("levelling up"), spoken like a
Headline: the upper chevron full, the lower one dimmed. The ground is the V9
training card: lemon fading to a blush at the bottom (AuraTone.training). In dark
mode the ground is charcoal and the chevrons take the lemon spark.

    python3 tools/make-app-icon.py

Then `.github/workflows/app-icon.yml` renders it with ictool on a Mac, and
`website/make-icons.py` / `tools/icon-renders.py` take those renders for the
website, the in-app logo and the Watch.
"""

from __future__ import annotations

import json
import pathlib
import shutil

from PIL import Image, ImageDraw

repo = pathlib.Path(__file__).resolve().parent.parent
doc = repo / "app/StudentAthlete/Resources/AppIcon.icon"

CANVAS = 1024            # Icon Composer's design canvas, in points
SS = 4                   # draw large, downsample once
STROKE = 118             # bolder than the old 9/100 stroke: the glass needs body to catch the light
# The old mark's chevrons, scaled 1.3× about the centre so the mark fills the icon grid's inner circle.
_K = 1.3
UPPER = [(512 + (x - 512) * _K, 512 + (y - 512) * _K) for x, y in [(292, 484), (512, 331), (732, 484)]]
LOWER = [(512 + (x - 512) * _K, 512 + (y - 512) * _K) for x, y in [(292, 694), (512, 541), (732, 694)]]


def color(hex_rgb: str, alpha: float = 1.0) -> str:
    r, g, b = (int(hex_rgb[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return f"extended-srgb:{r:.5f},{g:.5f},{b:.5f},{alpha:.5f}"


def chevron(points) -> Image.Image:
    """One chevron as a white shape on a clear 1024 canvas (the layer's fill colours it)."""
    big = Image.new("L", (CANVAS * SS, CANVAS * SS), 0)
    d = ImageDraw.Draw(big)
    pts = [(x * SS, y * SS) for x, y in points]
    w = STROKE * SS
    d.line(pts, fill=255, width=w, joint="curve")
    r = w / 2
    for x, y in (pts[0], pts[-1]):       # round caps
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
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
    chevron(UPPER).save(doc / "Assets/chevron-upper.png", optimize=True)
    chevron(LOWER).save(doc / "Assets/chevron-lower.png", optimize=True)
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
        # front to back: the full upper chevron sits over the dimmed lower one
        "groups": [group("upper", "chevron-upper.png", 1.0), group("lower", "chevron-lower.png", 0.55)],
        "supported-platforms": {"circles": ["watchOS"], "squares": "shared"},
    }
    (doc / "icon.json").write_text(json.dumps(icon, indent=2) + "\n")
    print(f"wrote {doc.relative_to(repo)}")


if __name__ == "__main__":
    main()
