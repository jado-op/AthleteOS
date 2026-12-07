#!/usr/bin/env python3
"""Put Apple's renders of the app icon where a picture of it is needed.

The icon itself is an Icon Composer document (tools/make-app-icon.py); Xcode
renders it in the app. Everything that needs a *picture* of it (the in-app logo,
the website's logo, favicons and social preview) takes ictool's renders from the
`app-icon` workflow, never a redrawing:

    gh run download <run> -n app-icon-renders -D /tmp/renders
    python3 tools/icon-renders.py /tmp/renders
    python3 website/make-icons.py
"""

import json
import pathlib
import sys

from PIL import Image

repo = pathlib.Path(__file__).resolve().parent.parent
renders = pathlib.Path(sys.argv[1])

default = Image.open(renders / "ios-Default.png").convert("RGBA")
dark = Image.open(renders / "ios-Dark.png").convert("RGBA")

# In-app logo (onboarding, age gate): the default and dark renditions, and the winter edition
# (Dec–Feb, `AppLogo` in the app). 512 px is plenty for a 64 pt picture at 3x.
assets = repo / "app/StudentAthlete/Resources/Assets.xcassets"
for name, light, darkfile in (("Logo", "ios-Default.png", "ios-Dark.png"),
                              ("LogoWinter", "winter-ios-Default.png", "winter-ios-Dark.png")):
    folder = assets / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("*.png"):
        old.unlink()
    for file, src in (("logo.png", light), ("logo-dark.png", darkfile)):
        Image.open(renders / src).convert("RGBA").resize((512, 512), Image.LANCZOS).save(folder / file, optimize=True)
    (folder / "Contents.json").write_text(json.dumps({"images": [
        {"filename": "logo.png", "idiom": "universal", "scale": "1x"},
        {"appearances": [{"appearance": "luminosity", "value": "dark"}],
         "filename": "logo-dark.png", "idiom": "universal", "scale": "1x"},
    ], "info": {"author": "xcode", "version": 1}}, indent=2) + "\n")

# Website: the full-size renders the icon script works from, light and dark.
web = repo / "website/art/icon"  # full-size renders, not published; make-icons.py makes the small ones
web.mkdir(parents=True, exist_ok=True)
default.save(web / "app-icon-1024.png", optimize=True)
dark.save(web / "app-icon-dark-1024.png", optimize=True)
print("ok")
