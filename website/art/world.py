#!/usr/bin/env python3
"""Make the website's world assets from the cleaned scenes and their depth maps.

In:  <gen>/s*/<name>-c.png   (pixelize.py + cleanup.py, 252 x 167/168)
     <gen>/depth/<name>.npy  (depth estimate, 252 x 168, 1 = near)
Out: src/assets/world/<id>.png    the scene, 252 x 168, real pixels
     src/assets/world/<id>-d.png  its depth, 8-bit grey (white = near), slightly smoothed
Run: python3 website/art/world.py /root/athleteos-wip/gen
"""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

# source name -> scene id on the site
IDS = {
    'locker': 'locker', 'weights': 'weights', 'complex': 'campus', 'office': 'office',
    'stands': 'stands', 'trainer': 'trainer', 'hallway': 'hallway', 'storage': 'storage',
    'court': 'court', 'rink': 'rink', 'field': 'field', 'track': 'track',
    'pool': 'pool', 'tennis': 'tennis', 'gymnastics': 'gymnastics', 'dojo': 'dojo',
    'mountain': 'mountain', 'boathouse': 'water', 'diamond': 'diamond', 'outdoor': 'outdoors',
}
W, H = 252, 168

gen = sys.argv[1]
out = os.path.join(os.path.dirname(__file__), '..', 'src', 'assets', 'world')
os.makedirs(out, exist_ok=True)
for src, sid in IDS.items():
    path = glob.glob(os.path.join(gen, 's*', f'{src}-c.png'))[0]
    im = np.asarray(Image.open(path).convert('RGB'))
    if im.shape[0] < H:
        im = np.vstack([im, np.repeat(im[-1:], H - im.shape[0], 0)])
    Image.fromarray(im[:H, :W]).save(os.path.join(out, f'{sid}.png'), optimize=True)
    d = np.load(os.path.join(gen, 'depth', f'{src}.npy'))
    d = (d - d.min()) / (d.max() - d.min() + 1e-6)
    dimg = Image.fromarray((d * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))
    dimg.save(os.path.join(out, f'{sid}-d.png'), optimize=True)
    print(sid)
