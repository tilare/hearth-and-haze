# Belt, satchel, flasks, mouth and the inside of the hat. All of them ask what is really there instead of guessing.
from small import *
import kit
from mathutils.bvhtree import BVHTree
HUNG = {}            # name of a thing that hangs on the belt: the place whose movement all its parts share
class hung:
    def __init__(s, at): s.n = 'hung%d' % (len(HUNG)); HUNG[s.n] = A(*at)
    def __enter__(s): kit.NAME = s.n; TAGS.append('hung')
    def __exit__(s, *a): kit.NAME = None; TAGS.pop()
def tree(tags=None):
    V, T, o = [], [], 0
    for ob, t, _ in kit.MADE:
        if tags and t not in tags: continue
        m = ob.data; V += [tuple(v.co) for v in m.vertices]; T += [tuple(i+o for i in p.vertices) for p in m.polygons]; o = len(V)
    return BVHTree.FromPolygons(V, T)
def front_at(tr, x, z):
    q = tr.ray_cast((x, -1, z), (0, 1, 0)); return None if q[0] is None else q[0][1]
def lies_on(tags, deep=.35, far=-9):
    """for hair that lies on something: how far forward its middle is, sunk in by a share of its thickness"""
    tr = tree(tags)
    def on(x, z, r):
        q = [min([y for y in (front_at(tr, float(a)+d, float(b)+e) for d in (-.006, 0, .006) for e in (-.006, 0, .006)) if y is not None and y < -.06] or [np.nan]) for a, b in zip(x, z)]; q = np.array(q); i = np.arange(len(q)); g = ~np.isnan(q); q = np.interp(i, i[g], q[g]); q = np.convolve(np.pad(q, 1, 'edge'), (.25, .5, .25), 'valid'); return np.maximum(q, far)-r*(1-2*deep)
    return on
# ---- a belt around whatever is worn: the hull of the cloth at that height
def girdle(z=.594, h=.034, m='leather', lift=.0035, puff=.0035, thick=.007):
    P = [v.co for ob, t, _ in kit.MADE if t == 'cloth' for v in ob.data.vertices if abs(v.co.z-z) < h/2+.004]; P = np.array([(p.x, p.y) for p in P]); c = A(0, .004); D = P-c; a = np.linspace(0, TAU, 361)[:-1]; N = np.stack([np.sin(a), -np.cos(a)], 1); H = np.array([(D@n).max() for n in N])
    R = np.array([(H/np.maximum(N@n, 1e-3))[N@n > .05].min() for n in N])+lift; k = np.hanning(17); k /= k.sum(); R = np.maximum(np.convolve(np.pad(R, 8, 'wrap'), k, 'valid'), R)
    def f(u, v): u = np.asarray(u, float); v = np.asarray(v, float); r = np.interp(np.degrees(u) % 360, np.arange(361), np.append(R, R[0]))+puff*np.sqrt(np.clip(1-(2*v-1)**2, 0, 1)); return np.stack([c[0]+np.sin(u)*r, c[1]-np.cos(u)*r, z+h/2-h*v], 1)
    surf('ring', f, np.linspace(0, 1, 18), m, 200, thick)
    for v in (.13, .87):                                   # a seam along both edges
        n = 110; u = (np.arange(n)+.5)*TAU/n
        for i in u:
            if i < .34 or i > TAU-.34: continue
            P2 = f(A(i-.014, i+.014), A(v, v)); d = A(math.sin(i), -math.cos(i), 0)*.0004; tube([P2[0]+d, P2.mean(0)+d*2, P2[1]+d], .0011, 'amber', 6, 4, name='ring')
    ys = f(np.linspace(-.8, .8, 160), np.full(160, .5)); f.y = lambda x: float(np.interp(x, ys[:, 0], ys[:, 1])); f.z = z; f.h = h; return f
def buckle(f, w=.024):
    """bent around the belt and lying on it"""
    z, b = f.z, f.h*.66; P = [(-1, -1), (0, -1.03), (1, -1), (1.05, 0), (1, 1), (0, 1.03), (-1, 1), (-1.05, 0)]; tube([(x*w, f.y(x*w)-.0022, z+q*b) for x, q in P], .0050, 'gold', 14, 100, closed=True, up=(0, 1, 0), name='ring'); x = np.linspace(-w*.95, w*.92, 9); tube([(k, f.y(k)-.0030-.0020*math.sin(i/8*math.pi), z) for i, k in enumerate(x)], .0033, 'gold', 10, 20, name='ring')
    for s in (-1, 1): tube([(s*w*.98, f.y(s*w)-.0024, z-.006), (s*w*.98, f.y(s*w)-.0034, z), (s*w*.98, f.y(s*w)-.0024, z+.006)], .0062, 'gold', 12, 10, name='ring')
    q = w+.016; tube([(q, f.y(q)-.0008, z+a*(f.h/2+.0015)) for a in np.linspace(-1, 1, 9)], .0046, 'leather', 12, 20, flat=.55, up=(0, 1, 0), name='ring')
    for k in (1, 2, 3): solidball2((q+.006+k*.0105, f.y(q+.006+k*.0105)-.0002, z), .0021, 'dark', (1, .5, 1))
