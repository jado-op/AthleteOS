#!/usr/bin/env python3
"""Website screenshots from the real app.

    gh api repos/<owner>/<repo>/actions/artifacts/<id>/zip > shots.zip   (screenshots workflow)
    unzip shots.zip -d /tmp/shots
    python3 website/screens.py /tmp/shots

Takes the iPhone screens the site shows from the `screenshots` workflow's
artifact (demo data, V8 look) and writes them as WebP to src/assets/screens/.
Run it again after a UI change so the site never shows an old app.
"""
import pathlib
import sys

from PIL import Image

shots = pathlib.Path(sys.argv[1])
out = pathlib.Path(__file__).resolve().parent / "src/assets/screens"
out.mkdir(parents=True, exist_ok=True)

# site name -> screenshot in the artifact
SCREENS = {
    "home": "iPhone*-today.png",
    "workout": "iPhone*-workout.png",
    "twin": "iPhone*-academy.png",
    "campus": "iPhone*-campus.png",
    "calendar": "iPhone*-progress.png",
    "checkin": "all/iPhone*-home-checkIn.png",
    "reflection": "all/iPhone*-home-reflection.png",
    "schedule": "all/iPhone*-home-schedule.png",
    "safety": "all/iPhone*-home-safety.png",
    "live": "all/iPhone*-workout-live.png",
    "gym": "all/iPhone*-workout-gym.png",
    "week": "all/iPhone*-academy-week.png",
    "know": "all/iPhone*-academy-know.png",
    "health": "all/iPhone*-academy-health.png",
    "coach": "all/iPhone*-me-coach.png",
    "parent": "all/iPhone*-me-parent.png",
}


def one(pattern: str) -> pathlib.Path:
    found = sorted(shots.glob(pattern))
    if not found:
        sys.exit(f"missing {pattern} in {shots}")
    return found[0]


for name, pattern in SCREENS.items():
    im = Image.open(one(pattern)).convert("RGB")
    width = 660
    im = im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)
    im.save(out / f"{name}.webp", "WEBP", quality=84, method=6)
    print(f"{name}.webp  {im.width}x{im.height}")
