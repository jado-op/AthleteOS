# Website icons and the social preview, from Apple's own render of the app icon
# (the Icon Composer document, rendered by ictool: tools/icon-renders.py). No redrawing.
import pathlib

from PIL import Image, ImageDraw, ImageFilter, ImageFont

root = pathlib.Path(__file__).resolve().parent
src = root / "art/icon"
logo = root / "src/assets/icon"
logo.mkdir(parents=True, exist_ok=True)
icon = Image.open(src / "app-icon-1024.png").convert("RGBA")
dark = Image.open(src / "app-icon-dark-1024.png").convert("RGBA")
out = root / "src/assets"


def fit(img, size):
    return img.resize((size, size), Image.LANCZOS)


# The header and footer logo, light and dark (2x for sharp screens).
fit(icon, 64).save(logo / "logo-64.png", optimize=True)
fit(dark, 64).save(logo / "logo-dark-64.png", optimize=True)
# iOS home screen: a full square, iOS rounds it itself — the render's own ground under its corners.
touch = Image.new("RGB", (1024, 1024), icon.getpixel((512, 40))[:3])
touch.paste(icon, (0, 0), icon)
touch.resize((180, 180), Image.LANCZOS).save(out / "apple-touch-icon.png", optimize=True)
for s in (192, 512):
    fit(icon, s).save(out / f"icon-{s}.png", optimize=True)
fit(icon, 32).save(out / "favicon-32.png", optimize=True)
fit(icon, 256).save(root / "src/favicon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64)])

# Social preview 1200x630 — V9: the light mist, the big sentence in two tones, the icon.
W, H = 1200, 630
og = Image.new("RGB", (W, H), (236, 235, 241))
bloom = Image.new("RGB", (W, H), (236, 235, 241))
d = ImageDraw.Draw(bloom)
d.ellipse([300, -420, 1300, 300], fill=(255, 255, 255))
d.ellipse([-300, 380, 500, 1000], fill=(216, 208, 240))
d.ellipse([860, 260, 1500, 900], fill=(243, 239, 190))
og = bloom.filter(ImageFilter.GaussianBlur(120))
big = fit(icon, 300)
og.paste(big, (820, 165), big)


_inter = None


def inter_ttf():
    """The site's own Inter (variable woff2) as a TTF PIL can read, when fontTools is around."""
    global _inter
    if _inter is None:
        _inter = ""
        try:
            from fontTools.ttLib import TTFont
            import tempfile
            f = TTFont(root / "src/assets/fonts/inter-var.woff2")
            f.flavor = None
            tmp = pathlib.Path(tempfile.gettempdir()) / "aos-inter-var.ttf"
            f.save(tmp)
            _inter = str(tmp)
        except Exception:  # no fontTools/brotli: fall back to the system fonts below
            pass
    return _inter


def font(names, size):
    if inter_ttf():
        f = ImageFont.truetype(inter_ttf(), size)
        try:
            f.set_variation_by_axes([500 if "Medium" in names[0] else 400])
        except Exception:
            pass
        return f
    for name in names:
        for path in (f"/usr/share/fonts/opentype/inter/{name}.otf", f"/usr/share/fonts/truetype/dejavu/{name}.ttf"):
            if pathlib.Path(path).exists():
                return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def wordmark(draw, x, top, cap, fill):
    """ATHLE as in website/logo.py: the double-arrow A, then THLE in Michroma (+0.08 em)."""
    import math
    ratio, weight, gap = 0.62, 0.09, 0.12
    base, half = top + cap, cap * 0.62
    def chev(h):
        th = math.atan2(h, h * ratio)
        w = weight * cap
        hx, dy = w / math.sin(th), w / math.cos(th)
        hh = h * ratio
        cx = x + half
        return [(cx - hh, base), (cx, base - h), (cx + hh, base), (cx + hh - hx, base), (cx, base - h + dy), (cx - hh + hx, base)]
    inner = cap - (weight * cap + gap * cap) / math.cos(math.atan2(cap, half))
    draw.polygon(chev(cap), fill=fill)
    draw.polygon(chev(inner), fill=fill)
    mich = ImageFont.truetype(str(root / "art/fonts/Michroma-Regular.ttf"), round(cap / 0.75))
    pos = x + 2 * half + 0.06 * cap
    for ch in "THLE":
        draw.text((pos, base), ch, font=mich, fill=fill, anchor="ls")
        pos += mich.getlength(ch) + 0.08 * mich.size


reg = ["Inter-Regular", "DejaVuSans"]
med = ["Inter-Medium", "DejaVuSans"]
d = ImageDraw.Draw(og)
wordmark(d, 90, 104, 36, (26, 24, 32))
d.text((86, 250), "Train around", font=font(reg, 88), fill=(26, 24, 32))
d.text((86, 350), "your real life.", font=font(reg, 88), fill=(136, 134, 144))
d.text((90, 520), "For student athletes 13+  ·  athle.lejacob.dev", font=font(reg, 26), fill=(98, 96, 106))
og.save(out / "og.png", optimize=True)
print("ok")
