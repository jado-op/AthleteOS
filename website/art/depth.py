# Depth maps for the world scenes (Depth Anything V2 small, ONNX, CPU).
# Setup once: python3 -m venv venv && venv/bin/pip install "onnxruntime<1.20" numpy pillow
#   model: huggingface.co/onnx-community/depth-anything-v2-small, onnx/model.onnx -> models/da2s.onnx
# Run from the folder holding sheet1..5.png (the generated 2x2 sheets) as gen/: venv/bin/python depth.py
import sys, glob, os, numpy as np, onnxruntime as ort
from PIL import Image
sess = ort.InferenceSession('models/da2s.onnx', providers=['CPUExecutionProvider'])
inp = sess.get_inputs()[0].name
sheets = {1: 'locker,weights,complex,office', 2: 'stands,trainer,hallway,storage', 3: 'court,rink,field,track',
          4: 'pool,tennis,gymnastics,dojo', 5: 'mountain,boathouse,diamond,outdoor'}
os.makedirs('gen/depth', exist_ok=True)
for k, names in sheets.items():
    rgb = np.asarray(Image.open(f'gen/sheet{k}.png').convert('RGB'))
    dark = rgb.sum(2) < 40
    def spans(m):
        out, s = [], None
        for i, d in enumerate(m):
            if not d and s is None: s = i
            if d and s is not None: out.append((s, i)); s = None
        if s is not None: out.append((s, len(m)))
        return [x for x in out if x[1] - x[0] > 50]
    xs, ys = spans(dark.mean(0) > 0.97), spans(dark.mean(1) > 0.97)
    cells = [(x0, y0, x1, y1) for (y0, y1) in ys for (x0, x1) in xs]
    for n, (x0, y0, x1, y1) in zip(names.split(','), cells):
        im = Image.fromarray(rgb[y0:y1, x0:x1]).resize((518, 350), Image.BICUBIC)
        a = (np.asarray(im, np.float32) / 255 - [0.485, 0.456, 0.406]) / [0.229, 0.224, 0.225]
        a = a.transpose(2, 0, 1)[None].astype(np.float32)
        d = sess.run(None, {inp: a})[0][0]
        d = (d - d.min()) / (d.max() - d.min() + 1e-6)
        dn = np.asarray(Image.fromarray((d * 65535).astype(np.uint16)).resize((252, 168), Image.BILINEAR), np.float32) / 65535
        np.save(f'gen/depth/{n}.npy', dn)
        Image.fromarray((dn * 255).astype(np.uint8)).resize((504, 336)).save(f'gen/depth/{n}.png')
        print(n, flush=True)
