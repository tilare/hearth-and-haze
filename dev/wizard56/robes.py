from more import *
# number 10, dressed in six ways
def colors(**o):
    P = dict(lining2='43215f', deep='3d1f5c', mid='54307c', pale='8a63b0', amber='b8762c', leather='6b3d22', cream='c9b083', glass='bfe0dc', lip='b06a55', night='1f2750', plum2='7a3f6e', green='71804a', pants='3b2c52'); P.update(o); k = {a: P.pop(a) for a in list(P) if a not in ('lining2',)}
    palette(lining2=P['lining2'], **{a: k.pop(a) for a in list(k) if a in ('robe', 'trim', 'lining', 'green', 'hat', 'sock', 'sock2')})
    q = mat('starlight', 'f4cf7a', .5, 'x'); q.node_tree.nodes['Principled BSDF'].inputs['Emission Color'].default_value = (1, .72, .30, 1); q.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value = 1.1
    for n, h in k.items(): mat(n, h, .62 if n == 'leather' else .88, 'leather' if n == 'leather' else 'cloth', amount=.24)
EX = {}
CALM = dict(lids=(.64, .16), up=.008, tilt=.10, bags=0, look=(0, 0), red=0, squint=0, lift=0, drop=.058, rise=0, mouth=None, blush=1, arch=.5)
def person(F, kind=('moon', 'star', 'bell', 'crystal', 'mushroom'), back=.80, wide=1.0):
    """head, hair and hat. back: how far down the hair at the back reaches"""
    q = {**CALM, **EX}; F0 = F; F = lambda z: F0(z)*(1-ss(.79, .88, z))+np.maximum(F0(z), -.076)*ss(.79, .88, z); m = q['lift']
    H = (0, -.012, .998); E = (.054, -.080, .010, .058)
    head(H, .102, .142, .108, E, [(0, -.108, -.018, .014), (0, -.140, -.040, .021), (0, -.148, -.054, .0245)], jaw=(.98, .64), cheek=.52, ears=(.027, .056, .20, -.011), lids=q['lids'], squint=q['squint'], bags=q['bags'], red=q['red'], look=q['look'], blush=q['blush'], iris=.74, neck=.034, muzzle=((0, -.083, -.070), (.070, .053, .028)))
    beard(H, .094, .092, .925, .605, F, (1, 1.10, .98, .62, .10), (15, 11, 7), .025, .014, .150, freq=8, seed=4); zc = np.linspace(.915, .640, 12); wc = curve(np.array([.62, .92, .84, .56, .14])[:, None], np.linspace(0, 1, 12))[:, 0]*.094; TAGS.append('beard'); tube(np.stack([0*zc, F(zc)-.012, zc], 1), list(wc), 'hair', 24, 40, flat=.52, up=(0, -1, 0), tint=lambda T, a: np.full((T.size, 3), .72)); TAGS.pop(); parted(); mouth(); y = -.136; stache(H, y, .932+q['rise']*.3, .096, q['drop'], .021, 4, up=q['rise'], ends=F(.872)-.040, on=lies_on(('head', 'beard', 'mouth'), .32, -.146)); brows(H, E, .0165, q['up']-.010, q['tilt'], n=4, arch=q['arch'], long=1.12, on=lies_on(('head',), .30)); sidehair(H, .102, 1.080, .80, -.050, .021, 3, .010, wave=.012, deep=.030)
    TAGS.append('hair'); r = np.random.default_rng(8)                       # the hair at the back
    for lay in (0, 1):
        for i in range(13-2*lay):
            th = math.radians((84+192*(i+.5)/13) if lay == 0 else (112+136*(i+.5)/11)); t = np.linspace(0, 1, 10); sx, cy = math.sin(th), -math.cos(th); z1 = back-.030*lay+.045*r.random()+.05*abs(sx); zr = 1.080-.018*max(cy, 0); z = zr+(z1-zr)*t; R = .086+(.036 if lay else .024)*np.sin(t*2.0+.15)+.006*lay; R = R-(R-.092)*(1-wide)*t**.7; x = sx*R*(1-.25*t**2)+.008*np.sin(6*t+i); yb = H[1]+cy*(R+.014)+.010*np.sin(5*t+i*2)*t
            lock(np.stack([x, yb, z], 1), .024*(.85+.3*r.random()), flat=.6, up=(sx, cy, 0), seed=i+lay*5, root=.75)
    TAGS.pop(); sp = [(-x, y, h) for x, y, h in HANG]; cap_hat(1.096+m, (.108, .110), sp, HR_(.113, .115), (.200, .190), kind, seed=11, bseed=3.4, stars=[(.35, .23, .016), (-.6, .29, .013), (.05, .37, .011), (2.6, .25, .015), (3.5, .33, .013), (3.1, .21, .011), (1.55, .30, .012), (-1.6, .24, .013)]); return 1.42+m
def seat_pose(): return [((s*.076, .0, .790), (s*.142, .030, .640), (s*.090, -.135, .600)) for s in (1, -1)]
@tagged('sleeve')
def sleeves(m='robe', cuffm=None, k=1.0, pose=None, hd=None, front=(0, -1, 0)):
    for i, s in enumerate((1, -1)):
        p = bone_arm(s, *(pose[i] if pose else ((s*.076, .0, .790), (s*.128, .028, .625), (s*.138, -.070, .485))), kit.LONG_, .78, .40, .82, beyond=0, r=.0140, hd=(s*hd[0], hd[1], hd[2]) if hd else None, front=(s*front[0], front[1], front[2])); f0 = sleeve(p, [.042*k, .039*k, .037*k, .038*k, .034*k], 5, .14, s, .004, .008)
        def f(u, v, f0=f0, p=p, s=s): P = f0(u, v); C = curve(p, v); q = ss(.36, .56, v)*(1-ss(.97, 1, v)); return C+(P-C)*(1+q*.17*np.sin(np.asarray(v)*62+1.1*np.sin(u+s)))[:, None]
        surf('sleeve', f, np.linspace(0, 1, 160), m, 150, .005, bands=[(.93, 1.0, cuffm)] if cuffm else ()); cord(f, .985, .0036, n=120)
