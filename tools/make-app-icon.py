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
winter = repo / "app/StudentAthlete/Resources/AppIconWinter.icon"   # the winter edition, an alternate icon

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


def group(name: str, image: str, opacity: float, light: str = CHARCOAL, dark: str = SPARK, glass: bool = True) -> dict:
    return {
        "name": name,
        "layers": [{
            "name": name,
            "image-name": image,
            "glass": glass,
            "fill-specializations": [
                {"value": {"solid": color(light)}},
                {"appearance": "dark", "value": {"solid": color(dark)}},
            ],
        }],
        "opacity": opacity,
        "lighting": "combined",
        "specular": True,
        "shadow": {"kind": "neutral", "opacity": 0.45},
        "translucency": {"enabled": True, "value": 0.35},
    }


BACKGROUND = [
    {"value": {
        "linear-gradient": [color("F5F18C"), color("EEDDE3")],
        "orientation": {"start": {"x": 0.5, "y": 0.0}, "stop": {"x": 0.5, "y": 1.0}},
    }},
    {"appearance": "dark", "value": {
        "linear-gradient": [color("2B2934"), color("121117")],
        "orientation": {"start": {"x": 0.5, "y": 0.0}, "stop": {"x": 0.5, "y": 1.0}},
    }},
]

# Winter (owner, 2026-12-07, "W5"): snow only on the outer peak, not symmetrical, on
# the same lemon ground; snowflakes are plain dots. The snow line, as (x, y) shares of
# the A's height from the apex, left to right: deeper on the left, shallow on the right.
SNOW = [(-0.62, 0.52), (-0.40, 0.40), (-0.34, 0.55), (-0.29, 0.42), (-0.22, 0.47), (-0.14, 0.34), (-0.05, 0.38),
        (0.04, 0.30), (0.12, 0.33), (0.20, 0.24), (0.27, 0.29), (0.33, 0.22), (0.62, 0.26)]
SNOW_WHITE = "FFFFFF"


def mask(points) -> Image.Image:
    big = Image.new("L", (CANVAS * SS, CANVAS * SS), 0)
    ImageDraw.Draw(big).polygon([(x * SS, y * SS) for x, y in points], fill=255)
    return big


def layer(big_mask: Image.Image) -> Image.Image:
    out = Image.new("RGBA", (CANVAS, CANVAS), (255, 255, 255, 0))
    out.putalpha(big_mask.resize((CANVAS, CANVAS), Image.LANCZOS))
    return out


def snow_cap() -> list[tuple[float, float]]:
    top = BASE - H
    line = [(512 + x * H, top + y * H) for x, y in SNOW]
    return [(512 - H, top - H * 0.2), (512 + H, top - H * 0.2)] + line[::-1]


def dots() -> Image.Image:
    """Tiny falling snow: white dots, spread out, never on the A."""
    import random
    rng = random.Random(7)
    keep_out = mask([(512 - H * RATIO - 40, BASE + 30), (512, BASE - H - 60), (512 + H * RATIO + 40, BASE + 30)])
    big = Image.new("L", (CANVAS * SS, CANVAS * SS), 0)
    d = ImageDraw.Draw(big)
    placed: list[tuple[float, float]] = []
    for _ in range(4000):
        if len(placed) >= 30:
            break
        x, y = rng.uniform(70, 954), rng.uniform(60, 900)
        if keep_out.getpixel((int(x * SS), int(y * SS))) or any((x - a) ** 2 + (y - b) ** 2 < 95 ** 2 for a, b in placed):
            continue
        placed.append((x, y))
        r = rng.uniform(6, 14) * SS
        d.ellipse([x * SS - r, y * SS - r, x * SS + r, y * SS + r], fill=255)
    return big


def write(doc_path: pathlib.Path, groups_and_images: list[tuple[dict, str, Image.Image]]) -> None:
    if doc_path.exists():
        shutil.rmtree(doc_path)
    (doc_path / "Assets").mkdir(parents=True)
    for _, name, img in groups_and_images:
        img.save(doc_path / "Assets" / name, optimize=True)
    icon = {
        "fill-specializations": BACKGROUND,
        "groups": [g for g, _, _ in groups_and_images],
        "supported-platforms": {"circles": ["watchOS"], "squares": "shared"},
    }
    (doc_path / "icon.json").write_text(json.dumps(icon, indent=2) + "\n")
    print(f"wrote {doc_path.relative_to(repo)}")


def main() -> None:
    outer = mask(chevron_points(512, BASE, H, WEIGHT))
    inner = mask(chevron_points(512, BASE, inner_height(), WEIGHT))
    # the two arrows of the A, both full: the logo draws them the same (front to back)
    write(doc, [
        (group("outer", "arrow-outer.png", 1.0), "arrow-outer.png", layer(outer)),
        (group("inner", "arrow-inner.png", 1.0), "arrow-inner.png", layer(inner)),
    ])
    from PIL import ImageChops
    cap = mask(snow_cap())
    snow = ImageChops.multiply(outer, cap)
    rock = ImageChops.subtract(outer, snow)
    write(winter, [
        (group("snow", "snow.png", 1.0, SNOW_WHITE, SNOW_WHITE), "snow.png", layer(snow)),
        (group("outer", "arrow-outer.png", 1.0), "arrow-outer.png", layer(rock)),
        (group("inner", "arrow-inner.png", 1.0), "arrow-inner.png", layer(inner)),
        (group("flakes", "flakes.png", 1.0, SNOW_WHITE, SNOW_WHITE, glass=False), "flakes.png", layer(dots())),
    ])


if __name__ == "__main__":
    main()