def medal(f):
    """an oval clasp with a stone, and studs all the way round"""
    y = f.y(0)
    for r, dy, m, k in ((.0225, .0015, 'gold', (1, .30, 1)), (.0140, .0070, 'gold', (1, .35, 1)), (.0118, .0092, 'teal', (1, .50, 1))): solidball2((0, y-dy, f.z), r, m, k)
    tube([(.0190*math.sin(a), y-.0060, f.z+.0190*math.cos(a)) for a in np.linspace(0, TAU, 24, endpoint=False)], .0020, 'gold', 8, 60, closed=True, up=(0, 1, 0), name='ring')
    for i in range(1, 24):
        u = i*TAU/24
        if min(u, TAU-u) > .28: p = f(A(u), A(.5))[0]; solidball2(p, .0050, 'gold', (1, 1, 1))
# ---- what hangs on it
def place(x, z, w, h):
    """where something so wide and high can lie against the cloth: its middle and how it is turned"""
    tr = tree(('cloth',)); xs = np.linspace(-w, w, 7); zs = np.linspace(-h, h, 5); Y = np.array([[front_at(tr, x+a, z+b) or 0 for a in xs] for b in zs]); m = np.polyfit(xs, Y.mean(0), 1)[0]; yaw = math.atan(m); lay = (Y-m*xs[None]).min(0); y = np.percentile(lay, 35); c, s = math.cos(yaw), math.sin(yaw); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]]), A(x, y, z)
def loop_to(f, R, at, x, z0, m, r=.0030, w=1.9):
    """a strap from the thing up over the belt"""
    p = R@A(x, -.004, z0)+at; q = f.y(p[0]); tube([p, (p[0], (p[1]+q)/2-.003, f.z-f.h*.70), (p[0], q-.0030, f.z-f.h*.40), (p[0], q-.0040, f.z), (p[0], q-.0020, f.z+f.h*.46), (p[0], q+.0050, f.z+f.h*.62)], r*w, m, 12, 40, flat=.40, up=(0, 1, .01))
def satchel(f, x, z, s=1.0):
    R, at = place(x, z, .030*s, .028*s); at = at-R@A(0, .0145*s, 0); M4 = (R*s, at)
    with hung((x, at[1], z+.01)):
        box = lambda a, b, c, dz=0: (lambda p: ((np.abs(p[:, 0]/(a*(1+.10*np.clip(-(p[:, 2]-dz)/c, -1, 1))))**3.6+np.abs(p[:, 1]/(b*(1+.18*np.clip(-(p[:, 2]-dz)/c, -1, 1))))**2.6+np.abs((p[:, 2]-dz)/c)**3.6)**(1/3.2)-1)*b*.85)
        low = lambda x_: -.006-.0135*np.exp(-(x_/.0135)**2)+.004*(x_/.030)**2                     # the edge of the flap: a tongue in the middle
        body = box(.0300, .0150, .0290); lid0 = box(.0322, .0176, .0305, .0006); lid = lambda p: np.maximum(np.maximum(lid0(p), (low(p[:, 0])-p[:, 2])*.8), p[:, 1]-.004); side = lambda p: np.abs(np.abs(p[:, 1]+.001)-.0095)
        solid(body, (-.045, -.03, -.045), (.045, .03, .045), .0017, 'leather', lambda p: ((1-.35*np.exp(-(side(p)/.0013)**2)*(np.abs(p[:, 0]) > .024))*(.78+.12*noise3(p*160)))[:, None]*A(1, 1, 1), 'pouch', M4)
        e = lambda p: p[:, 2]-low(p[:, 0]); solid(lid, (-.045, -.03, -.045), (.045, .03, .045), .0015, 'leather', lambda p: ((1+.28*np.exp(-(e(p)/.0020)**2))*(1.02+.16*(noise3(p*120)-.5)))[:, None]*A(1, 1, 1), 'pouch', M4)
        tr = BVHTree.FromPolygons([tuple(v.co) for v in kit.MADE[-1][0].data.vertices], [tuple(p.vertices) for p in kit.MADE[-1][0].data.polygons]); d = R@A(0, 1, 0)
        def on(a, b): p = R@(A(a, -.05, b)*s)+at; q = tr.ray_cast(p.tolist(), d.tolist()); return np.array(q[0]) if q[0] is not None else None
        for a in np.linspace(-.0265, .0265, 17):
            h = .0006; sl = (low(a+h)-low(a-h))/(2*h); u = A(1, sl)/math.hypot(1, sl)*.00115; Q = [on(a+u[0]*k, low(a)+.0040+u[1]*k) for k in (-1, 0, 1)]
            if all(q is not None for q in Q): tube([q-d*.0002 for q in Q], .00052*s, 'cream', 6, 5)
        c = on(0, -.0125); n = -d; solidball2(c+n*.0004, .0056*s, 'gold', (1, .45, 1)); a = np.linspace(-2.2, 2.2, 22); X = R@A(1, 0, 0); tube(c+n*.0030+np.stack([(.0006-.0030*np.cos(k))*X+A(0, 0, .0031*math.sin(k)) for k in a]), lambda t: .0002+.0010*np.sin(np.pi*t), 'dark', 8, 30, up=(0, 1, 0))
        for k in (-1, 1): loop_to(f, R, at, k*.0165*s, .026*s, 'leather'); p = R@A(k*.0165*s, -.0165*s, .021*s)+at; solidball2(p, .0026*s, 'gold', (1, .6, 1))
