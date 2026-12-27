# Trims the photographs of pics69.gd, paints what is no object (stars, portal, bubble, ward, mirror, notes around the melodies),
# and writes grimoire/pictures/<id>.png: at most 640 across, sides in multiples of 4, a little air around for the shadow.
import os, re, math, random, glob
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageEnhance
os.chdir(os.path.dirname(os.path.abspath(__file__))); RAW = 'isolated/pics69/'; OUT = '../grimoire/pictures/'; os.makedirs(OUT, exist_ok=True); S = 640; PAD = 20
def raw(n): im = Image.open(RAW+n+'.png').convert('RGBA'); return im.crop(im.getbbox())
def fit(im, w, h=None): im = im.copy(); im.thumbnail((w, h or w), Image.LANCZOS) if max(im.size) > w or h and im.height > h else None; k = min(w/im.width, (h or w)/im.height); return im.resize((round(im.width*k), round(im.height*k)), Image.LANCZOS) if abs(k-1) > .01 else im
def save(n, im):
    im = im.crop(im.getbbox()); im = fit(im, S-2*PAD); w, h = [-(-(x+2*PAD)//4)*4 for x in im.size]; o = Image.new('RGBA', (w, h)); o.alpha_composite(im, ((w-im.width)//2, h-PAD-im.height))
    # clear points take the color of their neighbors, or the edges show dark when the picture gets smaller
    a = o.getchannel('A'); f = o.convert('RGB'); m = a.point(lambda v: 255 if v > 200 else 0); acc = Image.new('RGB', o.size); g = f.copy()
    for r in (3, 9, 24): b = Image.composite(f, Image.new('RGB', o.size), m).filter(ImageFilter.GaussianBlur(r)); mm = m.filter(ImageFilter.GaussianBlur(r)); px = [tuple(min(255, int(c*255/max(q, 1))) for c in p) if q > 2 else None for p, q in zip(b.getdata(), mm.getdata())]; g.putdata([p if v > 200 else (q or p) for p, q, v in zip(g.getdata(), px, a.getdata())])
    g.putalpha(a); g.save(OUT+n+'.png', optimize=True)
def patch(seed, w=600, h=600, top='26305e', low='5a4378'):
    # a window of night with an uneven edge
    random.seed(seed); K = 2; W, H = w*K, h*K; ph = [random.uniform(0, 6.3) for _ in range(6)]; pts = []
    for i in range(240): a = i/240*2*math.pi; sq = (abs(math.cos(a))**3.2+abs(math.sin(a))**3.2)**(-1/3.2); r = .455*sq*(1+.016*math.sin(a*3+ph[0])+.012*math.sin(a*7+ph[1])+.008*math.sin(a*17+ph[2])+.005*math.sin(a*41+ph[3])); pts.append((W*(.5+r*math.cos(a)), H*(.5+r*math.sin(a))))
    m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(pts, fill=255); m = m.filter(ImageFilter.GaussianBlur(3)); c = [tuple(int(x[i:i+2], 16) for i in (0, 2, 4)) for x in (top, low)]; g = Image.new('RGB', (1, 64)); g.putdata([tuple(int(c[0][k]*(1-t/63)+c[1][k]*t/63) for k in range(3)) for t in range(64)]); g = g.resize((W, H), Image.BICUBIC)
    n = Image.effect_noise((W//40, H//40), 70).resize((W, H), Image.BICUBIC); g = Image.blend(g, Image.composite(ImageEnhance.Brightness(g).enhance(1.35), ImageEnhance.Brightness(g).enhance(.72), n), .75); rim = ImageChops.subtract(m, m.filter(ImageFilter.GaussianBlur(26)).point(lambda v: min(255, int(v*1.25)))); g = Image.composite(Image.new('RGB', (W, H), (24, 22, 50)), g, rim.point(lambda v: int(v*.8)))
    for _ in range(60): x, y, r = random.uniform(.1, .9)*W, random.uniform(.1, .9)*H, random.choice([1.5, 2, 2, 3])*K*.7; ImageDraw.Draw(g).ellipse((x-r, y-r, x+r, y+r), fill=(178, 176, 206))
    o = g.convert('RGBA'); o.putalpha(m); return o, K
def star(im, x, y, r, col=(255, 236, 184)):
    glow = Image.new('L', im.size); d = ImageDraw.Draw(glow); d.ellipse((x-r*1.6, y-r*1.6, x+r*1.6, y+r*1.6), fill=120); light(im, glow.filter(ImageFilter.GaussianBlur(r*.9)), col); p = []
    for i in range(8): a = i*math.pi/4-math.pi/2; q = r*(1.35 if i % 2 == 0 else .42); p.append((x+math.cos(a)*q, y+math.sin(a)*q))
    ImageDraw.Draw(im).polygon(p, fill=col+(255,))
def light(im, mask, col): a = im.getchannel('A'); im.paste(Image.composite(Image.new('RGBA', im.size, col+(255,)), im, mask), (0, 0)); im.putalpha(a)
def numbers(s, key): m = re.search(key+r' = (?:Array\[PackedVector2Array\]\()?\[?(.*)', s); return m[1]
def constellation(n):
    s = open(f'../stars/constellations/{n}.tres', encoding='utf8').read(); vec = lambda t: [(float(a), float(b)) for a, b in zip(*[iter(re.findall(r'-?\d+\.?\d*(?:e-?\d+)?', t))]*2)]
    P = vec(re.search(r'^stars = PackedVector2Array\(([^)]*)\)', s, re.M)[1]); Z = [float(x) for x in re.search(r'^sizes = PackedFloat32Array\(([^)]*)\)', s, re.M)[1].split(',')]; L = [int(x) for x in re.search(r'^links = PackedInt32Array\(([^)]*)\)', s, re.M)[1].split(',')]; K = [vec(q) for q in re.findall(r'PackedVector2Array\(([^)]*)\)', re.search(r'^strokes = (.*)', s, re.M)[1])]; warm = re.search(r'^warm_star = (\d+)', s, re.M)
    allp = P+[q for k in K for q in k]; x0, x1, y0, y1 = min(p[0] for p in allp), max(p[0] for p in allp), min(p[1] for p in allp), max(p[1] for p in allp); im, k = patch(n); W = im.width; z = W*.68/max(x1-x0, y1-y0); T = lambda p: (W/2+(p[0]-(x0+x1)/2)*z, W/2-(p[1]-(y0+y1)/2)*z)
    ink = Image.new('L', im.size); d = ImageDraw.Draw(ink)
    for q in K: q = smooth([T(p) for p in q]); d.line(q, fill=150, width=7, joint='curve')
    light(im, ink.filter(ImageFilter.GaussianBlur(1.5)), (170, 164, 226)); ink = Image.new('L', im.size); d = ImageDraw.Draw(ink)
    for a, b in zip(L[::2], L[1::2]): d.line([T(P[a]), T(P[b])], fill=235, width=6)
    light(im, ink.filter(ImageFilter.GaussianBlur(1)), (255, 222, 150))
    for i, p in enumerate(P): star(im, *T(p), 25*Z[i], (255, 150, 104) if warm and i == int(warm[1]) else (255, 240, 196))
    return im
def smooth(p):
    if len(p) < 3: return p
    q = [p[0]]+p+[p[-1]]; o = []
    for i in range(1, len(q)-2):
        a, b, c, d = q[i-1:i+3]
        for t in [j/8 for j in range(8)]: o.append(tuple(.5*(2*b[k]+(c[k]-a[k])*t+(2*a[k]-5*b[k]+4*c[k]-d[k])*t*t+(3*b[k]-a[k]-3*c[k]+d[k])*t**3) for k in (0, 1)))
    return o+[p[-1]]
def own():
    im, k = patch('own', top='2b2c62', low='634a72'); W = im.width; P = [(.24, .62), (.36, .34), (.55, .52), (.70, .27), (.77, .68)]; ink = Image.new('L', im.size); d = ImageDraw.Draw(ink)
    for a, b in zip(P, P[1:]):
        for j in range(12): t, u = (j+.15)/12, (j+.75)/12; d.line([tuple(W*(a[c]*(1-t)+b[c]*t) for c in (0, 1)), tuple(W*(a[c]*(1-u)+b[c]*u) for c in (0, 1))], fill=240, width=7)
    light(im, ink, (255, 222, 150))
    for i, p in enumerate(P): star(im, W*p[0], W*p[1], [26, 20, 30, 22, 26][i])
    return im
def falling():
    im, k = patch('fall', top='1f2a58', low='3f5a86'); W = im.width; random.seed(4)
    for x, y, l, w in [(.30, .66, .40, 13), (.62, .50, .30, 9), (.50, .83, .27, 8), (.22, .38, .20, 6), (.79, .76, .22, 6), (.80, .33, .16, 5)]:
        m = Image.new('L', im.size); d = ImageDraw.Draw(m)
        for j in range(60): t = j/59; r = w*(1-t)**.8; c = (W*(x+l*t*.72), W*(y-l*t*.72)); d.ellipse((c[0]-r, c[1]-r, c[0]+r, c[1]+r), fill=int(245*(1-t)**1.3))
        light(im, m.filter(ImageFilter.GaussianBlur(2)), (214, 232, 255)); star(im, W*x, W*y, w*2.1, (240, 248, 255))
    return im
def fireworks():
    im, k = patch('fire', top='1c1f4a', low='54356a'); W = im.width; random.seed(9)
    for x, y, R, n, col in [(.37, .36, .21, 26, (255, 176, 92)), (.68, .28, .13, 20, (134, 226, 214)), (.66, .56, .17, 24, (238, 140, 190))]:
        m = Image.new('L', im.size); d = ImageDraw.Draw(m)
        for i in range(n):
            for rr in (1, .62):
                a = i*2*math.pi/n+random.uniform(-.08, .08); p = [(W*(x+math.cos(a)*R*rr*t), W*(y+math.sin(a)*R*rr*t+.045*t*t)) for t in [j/14 for j in range(3, 15)]]
                for j, (u, v) in enumerate(zip(p, p[1:])): d.line([u, v], fill=70+15*j, width=3+j//3)
                e = p[-1]; d.ellipse((e[0]-6, e[1]-6, e[0]+6, e[1]+6), fill=255)
        light(im, m.filter(ImageFilter.GaussianBlur(14)), col); light(im, m, tuple(min(255, c+30) for c in col))
    a = im.getchannel('A'); d = ImageDraw.Draw(im); base = W*.86          # roofs of the village
    for i, x in enumerate([.10, .21, .33, .44, .57, .69, .80]): w, h = W*.075, W*(.05+.025*(i*7 % 3)); X = W*x+w*.6; d.rectangle((X-w*.75, base-h, X+w*.75, W), fill=(38, 28, 54, 255)); d.polygon([(X-w, base-h), (X, base-h-w*1.0), (X+w, base-h)], fill=(52, 32, 56, 255)); d.rectangle((X-9, base-h*.55-10, X+9, base-h*.55+12), fill=(255, 196, 104, 255))
    im.putalpha(a); return im
def film(size, seed=1, k=1.0):
    # soap: soft bands of color
    w, h = size; px = []; o = Image.new('RGB', (w//4+1, h//4+1)); random.seed(seed); f = [random.uniform(0, 6) for _ in range(4)]
    for y in range(o.height):
        for x in range(o.width): u, v = x/o.width, y/o.height; t = 5*u+7*v+1.2*math.sin(5*v+f[0])+1.4*math.sin(6*u+f[1]+3*v); px.append(tuple(int(190+60*math.sin(t+c)) for c in (0, 2.1, 4.2)))
    o.putdata(px); return o.resize((w, h), Image.BICUBIC)
def bubble():
    tub = fit(raw('tub_plain'), 1000); W = 1060; o = Image.new('RGBA', (W, 1100)); y0 = 1100-tub.height-10; o.alpha_composite(tub, (30, y0)); cx, cy, r = 30+tub.width*.53, y0+tub.height*.10, tub.width*.44; m = Image.new('L', o.size); ImageDraw.Draw(m).ellipse((cx-r, cy-r, cx+r, cy+r), fill=255)
    cut = Image.new('L', o.size, 255); ImageDraw.Draw(cut).rectangle((0, y0+tub.height*.33, W, 1100), fill=0); m = ImageChops.multiply(m, cut); inner = m.filter(ImageFilter.GaussianBlur(60)); a = ImageChops.add(ImageChops.subtract(m, inner.point(lambda v: int(v*.92))).point(lambda v: int(v*.9)), m.point(lambda v: v*70//255)); a = ImageChops.multiply(a, m.filter(ImageFilter.GaussianBlur(2))); f = film(o.size, 3).convert('RGBA'); f.putalpha(a); o.alpha_composite(f)
    g = Image.new('L', o.size); d = ImageDraw.Draw(g); d.arc((cx-r*.82, cy-r*.82, cx+r*.82, cy+r*.82), 200, 245, fill=230, width=26); d.arc((cx-r*.84, cy-r*.84, cx+r*.84, cy+r*.84), 318, 332, fill=170, width=16); q = Image.new('RGBA', o.size, (255, 255, 255, 0)); q.putalpha(g.filter(ImageFilter.GaussianBlur(6))); o.alpha_composite(q); return o
def portal():
    W = 1000; o = Image.new('RGBA', (W, W)); random.seed(5); ph = [random.uniform(0, 6) for _ in range(5)]; edge = lambda k, n: [(W*(.5+k*(1+.03*math.sin(3*a+ph[0])+.025*math.sin(5*a+ph[1])+.012*math.sin(11*a+ph[2]+n))*math.cos(a)), W*(.5+k*1.06*(1+.03*math.sin(3*a+ph[0])+.025*math.sin(5*a+ph[1])+.012*math.sin(13*a+ph[3]+n))*math.sin(a))) for a in [i/200*2*math.pi for i in range(200)]]
    d = ImageDraw.Draw(o); d.polygon(edge(.455, 0), fill=(214, 240, 236, 255))
    for i in range(110): a = random.uniform(0, 6.3); r = random.uniform(.425, .475); q = random.uniform(5, 20); x, y = W*(.5+r*math.cos(a)), W*(.5+r*1.05*math.sin(a)); d.ellipse((x-q, y-q, x+q, y+q), fill=(228, 246, 242, 255))
    m = Image.new('L', (W, W)); ImageDraw.Draw(m).polygon(edge(.405, 1), fill=255); m = m.filter(ImageFilter.GaussianBlur(3)); g = Image.new('RGB', (1, 64)); g.putdata([(int(120*(1-t)**2+14), int(214*(1-t)+40*t), int(206*(1-t)+78*t)) for t in [i/63 for i in range(64)]]); g = g.resize((W, W), Image.BICUBIC)
    r = Image.new('L', (W, W)); q = ImageDraw.Draw(r)
    for x, w in [(.32, .05), (.45, .08), (.60, .045), (.71, .06)]: q.polygon([(W*x, 60), (W*(x+w), 60), (W*(x+w*2.4-.12), W*.85), (W*(x-.16), W*.85)], fill=90)
    fade = Image.new('L', (1, 64)); fade.putdata([int(255*(1-i/63)) for i in range(64)]); r = ImageChops.multiply(r.filter(ImageFilter.GaussianBlur(16)), fade.resize((W, W))); g = Image.composite(Image.new('RGB', (W, W), (214, 250, 238)), g, r); q = ImageDraw.Draw(g)
    for x, h, s in [(.24, .34, 1), (.31, .24, -1), (.68, .27, 1), (.75, .38, -1)]:
        p = [(W*(x+s*.018*math.sin(t*7)), W*(.92-h*t)) for t in [i/20 for i in range(21)]]
        for i, (a, b) in enumerate(zip(p, p[1:])): q.line([a, b], fill=(22, 92, 88), width=int(22*(1-i/22)+3))
    for x, y, k, s in [(.58, .46, 78, 1), (.36, .58, 50, -1), (.62, .67, 36, -1)]: x, y = x*W, y*W; q.ellipse((x-k, y-k*.42, x+k, y+k*.42), fill=(18, 78, 92)); q.polygon([(x-s*k*.8, y), (x-s*k*1.55, y-k*.45), (x-s*k*1.35, y), (x-s*k*1.55, y+k*.45)], fill=(18, 78, 92)); q.ellipse((x+s*k*.6-5, y-k*.14-5, x+s*k*.6+5, y-k*.14+5), fill=(190, 236, 224))
    g = g.filter(ImageFilter.GaussianBlur(1.2)).convert('RGBA'); g.putalpha(m); rim = ImageChops.subtract(m, m.filter(ImageFilter.GaussianBlur(30))); o.alpha_composite(g); s = Image.new('RGBA', (W, W), (8, 50, 66, 0)); s.putalpha(rim); o.alpha_composite(s); return o
def ward():
    W, H = 900, 1100; o = Image.new('RGBA', (W, H)); cx, r, sp = W/2, 290, 430; f = film((W, H), 8).convert('RGBA'); m = Image.new('L', (W, H)); d = ImageDraw.Draw(m); d.ellipse((cx-r, sp-r, cx+r, sp+r), fill=255); d.rectangle((cx-r, sp, cx+r, H-30), fill=255); a = ImageChops.add(m.point(lambda v: v*150//255), ImageChops.subtract(m, m.filter(ImageFilter.GaussianBlur(60))).point(lambda v: int(v*.8))); f.putalpha(ImageChops.multiply(a, m)); o.alpha_composite(f); random.seed(2); n = 0
    def st(pts, c):
        nonlocal n; n += 1; k = random.uniform(.88, 1.1); col = tuple(min(255, int(v*k)) for v in c); l = Image.new('L', (W, H)); ImageDraw.Draw(l).polygon(pts, fill=255); l = l.filter(ImageFilter.GaussianBlur(9)).point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.GaussianBlur(1.6)); tx = Image.effect_noise((W//10, H//10), 46).resize((W, H), Image.BICUBIC); b = Image.merge('RGB', [tx.point(lambda v, q=q: max(0, min(255, int(q*(.8+.4*v/255))))) for q in col]); hi = ImageChops.subtract(l, ImageChops.offset(l, 9, 13)); lo = ImageChops.subtract(l, ImageChops.offset(l, -9, -13)); b = Image.composite(Image.new('RGB', (W, H), (232, 218, 210)), b, hi.filter(ImageFilter.GaussianBlur(5)).point(lambda v: v//2)); b = Image.composite(Image.new('RGB', (W, H), (52, 42, 62)), b, lo.filter(ImageFilter.GaussianBlur(5)).point(lambda v: int(v*.6))); b = b.convert('RGBA'); b.putalpha(l); o.alpha_composite(b)
    C = (150, 140, 152); R = r+118
    for i in range(9): a, b = math.pi*(i/9+.006), math.pi*((i+1)/9-.006); st([(cx-math.cos(t)*q, sp-math.sin(t)*q) for q, T in ((r-12, [a+(b-a)*j/8 for j in range(9)]), (R+(12 if i == 4 else 0), [b-(b-a)*j/8 for j in range(9)])) for t in T], C)
    glow = None
    for s in (-1, 1):
        for i in range(4): y0, y1 = sp+8+i*157, sp+157+i*157; x0, x1 = cx+s*(r-12), cx+s*(R+random.uniform(-8, 14)); st([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], C)
    x, y = cx-(r+R)/2+4, sp+8+157*1.47; g = Image.new('L', (W, H)); d = ImageDraw.Draw(g); d.ellipse((x-34, y-34, x+34, y+34), outline=255, width=8); d.line((x, y-52, x, y+52), fill=255, width=8); d.line((x-24, y+30, x+24, y+30), fill=255, width=7); q = Image.new('RGBA', (W, H), (110, 240, 222, 0)); q.putalpha(ImageChops.add(g.filter(ImageFilter.GaussianBlur(12)), g.filter(ImageFilter.GaussianBlur(1)))); o.alpha_composite(q); return o
def mirror():
    f = raw('mirror_frame'); w, h = f.size; wiz = raw('other'); m = Image.new('L', f.size)          # the back of the frame shows where the glass is
    quad = [(w*a, h*b) for a, b in ((.105, .205), (.735, .175), (.735, .905), (.105, .945))]; ImageDraw.Draw(m).polygon(quad, fill=255); g = Image.new('RGB', (64, 64)); g.putdata([tuple(int(c*(1.12-.45*(x+y)/126)) for c in (142, 160, 186)) for y in range(64) for x in range(64)]); g = g.resize(f.size, Image.BICUBIC).convert('RGBA'); wiz = fit(wiz, int(h*.98)); wiz = wiz.transpose(Image.FLIP_LEFT_RIGHT); g.alpha_composite(wiz, (int(w*.42-wiz.width/2), int(h*.255)))
    s = Image.new('L', f.size); d = ImageDraw.Draw(s); d.polygon([(w*.12, h*.55), (w*.52, h*.18), (w*.62, h*.18), (w*.12, h*.66)], fill=54); q = Image.new('RGBA', f.size, (255, 255, 255, 0)); q.putalpha(s.filter(ImageFilter.GaussianBlur(5))); g.alpha_composite(q); g.putalpha(m.filter(ImageFilter.GaussianBlur(1.5))); o = f.copy(); o.alpha_composite(g); return o
def notes(im, places, w=1000):
    # notes float around something: (which, x, y, size, turn), in parts of the picture
    im = fit(im, w); mx, my = int(im.width*.30), int(im.height*.32); o = Image.new('RGBA', (im.width+2*mx, im.height+my)); o.alpha_composite(im, (mx, my))
    for k, x, y, s, t in places: q = fit(raw('note_'+k), int(s*w)).rotate(t, expand=True, resample=Image.BICUBIC); o.alpha_composite(q, (int(mx+x*im.width-q.width/2), int(my+y*im.height-q.height/2)))
    return o
def smoke(n):
    im = raw(n); a = im.getchannel('A').point(lambda v: min(255, int(v*1.25))); c = im.convert('RGB'); l = c.convert('L'); lo, hi = sorted(v for v, q in zip(l.resize((90, 90)).getdata(), a.resize((90, 90)).getdata()) if q > 150)[::max(1, 1)][0::1][0], 235; c = ImageEnhance.Color(ImageEnhance.Contrast(c).enhance(1.35)).enhance(1.35); c = ImageEnhance.Brightness(c).enhance(.88); c.putalpha(a); return c
def storm(): im = raw('storm_fed'); a = im.getchannel('A'); r, g, b, _ = im.split(); top = ImageChops.lighter(ImageChops.lighter(r, g), b); im.putalpha(Image.composite(Image.new('L', im.size, 0), a, top.point(lambda v: 255 if v < 5 else 0))); return im
def fade(im, y0, y1):          # cut below y1, in parts of its height, and fading into the paper from y0 on
    w, h = im.size; im = im.crop((0, 0, w, int(h*y1))); m = Image.new('L', (1, im.height)); m.putdata([255 if y < h*y0 else int(255*(1-(y-h*y0)/(h*(y1-y0)))**1.4) for y in range(im.height)]); im.putalpha(ImageChops.multiply(im.getchannel('A'), m.resize(im.size))); return im
def settle():          # how Godot keeps them: smaller versions for far away, compressed well
    for f in glob.glob(OUT+'*.png.import'):
        s = open(f, encoding='utf8').read(); t = s.replace('compress/mode=0', 'compress/mode=2').replace('high_quality=false', 'high_quality=true').replace('mipmaps/generate=false', 'mipmaps/generate=true').replace('detect_3d/compress_to=1', 'detect_3d/compress_to=0')
        if t != s: open(f, 'w', encoding='utf8', newline='\n').write(t)
PAINTED = dict(orb=lambda: fade(raw('orb'), .33, .50), watcher=lambda: fade(raw('watcher'), .78, 1), polite_glass=lambda: raw('polite_glass').crop((0, 0, 9999, int(raw('polite_glass').height*.752))),
    own_constellation=own, thrown_stars=falling, saw_fireworks=fireworks, tub_dome=bubble, water_portal=portal, polite_door=ward, the_other_wizard=mirror, storm_fed=storm,
    pipe=lambda: raw('pipe').rotate(28, expand=True, resample=Image.BICUBIC), joint=lambda: raw('joint').rotate(14, expand=True, resample=Image.BICUBIC), first_fish=lambda: raw('first_fish').rotate(68, expand=True, resample=Image.BICUBIC),
    lullaby=lambda: notes(raw('lullaby'), [('b', -.10, -.10, .13, 12), ('a', .55, -.17, .17, -8), ('b', 1.10, .06, .11, -14)]), ravens_complaint=lambda: notes(raw('raven2'), [('b', .72, -.20, .13, 0), ('b', .93, -.20, .13, 0), ('b', 1.14, -.20, .13, 0), ('b', 1.24, .02, .10, 14)][:3]+[('a', 1.20, .06, .13, -10)]),
    toads_waltz=lambda: notes(raw('toad2'), [('a', -.07, -.02, .19, 14), ('b', .40, -.22, .13, -6), ('b', .58, -.25, .13, 6), ('c', 1.08, .10, .22, -10)]), unfinished_nap=lambda: notes(raw('unfinished_nap'), [('b', .30, .02, .10, 10), ('b', .46, -.10, .11, 4), ('a', .64, -.24, .14, -8)]))
if __name__ == '__main__':
    import sys; ids = [os.path.basename(f)[:-5] for f in glob.glob('../codex/entries/*.tres') if 'note_of' not in open(f, encoding='utf8').read()]; SM = ('plain_puff', 'ring', 'leapfrog', 'ship', 'jellyfish', 'dragon')
    for i in ids:
        if sys.argv[1:] and i not in sys.argv[1:]: continue
        try: save(i, PAINTED[i]() if i in PAINTED else smoke(i) if i in SM else constellation(i) if os.path.exists(f'../stars/constellations/{i}.tres') else raw(i))
        except FileNotFoundError: print('no photograph of', i, '(pics69.sh takes them); kept as it was')
    print(len(glob.glob(OUT+'*.png')), 'pictures of', len(ids)); [os.remove(f) for f in glob.glob(OUT+'*.png') if os.path.basename(f)[:-4] not in ids]; settle()
