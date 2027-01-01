# differ.py out.jpg <view ...>: pictures of dev/perf124.gd side by side, cropped to where they differ most, and how much in numbers
import sys, os
from PIL import Image, ImageChops, ImageStat
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'isolated')); V = sys.argv[2:]; W, H, B = 800, 450, 40
out = Image.new('RGB', (W*2, H*len(V)))
def differ(p, q):
    r, g, b = ImageChops.difference(p, q).split(); return ImageChops.lighter(ImageChops.lighter(r, g), b)
share = lambda d: sum(d.histogram()[25:]) * 100 / (d.width*d.height)
for i, v in enumerate(V):
    a, n, b = (Image.open('v_%s_%s.png' % (v, k)).convert('RGB') for k in ('before', 'before2', 'after'))
    d, own = differ(a, b), differ(a, n); e = ImageChops.subtract(d, own); s = e.resize((a.width//B, a.height//B), Image.BOX).load(); nx, ny = W//B, H//B
    best = max((sum(s[x+p, y+q] for p in range(nx) for q in range(ny)), x*B, y*B) for x in range(a.width//B-nx) for y in range(a.height//B-ny))
    print('%-8s mean change %.3f (by itself %.3f), pixels over 24: %.3f%% (by itself %.3f%%)' % (v, ImageStat.Stat(d).mean[0], ImageStat.Stat(own).mean[0], share(d), share(own)), best[1:])
    for j, p in enumerate((a, b)): out.paste(p.crop((best[1], best[2], best[1]+W, best[2]+H)), (j*W, i*H))
out.save(sys.argv[1], quality=92)
