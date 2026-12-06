#!/usr/bin/env python3
"""Turn a generated "pixel-art-looking" sheet into real pixel art.

Generated images only imitate a pixel grid (soft edges, uneven cell sizes,
thousands of colours). This snaps them onto an exact grid:
  1. one shared palette for the whole sheet (k-means, so every scene matches),
  2. every source pixel mapped to that palette,
  3. each target pixel = the colour most of its source block votes for
     (keeps hard edges and thin lines instead of averaging them to mud).

Run: python3 website/art/pixelize.py sheet.png OUTDIR --cols 252 --colours 64
Cells are found from the black gaps of a 2x2 sheet.
"""
import argparse
import os

import numpy as np
from PIL import Image


def find_cells(rgb):
    dark = rgb.sum(2) < 40
    def spans(mask_1d):
        out, start = [], None
        for i, d in enumerate(mask_1d):
            if not d and start is None:
                start = i
            if d and start is not None:
                out.append((start, i)); start = None
        if start is not None:
            out.append((start, len(mask_1d)))
        return [s for s in out if s[1] - s[0] > 50]
    xs = spans(dark.mean(0) > 0.97)
    ys = spans(dark.mean(1) > 0.97)
    return [(x0, y0, x1, y1) for (y0, y1) in ys for (x0, x1) in xs]


def kmeans_palette(pixels, k, iters=12, seed=1):
    rng = np.random.default_rng(seed)
    sample = pixels[rng.choice(len(pixels), min(60000, len(pixels)), replace=False)].astype(float)
    # k-means++ start
    cent = [sample[rng.integers(len(sample))]]
    for _ in range(k - 1):
        d = np.min([((sample - c) ** 2).sum(1) for c in cent], axis=0)
        cent.append(sample[rng.choice(len(sample), p=d / d.sum())])
    cent = np.array(cent)
    for _ in range(iters):
        lab = nearest(sample, cent)
        for i in range(k):
            m = lab == i
            if m.any():
                cent[i] = sample[m].mean(0)
    return cent


def nearest(px, pal):
    px = px.astype(float)
    best = np.zeros(len(px), int)
    bd = np.full(len(px), np.inf)
    w = np.array([0.30, 0.59, 0.11]) ** 0.5
    for i, c in enumerate(pal):
        d = (((px - c) * w) ** 2).sum(1)
        m = d < bd
        bd[m] = d[m]
        best[m] = i
    return best


def vote(labels, cols, rows, k):
    h, w = labels.shape
    out = np.zeros((rows, cols), int)
    xe = np.linspace(0, w, cols + 1)
    ye = np.linspace(0, h, rows + 1)
    for j in range(rows):
        ya, yb = int(round(ye[j])), max(int(round(ye[j + 1])), int(round(ye[j])) + 1)
        band = labels[ya:yb]
        for i in range(cols):
            xa, xb = int(round(xe[i])), max(int(round(xe[i + 1])), int(round(xe[i])) + 1)
            # centre-weighted vote: the inner part of a block counts double
            blk = band[:, xa:xb]
            cnt = np.bincount(blk.ravel(), minlength=k)
            inner = blk[blk.shape[0] // 4: blk.shape[0] - blk.shape[0] // 4 or None,
                        blk.shape[1] // 4: blk.shape[1] - blk.shape[1] // 4 or None]
            if inner.size:
                cnt = cnt + np.bincount(inner.ravel(), minlength=k)
            out[j, i] = cnt.argmax()
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("outdir")
    ap.add_argument("--cols", type=int, default=252)
    ap.add_argument("--colours", type=int, default=64)
    ap.add_argument("--names", default="a,b,c,d")
    a = ap.parse_args()
    os.makedirs(a.outdir, exist_ok=True)
    rgb = np.asarray(Image.open(a.sheet).convert("RGB"))
    cells = find_cells(rgb)
    allpx = np.concatenate([rgb[y0:y1, x0:x1].reshape(-1, 3) for x0, y0, x1, y1 in cells])
    pal = kmeans_palette(allpx, a.colours)
    np.save(os.path.join(a.outdir, "palette.npy"), pal)
    names = a.names.split(",")
    for n, (x0, y0, x1, y1) in zip(names, cells):
        c = rgb[y0:y1, x0:x1]
        rows = round(a.cols * (y1 - y0) / (x1 - x0))
        lab = nearest(c.reshape(-1, 3), pal).reshape(c.shape[:2])
        idx = vote(lab, a.cols, rows, len(pal))
        img = pal[idx].round().clip(0, 255).astype(np.uint8)
        Image.fromarray(img).save(os.path.join(a.outdir, f"{n}.png"))
        Image.fromarray(img).resize((a.cols * 4, rows * 4), Image.NEAREST).save(os.path.join(a.outdir, f"{n}-4x.png"))
        print(n, a.cols, rows)


if __name__ == "__main__":
    main()
