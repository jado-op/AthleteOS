#!/usr/bin/env python3
"""Website videos from the real app.

    gh run download <run-id> -n app-videos -D /tmp/videos      (app-videos workflow)
    python3 website/videos.py /tmp/videos

Each flow in the artifact is a raw simulator recording (<name>.mov), the time the
recording started (<name>.recstart) and when the taps started and ended
(<name>.json, written by WebsiteVideoUITests). This cuts the launch off, scales
to the site's phone width and writes src/assets/screens/<name>.mp4 (H.264, no
sound, fast start) plus <name>.poster.webp, its first frame. phoneShot() shows a
video wherever one exists, and the still otherwise.
"""
import json
import pathlib
import subprocess
import sys

src = pathlib.Path(sys.argv[1])
out = pathlib.Path(__file__).resolve().parent / "src/assets/screens"
WIDTH = 660

for mov in sorted(src.glob("*.mov")):
    name = mov.stem
    times = src / f"{name}.json"
    rec = src / f"{name}.recstart"
    if not times.exists() or not rec.exists():
        print(f"skip {name}: no times")
        continue
    t = json.loads(times.read_text())
    rec_start = float(rec.read_text().strip())
    begin = max(0.0, t["start"] - rec_start - 0.2)
    length = t["end"] - t["start"] + 0.4
    if length < 2:
        print(f"skip {name}: only {length:.1f} s")
        continue
    mp4 = out / f"{name}.mp4"
    subprocess.run([
        "ffmpeg", "-loglevel", "error", "-y", "-ss", f"{begin:.2f}", "-i", str(mov), "-t", f"{length:.2f}",
        "-an", "-vf", f"fps=30,scale={WIDTH}:-2:flags=lanczos", "-c:v", "libx264", "-profile:v", "high",
        "-pix_fmt", "yuv420p", "-crf", "25", "-preset", "slow", "-movflags", "+faststart", str(mp4),
    ], check=True)
    subprocess.run([
        "ffmpeg", "-loglevel", "error", "-y", "-i", str(mp4), "-frames:v", "1", "-c:v", "libwebp",
        "-quality", "84", str(out / f"{name}.poster.webp"),
    ], check=True)
    print(f"{name}.mp4  {length:.1f} s  {mp4.stat().st_size // 1024} KB")