def flask(f, x, z, col='teal', s=1.0, kind='round'):
    """glass with something in it, a cork, a cord around the neck and a label"""
    B0 = dict(round=[(-.0255, .001), (-.0250, .0100), (-.0215, .0155), (-.0130, .0192), (-.0030, .0180), (.0050, .0120), (.0095, .0072), (.0150, .0062), (.0200, .0064), (.0222, .0085), (.0240, .0082)], tall=[(-.0280, .001), (-.0275, .0095), (-.0245, .0122), (-.0130, .0128), (-.0010, .0126), (.0070, .0105), (.0115, .0068), (.0160, .0060), (.0200, .0062), (.0222, .0080), (.0240, .0078)])[kind]
    R, at = place(x, z, .014*s, .020*s); at = at-R@A(0, max(r for _, r in B0)*s*.96, 0); level = -.0035 if kind == 'round' else .0010; B1 = np.array(B0)*s
    with hung((x, at[1], z+.01)):
        def f0(u, v): q = curve(B1, v); r = np.maximum(q[:, 1], .0002); return at+np.stack([np.sin(u)*r, -np.cos(u)*r, q[:, 0]], 1)
        vs = np.linspace(0, 1, 70); zs = curve(B1, vs)[:, 0]; cut_ = float(np.interp(level*s, zs, vs)); glow = lambda u, v: (1+.55*np.exp(-(((u+.65+math.pi) % TAU-math.pi)/.16)**2)*ss(.15, .30, v)*(1-ss(.48, .60, v))+.25*np.exp(-((v-cut_)/.012)**2)-.18*(v < .1))[:, None]*A(1, 1, 1)
        surf('flask', f0, vs, 'glass', 44, 0, None, bands=[(0, cut_, col)], tint=glow)
        for a, b, r in ((-.5, -.014, .0013), (.35, -.009, .0010), (.05, -.018, .0008), (.8, -.016, .0011)):
            v = float(np.interp(b*s, zs, vs)); p_ = f0(A(a), A(v))[0]; solidball2(p_+unit(at-p_)*A(1, 1, 0)*r*s*.7, r*s, 'starlight')
        c = lambda z_, r, k=1.0: [tuple(at+A(r*math.sin(a), -r*math.cos(a), z_)) for a in np.linspace(0, TAU, 20, endpoint=False)]
        for i in range(3): tube(c((.0118+.0026*i)*s, .0072*s), .0015*s, 'cream', 8, 44, closed=True)
        surf('flask', lambda u, v: at+np.stack([np.sin(u)*w_(v), -np.cos(u)*w_(v), .0225*s+.0125*s*np.asarray(v)], 1), np.linspace(0, 1, 9), 'wood', 26, 0, None) if False else tube([at+A(0, 0, .0215*s), at+A(0, 0, .0270*s), at+A(0, 0, .0325*s)], [.0062*s, .0068*s, .0060*s], 'wood', 20, 8, up=(0, 1, 0))
        n = at+A(0, -.0072*s, .0140*s); y = f.y(at[0]); tube([n, (at[0]+.004, (n[1]+y)/2-.004, f.z-f.h*.72), (at[0]+.002, y-.0030, f.z-f.h*.40), (at[0]+.001, y-.0045, f.z), (at[0]+.001, y-.0030, f.z+f.h*.45), (at[0], y+.0050, f.z+f.h*.60)], .0019*s, 'cream', 8, 40, up=(0, 1, .01))
        g = f0(A(.0), A(float(np.interp((-.0115 if kind == 'round' else -.0100)*s, zs, vs))))[0]; a = np.linspace(-1, 1, 9)
        def tagf(u, v): rr = max(r for _, r in B0)*s+.0006; k = np.asarray(u)*.40; q = np.interp(np.full(np.shape(k), g[2]-at[2])+(.5-np.asarray(v))*.0100*s, B1[:, 0], B1[:, 1])+.0013; return at+np.stack([np.sin(k)*q, -np.cos(k)*q, g[2]-at[2]+(.5-np.asarray(v))*.0100*s], 1)
        surf('flask', tagf, np.linspace(0, 1, 7), 'cream', 12, .0006, None, u0=-1, u1=1); sew(tagf, 0., .5, .0030*s, 'moon' if col == 'red' else 'star5', 0, 'deep', .0007, (0, -1, 0))
