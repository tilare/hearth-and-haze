import glob,sys,os
from PIL import Image
# tells generated frames (g_*) from real ones by the square that jumps between two places every real frame
for f in sorted(glob.glob('g_*_*.png')):
    m=Image.open(f).convert('RGB'); k=[sum(1 for a in range(6,54,6) for b in range(6,54,6) if min(m.getpixel((x+a,18+b)))>245)/64 for x in (700,1000)]
    k2=[sum(1 for a in range(6,54,6) for b in range(6,54,6) if min(m.getpixel((x+a,18+b)))>245)/64 for x in (933,1333)]
    print(f[2:-4], 'real' if max(k+k2)>.95 else 'MADE', [round(v,2) for v in k+k2])
