# Website icons and the social preview, made from the app icon (tools/generate-app-icon.py).
import pathlib
from PIL import Image, ImageDraw, ImageFont, ImageFilter
root = pathlib.Path(__file__).resolve().parent
icon = Image.open(root.parent / "app/StudentAthlete/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png").convert("RGBA")
out = root / "src/assets"
def rounded(img, size, radius_ratio=0.2237):
    im = img.resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size * 4 - 1, size * 4 - 1], radius=int(size * 4 * radius_ratio), fill=255)
    im.putalpha(mask.resize((size, size), Image.LANCZOS))
    return im
icon.convert("RGB").resize((180, 180), Image.LANCZOS).save(out / "apple-touch-icon.png", optimize=True)  # iOS rounds it itself
for s in (192, 512):
    rounded(icon, s).save(out / f"icon-{s}.png", optimize=True)
rounded(icon, 32).save(out / "favicon-32.png", optimize=True)
rounded(icon, 256).save(root / "src/favicon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64)])

# Social preview 1200x630 — V8: a black canvas, one ember aura, the big
# sentence with its key words white and the rest dimmed.
W, H = 1200, 630
glow = Image.new("RGB", (W, H), (3, 3, 4))
d = ImageDraw.Draw(glow)
d.ellipse([760, 260, 1400, 900], fill=(150, 52, 10))
d.ellipse([880, 380, 1260, 760], fill=(230, 110, 30))
og = glow.filter(ImageFilter.GaussianBlur(140))
og.paste(rounded(icon, 120), (90, 90), rounded(icon, 120))


def font(names, size):
    for name in names:
        for path in (f"/usr/share/fonts/opentype/inter/{name}.otf", f"/usr/share/fonts/truetype/dejavu/{name}.ttf"):
            if pathlib.Path(path).exists():
                return ImageFont.truetype(path, size)
    return ImageFont.load_default()


semi = ["Inter-SemiBold", "DejaVuSans-Bold"]
reg = ["Inter-Regular", "DejaVuSans"]
d = ImageDraw.Draw(og)
d.text((236, 118), "AthleteOS", font=font(semi, 50), fill=(255, 255, 255))
d.text((90, 290), "Train around", font=font(semi, 92), fill=(255, 255, 255))
d.text((90, 394), "your real life.", font=font(semi, 92), fill=(122, 122, 126))
d.text((90, 540), "For student athletes 13+  ·  athleteos.lejacob.dev", font=font(reg, 26), fill=(160, 160, 166))
og.save(out / "og.png", optimize=True)
print("ok")