# ---- mouth
MC, MA, MB = A(0, .8935), .0300, .0130                 # middle (x, z), half width, half height as made; it stands open there and the bones shut it
FIT = [0]                                               # y = a + b z + c x^2, how the beard lies there: asked once, of the first robe
def oval(P): s = (P[:, 2]-MC[1])/MB; c = P[:, 0]/MA; r = np.maximum(np.hypot(s, c), 1e-6); return r, s/r
def lip_w(P, far=.030):
    """share of upper lip, lower lip, corners: all of it at the lips, none further out"""
    r, s = oval(P); e = np.hypot(P[:, 0]-P[:, 0]/r, P[:, 2]-MC[1]-(P[:, 2]-MC[1])/r)*(r > 1); k = 1-ss(.008, far, e); return k*np.maximum(s, 0), k*np.maximum(-s, 0), k*(1-np.abs(s)), s
def parted():
    """the beard goes around the mouth"""
    if not isinstance(FIT[0], np.ndarray):
        tr = tree(('beard',)); Q = [(x, z, front_at(tr, x, z)) for x in np.linspace(-.036, .036, 13) for z in np.linspace(MC[1]-.024, MC[1]+.018, 9)]; Q = np.array([q for q in Q if q[2] is not None]); FIT[0] = np.linalg.lstsq(np.stack([0*Q[:, 0]+1, Q[:, 1]-MC[1], Q[:, 0]**2], 1), Q[:, 2], rcond=None)[0]; FIT[0] = A(np.percentile(Q[:, 2]-.30*(Q[:, 1]-MC[1]), 12), .30, 5.); print('BEARD AT THE MOUTH', FIT[0], np.ptp(Q[:, 2]))
    ha, hb, k1 = MA+.0050, MB+.0050, 2.6
    for ob, t, _ in kit.MADE:
        if t != 'beard': continue
        m = ob.data; n = len(m.vertices); P = np.empty(n*3); m.vertices.foreach_get('co', P); P = P.reshape(-1, 3); f = [tuple(p.vertices) for p in m.polygons]; d = np.stack([P[:, 0]/ha, (P[:, 2]-MC[1])/hb], 1); r = np.linalg.norm(d, axis=1); q = (r < k1) & (P[:, 1] < -.085)
        if not q.any(): continue
        n2 = 1+r*(k1-1)/k1; e = d/np.maximum(r, 1e-6)[:, None]*n2[:, None]; P[q, 0] = e[q, 0]*ha; P[q, 2] = MC[1]+e[q, 1]*hb; m.vertices.foreach_set('co', P.ravel()); d = np.stack([P[:, 0]/ha, (P[:, 2]-MC[1])/hb], 1)
        def across(p):
            if P[list(p), 1].min() > -.085: return False
            a = d[list(p)]; b = np.roll(a, -1, 0)-a; t_ = np.clip(-(a*b).sum(1)/np.maximum((b*b).sum(1), 1e-9), 0, 1); return np.linalg.norm(a+b*t_[:, None], axis=1).min() < .86
        import bmesh; bm = bmesh.new(); bm.from_mesh(m); bm.faces.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[bm.faces[i] for i, p in enumerate(f) if across(p)], context='FACES_ONLY'); bm.to_mesh(m); bm.free(); m.update()
