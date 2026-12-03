#!/usr/bin/env python3
"""Generate the app icon procedurally.

§9 forbids stock or commissioned art: every image in this project is produced by
code in this repo. This draws the mark — a doubled ascending chevron, read as
"levelling up" — and writes the flattened 1024x1024 RGB PNG that the iOS and watchOS app icons
and the in-app logo point at.

App Store icons must have no alpha channel, so the output is RGB and never RGBA.
The mark is inset far enough to survive watchOS's circular mask.

    python3 tools/generate-app-icon.py
"""

from __future__ import annotations

import pathlib

from PIL import Image, ImageDraw

SIZE = 1024
SUPERSAMPLE = 4  # draw large, downsample once — cheap antialiasing without a lib

# V8 (DesignV8.swift): the icon is the app's training aura card — the ember
# gradient (AuraTone.training base, top-leading to bottom-trailing) with its
# aura glowing behind the mark. The mark speaks like a Headline: the upper
# chevron white, the lower one dimmed white.
CARD = [(110, 20, 4), (217, 72, 15), (249, 115, 22)]  # 0x6E1404, 0xD9480F, 0xF97316
AURA = [  # (radius fraction, rgb, opacity) — AuraTone.training's aura stops
    (0.00, (255, 180, 92), 0.85),
    (0.50, (255, 122, 26), 0.35),
    (1.00, (255, 122, 26), 0.0),
]
CHEVRON_UPPER = (255, 255, 255)
CHEVRON_LOWER_OPACITY = 0.55


def _card_gradient(size: int) -> Image.Image:
    """CARD's three stops along the top-left → bottom-right diagonal."""
    n = 64
    small = Image.new("RGB", (n, n))
    px = small.load()
    for y in range(n):
        for x in range(n):
            t = (x + y) / (2 * n - 2)
            (a, b, k) = (CARD[0], CARD[1], t / 0.55) if t < 0.55 else (CARD[1], CARD[2], (t - 0.55) / 0.45)
            px[x, y] = tuple(round(p + (q - p) * k) for p, q in zip(a, b))
    return small.resize((size, size), Image.BICUBIC)


def _vertical_gradient(size: int, top: tuple[int, int, int],
                       bottom: tuple[int, int, int]) -> Image.Image:
    base = Image.new("RGB", (1, size))
    pixels = base.load()
    for y in range(size):
        t = y / (size - 1)
        pixels[0, y] = tuple(round(a + (b - a) * t) for a, b in zip(top, bottom))
    return base.resize((size, size), Image.NEAREST)


def _aura(img: Image.Image, cx: float, cy: float, radius: float) -> Image.Image:
    """A soft radial glow (AuraBackground) composited onto the backdrop."""
    s = img.size[0]
    small = 256
    glow = Image.new("RGB", (small, small))
    alpha = Image.new("L", (small, small))
    gp, ap = glow.load(), alpha.load()
    sx, sy, sr = cx / s * small, cy / s * small, radius / s * small
    for y in range(small):
        for x in range(small):
            t = min(1.0, ((x - sx) ** 2 + (y - sy) ** 2) ** 0.5 / sr)
            for (t0, c0, a0), (t1, c1, a1) in zip(AURA, AURA[1:]):
                if t <= t1:
                    k = (t - t0) / (t1 - t0) if t1 > t0 else 0
                    gp[x, y] = tuple(round(a + (b - a) * k) for a, b in zip(c0, c1))
                    ap[x, y] = round(255 * (a0 + (a1 - a0) * k))
                    break
    glow = glow.resize((s, s), Image.BICUBIC)
    alpha = alpha.resize((s, s), Image.BICUBIC)
    return Image.composite(glow, img, alpha)


def _chevron(draw: ImageDraw.ImageDraw, cx: float, cy: float,
             half_width: float, rise: float, stroke: float,
             colour: tuple[int, int, int]) -> None:
    """One ascending chevron, apex up, drawn as a round-jointed polyline."""
    draw.line(
        [(cx - half_width, cy + rise), (cx, cy), (cx + half_width, cy + rise)],
        fill=colour, width=round(stroke), joint="curve",
    )
    # Round the two open ends; ImageDraw.line leaves them square.
    for x in (cx - half_width, cx + half_width):
        r = stroke / 2
        draw.ellipse([x - r, cy + rise - r, x + r, cy + rise + r], fill=colour)


def build() -> Image.Image:
    s = SIZE * SUPERSAMPLE
    img = _card_gradient(s)
    img = _aura(img, s / 2, s * 0.66, s * 0.5)
    draw = ImageDraw.Draw(img)

    half_width = s * 0.215
    rise = s * 0.150
    stroke = s * 0.088

    # Offsets place the mark's ink centre on the canvas centre, not its apex:
    # the drawn extent runs from (upper - stroke/2) to (lower + rise + stroke/2).
    _chevron(draw, s / 2, s * 0.323, half_width, rise, stroke, CHEVRON_UPPER)
    lower = img.copy()
    _chevron(ImageDraw.Draw(lower), s / 2, s * 0.528, half_width, rise, stroke, CHEVRON_UPPER)
    img = Image.blend(img, lower, CHEVRON_LOWER_OPACITY)

    return img.resize((SIZE, SIZE), Image.LANCZOS).convert("RGB")


def main() -> None:
    repo = pathlib.Path(__file__).resolve().parent.parent
    icon = build()
    targets = [
        repo / "app/StudentAthlete/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png",
        repo / "app/StudentAthleteWatch/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png",
        # The in-app logo (age gate, onboarding) is the same mark.
        repo / "app/StudentAthlete/Resources/Assets.xcassets/Logo.imageset/logo-1024.png",
    ]
    for path in targets:
        path.parent.mkdir(parents=True, exist_ok=True)
        icon.save(path, "PNG", optimize=True)
        print(f"wrote {path.relative_to(repo)} ({path.stat().st_size} bytes)")

    assert icon.mode == "RGB", "App Store icons must not carry an alpha channel"


if __name__ == "__main__":
    main()