@tagged('leg')
def feet(stripes=3, boots='round', top=.34): 
    for s in (1, -1): leg(s*.048, top, .095, .0175, stripes=stripes, knee=.004); boot(s*.052, .20, boots, .84, .085 if boots == 'round' else .095)
@tagged('pants')
def trousers(m='pants', top=.42, low=.115, r=.040, boots='round', cuffs=True):
    """baggy, gathered above the boots"""
    for s in (1, -1):
        def f(u, v, s=s): v = np.asarray(v); C = curve([(s*.040, .004, top), (s*.050, -.002, (top+low)/2+.02), (s*.052, .004, low)], v); q = curve(np.array([r*1.0, r*1.12, r*1.18, r*1.10, r*.55])[:, None], v)[:, 0]*(1+.20*(drape(u, v, 7, s*2)-.6))*(1+.05*np.sin(v*34+np.sin(u*2+s))*ss(.45, .8, v)); return C+np.stack([np.sin(u)*q, -np.cos(u)*q, 0*q], 1)
        surf('pants', f, np.linspace(0, 1, 90), m, 110, .004); boot(s*.052, .20, boots, .84, .085 if boots == 'round' else .095)
def ring(z0, z1, rx, ry, m, yo=0, puff=.004, amp=.03, thick=.007, seed=0): c = cloth([(z0, rx, ry, yo), ((z0+z1)/2, rx+puff, ry+puff, yo), (z1, rx+.002, ry+.002, yo)], 7, amp, seed, 0, .0015); surf('ring', c, np.linspace(0, 1, 16), m, 180, thick); return c
def buckled(z=.592, rx=.090, ry=.084, m='leather', h=.030, buckle=True, x=0):
    c = ring(z+h/2, z-h/2, rx, ry, m, amp=.0)
    if buckle:
        y = -ry-.012; a, b = .024, h*.62; tube([(x-a, y, z-b), (x, y-.002, z-b*1.02), (x+a, y, z-b), (x+a*1.04, y, z), (x+a, y, z+b), (x, y-.002, z+b*1.02), (x-a, y, z+b), (x-a*1.04, y, z)], .0052, 'gold', 12, 90, closed=True, up=(0, 1, 0)); tube([(x-a, y-.003, z), (x+a*.9, y-.006, z)], .0036, 'gold', 10, 8)
    return c
def pouch(x, z, F, s=1.0, m='leather'):
    y = F(z)-.012; solid(join(.010, ell((0, 0, -.004), (.030, .019, .030)), ell((0, -.004, .012), (.032, .019, .016))), (-.05, -.04, -.05), (.05, .04, .05), .0026, m, lambda p: (1-.45*np.exp(-((p[:, 2]-.0005+.10*p[:, 0]**2*30)/.0022)**2)*(p[:, 1] < 0))[:, None]*A(1, 1, 1), 'pouch', (np.eye(3)*s, A(x, y, z))); solidball2((x, y-.021*s, z), .0052*s, 'gold')
def vial(x, z, F, col='teal', s=1.0):
    y = F(z)-.012; tube([(x, y, z-.026*s), (x, y, z-.022*s), (x, y, z-.004*s), (x, y, z+.010*s), (x, y, z+.024*s)], [.006*s, .0145*s, .0145*s, .0065*s, .0065*s], col, 20, 40, up=(0, 1, 0)); tube([(x, y, z+.024*s), (x, y, z+.034*s)], .0060*s, 'wood', 14, 6, up=(0, 1, 0)); b = M[col].node_tree.nodes['Principled BSDF']; b.inputs['Roughness'].default_value = .12
def open_cloth(fn, a, b, vs, m, trimmed=(), cordr=.0040, nu=240, thick=.007, bands=(), lining='lining'):
    """cloth that is open: its edges are functions of v (angles). Returns the same cloth over s from 0 to 1"""
    def g(s, v): v = np.asarray(v, float); s = np.asarray(s, float); return fn(a(v)+(b(v)-a(v))*s, v)
    surf('open', g, vs, m, nu, thick, lining, bands, u0=0, u1=1); t = np.linspace(vs[0], vs[-1], 220)
    for e in (0, 1):
        if cordr: tube(g(np.full(220, float(e)), t), cordr, 'gold', 10, dense=True, up=(0, 1, .01))
    for v, r in trimmed: tube(g(np.linspace(0, 1, 260), np.full(260, float(v))), r, 'gold', 10, dense=True, up=(.01, .01, 1))
    return g
def strip(g, s0, s1, v0, v1, m, off=.004, n=120):
    """a band laid on cloth"""
    def f(s, v): P = g(s, v); N = normal(g, s, v); N = N*np.sign((N*A(0, -1, 0)).sum(1).mean() if abs((N*A(0, -1, 0)).sum(1).mean()) > .1 else 1); return P+N*off
    surf('strip', f, np.linspace(v0, v1, 260), m, 26, .003, None, u0=s0, u1=s1)
VS = lambda n=170: np.linspace(0, 1, n)