@tagged('mouth')
def mouth():
    """lips, a hollow behind them, teeth and a tongue"""
    c0, c1, c2 = FIT[0]; Y = lambda x, z: c0+c1*np.clip(z-MC[1], -.02, .02)+min(c2, 26)*np.minimum(np.abs(x), .045)**2-.0015
    R_ = np.array([(-1, .0370, 0), (-.62, .0365, 0), (-.16, .031, .001), (0, .019, .0025), (0, .0085, .0008), (0, .0032, .0006), (0, -.0002, .0022), (0, -.0002, .0045), (0, .0026, .0072), (0, .0075, .0130), (0, .0160, .0230)])          # share of the hole left out, how deep, how far beyond its edge
    def f(u, v): q = curve(R_, v); x, z = np.sin(u), np.cos(u); k = 1+q[:, 0]; full = 1+.35*np.clip(-z, 0, 1); o = q[:, 2]*np.where(q[:, 2] < .011, full, 1); X = x*(MA*k+o); Z = MC[1]+z*(MB*k+o); return np.stack([X, Y(X, Z)+q[:, 1]-.0012*np.clip(-z, 0, 1)*np.exp(-((q[:, 2]-.005)/.004)**2), Z], 1)
    surf('lips', f, np.linspace(0, 1, 70), 'lip', 96, 0, None, bands=[(0, .43, 'dark'), (.76, 1, 'skin')], tint=lambda u, v: np.where((v > .76)[:, None], A(.90, .76, .70), A(1, 1, 1)))
    def teeth(p):
        x = p[:, 0]; z = p[:, 2]-MC[1]; y = p[:, 1]-(Y(x, p[:, 2])+.0120); w = .0088; k = np.abs(((x/w) % 1)-.5)*2; lo = .0042+.0011*np.clip(k, 0, 1)**4+.0020*(x/.022)**2; gap = .0008*np.clip(k, 0, 1)**6
        return (lambda a, c: np.minimum(np.maximum(a, c), 0)+np.hypot(np.maximum(a, 0), np.maximum(c, 0))-.0016)(np.maximum(np.abs(y)-.0034+gap, np.abs(x)-.0222)+.0016, np.maximum(lo-z, z-.015)+.0016)*.8
    solid(teeth, (-.032, c0-.01, MC[1]-.004), (.032, c0+.05, MC[1]+.018), .0006, 'bone', None, 'teeth')
    TAGS.append('tongue'); z = MC[1]; f = join(.006, ell((0, c0+.0215, z-.0125), (.0200, .0135, .0062)), ell((-.0075, c0+.0195, z-.0110), (.0100, .0120, .0062)), ell((.0075, c0+.0195, z-.0110), (.0100, .0120, .0062)))
    solid(f, (-.030, c0, z-.026), (.030, c0+.045, z+.003), .0012, 'tongue', lambda p: (1-.35*np.exp(-(p[:, 0]/.0014)**2)*(p[:, 1] < c0+.026))[:, None]*A(1, 1, 1), 'tongue'); TAGS.pop()
def mouth_w(P):
    a, b, c, s = lip_w(P); c0, c1, c2 = FIT[0]; y = P[:, 1]-(c0+c1*np.clip(P[:, 2]-MC[1], -.02, .02)+min(c2, 26)*np.minimum(np.abs(P[:, 0]), .045)**2); k = 1-ss(.010, .040, y)*.9; W = {'lip_up': a*k, 'lip_low': b*k, 'corner.l': c*k*(P[:, 0] > 0), 'corner.r': c*k*(P[:, 0] <= 0)}; rest = 1-(a+b+c)*k; W['head'] = rest*(s >= 0)+rest*.5*(s < 0); W['jaw'] = rest*.5*(s < 0); return W
# ---- the hat has an inside that sits on the head
def hat_inside(z=1.096, base=(.108, .110)):
    rows = np.array([(0, 1.02, 1.02), (-.006, .985, .985), (-.018, .90, .95), (-.034, .80, .90), (-.056, .72, .84), (-.090, .62, .72)])
    def f(u, v): q = curve(rows, v); y = -np.cos(u)*base[1]*q[:, 2]; return np.stack([np.sin(u)*base[0]*q[:, 1], y, z+.012+q[:, 0]-y*.12*(1-np.asarray(v))], 1)
    surf('inside', f, np.linspace(0, 1, 30), 'lining', 120, 0, None, bands=[(.12, .40, 'trim')]); cord(f, .12, .0026, lift=.0005); cord(f, .40, .0022, lift=.0005)
