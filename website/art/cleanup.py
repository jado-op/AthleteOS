#!/usr/bin/env python3
"""Remove the dark one-pixel seams a fake pixel grid leaves behind.

A pixel is a seam when its two neighbours on one axis agree with each other,
it is darker than both, and the same happens on the pixel above or below
(vertical seam) / left or right (horizontal seam). Lone details like stars
or highlights stay, because they are lighter or don't line up.
Run: python3 website/art/cleanup.py in.png out.png
"""
import sys

import numpy as np
from PIL import Image


def lum(a):
    return a @ np.array([0.30, 0.59, 0.11])


def clean(img, passes=2):
    a = img.astype(int)
    for _ in range(passes):
        L = lum(a)
        out = a.copy()
        h, w, _ = a.shape
        for axis in (1, 0):
            p = np.roll(a, 1, axis)
            n = np.roll(a, -1, axis)
            same = np.abs(p - n).sum(2) < 24
            darker = (L < lum(p) - 10) & (L < lum(n) - 10)
            seam = same & darker
            other = 0 if axis == 1 else 1
            run = seam & (np.roll(seam, 1, other) | np.roll(seam, -1, other))
            run[0, :] = run[-1, :] = run[:, 0] = run[:, -1] = False
            out[run] = ((p + n) // 2)[run]
        a = out
    return a.astype(np.uint8)


if __name__ == "__main__":
    im = np.asarray(Image.open(sys.argv[1]).convert("RGB"))
    Image.fromarray(clean(im)).save(sys.argv[2])
