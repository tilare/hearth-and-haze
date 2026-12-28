# Shapes for the wizard: cloth, hair, skin. Z up, facing -Y, in the units of the design (eyes at 1.008). See make.py.
import bpy, sys, os, math, numpy as np
from mathutils import Vector
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'props36')); sys.dont_write_bytecode = True
from sdf import ell, cap, chain, join, smin, cut, mirror, skin, noise3
TAU = math.tau
LONG_ = .97          # how long the fingers of both his and the player's own hands are
bpy.ops.wm.read_factory_settings(use_empty=True)
def A(*a): return np.array(a, float)
def ss(a, b, x): t = np.clip((np.asarray(x, float)-a)/(b-a), 0, 1); return t*t*(3-2*t)
def unit(a): return a/np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)
def curve(P, t):
    """Catmull-Rom through rows of any length; t is an array 0..1"""
    P = np.array(P, float); t = np.clip(np.atleast_1d(np.asarray(t, float)), 0, 1); m = len(P)-1
    Q = np.concatenate([2*P[:1]-P[1:2], P, 2*P[-1:]-P[-2:-1]]); k = np.minimum((t*m).astype(int), m-1); f = (t*m-k)[:, None]
    a, b, c, d = Q[k], Q[k+1], Q[k+2], Q[k+3]; return .5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)
def lin(h): c = np.array([int(h[i:i+2], 16)/255 for i in (0, 2, 4)]); return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
# ---- materials
M = {}
def mat(name, *a, **k): m = bpy.data.materials.new(name); m.use_nodes = True; M[name] = m; return m
def palette(**over):
    P = dict(robe='6a3a96', lining='32184f', trim='43215f', hat='653691', gold='e0a23c', skin='d99a70', hair='efe8dc', boot='7d4a2b', sole='402616', sock='4a3766', sock2='d9a14a', under='b99a6a', wood='6f4a2e', dark='1d0c14', teal='4fb3a5', green='71804a', red='a34a3a')
    P.update(over)
    for n, h in P.items(): mat(n, h, *dict(gold=(.38, 'metal'), skin=(.52, 'skin'), hair=(.62, 'hair'), boot=(.6, 'leather'), sole=(.7, 'leather'), wood=(.7, 'wood'), dark=(.8, 'x')).get(n, (.88, 'cloth')), metal=.55 if n == 'gold' else 0, amount=.22 if n in ('hair', 'skin') else .24)
    mat('eye')
# ---- what was made: every mesh with what it is a part of
MADE, TAGS = [], ['cloth']
NAME = None             # one name for all parts of a thing that moves as one
def tagged(name):
    def deco(fn):
        def f(*a, **k):
            TAGS.append(name)
            try: return fn(*a, **k)
            finally: TAGS.pop()
        f.__wrapped__ = fn; return f
    return deco
class tag:
    def __init__(s, n): s.n = n
    def __enter__(s): TAGS.append(s.n)
    def __exit__(s, *a): TAGS.pop()
# ---- meshes
def mesh(name, v, f, mats, idx=None, tint=None, sub=0, thick=0, lining=None, smooth=0):
    name = NAME or name; me = bpy.data.meshes.new(name); me.from_pydata(np.asarray(v).tolist(), [], [tuple(int(i) for i in q) for q in f]); mats = [mats] if isinstance(mats, str) else list(mats); n = len(mats)
    for k in mats: me.materials.append(M[k])
    if lining:
        for k in mats: me.materials.append(M[lining])
    if idx is not None: me.polygons.foreach_set('material_index', np.asarray(idx, int))
    me.polygons.foreach_set('use_smooth', [True]*len(me.polygons)); c = me.color_attributes.new('tint', 'FLOAT_COLOR', 'POINT'); t = np.ones((len(v), 4)); 
    if tint is not None: t[:, :3] = np.asarray(tint).reshape(len(v), -1)
    c.data.foreach_set('color', t.ravel()); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    if thick:
        q = o.modifiers.new('s', 'SOLIDIFY'); q.thickness = thick; q.offset = -1; q.use_even_offset = False
        if lining: q.material_offset = n; q.material_offset_rim = 0
    if smooth: q = o.modifiers.new('m', 'SMOOTH'); q.iterations = smooth
    if sub: q = o.modifiers.new('d', 'SUBSURF'); q.levels = q.render_levels = sub
    MADE.append((o, TAGS[-1], mats+([lining]*n if lining else []))); return o
def surf(name, fn, vs, mat_, nu=220, thick=.006, lining='lining', bands=(), sub=0, tint=None, u0=0, u1=TAU):
    """fn(u, v) -> points; u runs around (0 is the front), v along. bands: (v0, v1, material), or with u0, u1 behind it for a strip along v"""
    closed = abs(u1-u0-TAU) < 1e-6; vs = np.unique(np.round(np.concatenate([vs]+[A(b[0], b[1]) for b in bands]), 5)) if bands else np.asarray(vs)
    us = np.linspace(u0, u1, nu, endpoint=not closed); cuts = [x for b in bands for x in b[3:]]; us = np.unique(np.round(np.concatenate([us, cuts]), 6)) if cuts else us; nu = len(us); U, W = np.meshgrid(us, vs); P = fn(U.ravel(), W.ravel()); f = []; ix = []; names = [mat_]+[b[2] for b in bands]
    for j in range(len(vs)-1):
        mid = (vs[j]+vs[j+1])/2; here = [(i+1, b) for i, b in enumerate(bands) if b[0] <= mid <= b[1]]
        for i in range(nu if closed else nu-1): i2 = (i+1) % nu; k = next((n for n, b in here if len(b) == 3 or b[3] <= (us[i]+us[i2])/2 <= b[4]), 0); f.append((j*nu+i, (j+1)*nu+i, (j+1)*nu+i2, j*nu+i2)); ix.append(k)
    c = P.reshape(len(vs), nu, 3).mean(1); f = np.array(f); q = P[f]; n = np.cross(q[:, 2]-q[:, 0], q[:, 3]-q[:, 1]); out = (n*(q.mean(1)-c[f[:, 0]//nu])).sum()
    if out < 0: f = f[:, ::-1]
    return mesh(name, P, f, names, ix, tint(U.ravel(), W.ravel()) if tint else None, sub, thick, lining)
def normal(fn, u, v, out=None):
    e = 1e-3; n = np.cross(fn(u+e, v)-fn(u-e, v), fn(u, v+e)-fn(u, v-e)); return unit(n)
def tube(path, r, mat_, sides=14, steps=60, closed=False, flat=1, up=(0, 0, 1), shape=None, tint=None, name='tube', dense=False):
    """r: number, list or function of t. flat: thickness against width."""
    t = np.linspace(0, 1, steps, endpoint=not closed)
    if dense: C = np.asarray(path)[:, :3]; steps = len(C); t = np.linspace(0, 1, steps)
    else: C = curve(path, t)[:, :3]
    R = np.broadcast_to(r(t) if callable(r) else curve(np.array(r)[:, None], t)[:, 0] if np.ndim(r) else r, (steps,)); R = np.maximum(R, .0003)
    d = unit(np.roll(C, -1, 0)-np.roll(C, 1, 0)) if closed else unit(np.gradient(C, axis=0)); up = np.broadcast_to(A(*up) if not isinstance(up, np.ndarray) else up, C.shape); s = unit(np.cross(d, up)); n = np.cross(s, d); a = np.arange(sides)*TAU/sides
    T, AA = np.meshgrid(t, a, indexing='ij'); g = shape(T, AA) if shape else 1; g = np.broadcast_to(g, T.shape)[..., None]
    P = C[:, None]+(s[:, None]*np.cos(a)[None, :, None]+n[:, None]*np.sin(a)[None, :, None]*flat)*R[:, None, None]*g; f = []
    for j in range(steps if closed else steps-1):
        j2 = (j+1) % steps
        for i in range(sides): k = (i+1) % sides; f.append((j*sides+i, j*sides+k, j2*sides+k, j2*sides+i))
    if not closed: f += [tuple(range(sides))[::-1], tuple((steps-1)*sides+i for i in range(sides))]
    return mesh(name, P.reshape(-1, 3), f, mat_, None, tint(T.ravel(), AA.ravel()) if tint else None)
def cord(fn, v, r, mat_='gold', lift=.004, n=260, sides=10):
    u = np.linspace(0, TAU, n, endpoint=False); vv = np.full(n, float(v)); N = normal(fn, u, vv); P = fn(u, vv); c = P.mean(0); N *= np.sign((N*(P-c)).sum()) or 1
    C = P+N*lift; d = unit(np.roll(C, -1, 0)-np.roll(C, 1, 0)); s = np.cross(d, N); a = np.arange(sides)*TAU/sides; Q = C[:, None]+(s[:, None]*np.cos(a)[None, :, None]+N[:, None]*np.sin(a)[None, :, None])*r
    f = [(j*sides+i, j*sides+(i+1) % sides, ((j+1) % n)*sides+(i+1) % sides, ((j+1) % n)*sides+i) for j in range(n) for i in range(sides)]; return mesh('cord', Q.reshape(-1, 3), f, mat_)
def _star(k, inner=.45): r = [1 if i % 2 == 0 else inner for i in range(2*k)]; return [(r[i]*math.sin(math.pi*i/k), r[i]*math.cos(math.pi*i/k)) for i in range(2*k)]
def _moon(n=14): a = np.linspace(-2.2, 2.2, n); o = [(-math.cos(x), math.sin(x)) for x in a]; i = [(-.35-.62*math.cos(x*.86)*1.0+.25, .90*math.sin(x*.95)) for x in a[1:-1]]; return o, i
def sew(fn, u, v, size, what='star', turn=0, mat_='gold', lift=.004, toward=None):
    """a patch that follows the cloth"""
    e = 1e-3; g = lambda x, y: fn(np.atleast_1d(x), np.atleast_1d(y))[0]; du = np.linalg.norm(g(u+e, v)-g(u-e, v))/(2*e); dv = np.linalg.norm(g(u, v+e)-g(u, v-e))/(2*e)
    if what == 'moon':
        a = np.linspace(-2.25, 2.25, 22); th = .52*np.cos(a/2.25*math.pi/2)**.8; pts = [(math.cos(x)*k, math.sin(x)*k) for x, t in zip(a, th) for k in (1, 1-t/2, 1-t)]; f = [(3*i+j, 3*i+3+j, 3*i+4+j, 3*i+1+j) for i in range(21) for j in (0, 1)]
    else:
        ol = what if not isinstance(what, str) else _star(int(what[4:] or 5)) if what.startswith('star') else [(math.sin(x), math.cos(x)) for x in np.linspace(0, TAU, 16, endpoint=False)] if what == 'dot' else what; k = len(ol); pts = [(0, 0)]+[(x*q, y*q) for q in (.5, 1) for x, y in ol]; f = [(0, 1+i, 1+(i+1) % k) for i in range(k)]+[(1+i, 1+k+i, 1+k+(i+1) % k, 1+(i+1) % k) for i in range(k)]
    c, s = math.cos(turn), math.sin(turn); X = np.array(pts); X = np.stack([X[:, 0]*c-X[:, 1]*s, X[:, 0]*s+X[:, 1]*c], 1)*size; uu = u+X[:, 0]/du; vv = v-X[:, 1]/dv
    N = normal(fn, uu, vv); P = fn(uu, vv); c0 = fn(np.linspace(0, TAU, 40), np.full(40, float(v))).mean(0); N *= (np.sign((N*(P-c0)).sum()) if toward is None else np.sign((N*A(*toward)).sum())) or 1; o = mesh('sewn', P+N*lift, f, mat_); q = o.modifiers.new('s', 'SOLIDIFY'); q.thickness = .004; q.offset = 0; return o
def pleat(a, t, n, seed=0, drift=1.0):
    """0 in a crease, 1 on a fold; round ridges, narrow creases"""
    p = n*a/2+1.1*np.sin(2*a+seed)*drift+.7*np.sin(3*a+seed*2.3+t*1.7)*drift+.35*np.sin(5*a-t*2+seed); return np.abs(np.sin(p))**.75
def drape(a, t, n, seed): return .62*pleat(a, t, n, seed)+.38*pleat(a+.4, t*1.5, int(n*1.7), seed+3)*(.5+.5*np.sin(3*a+seed))
def solid(f, lo, hi, h, mat_, tint=None, name='solid', M4=None):
    p = skin(f, lo, hi, h); v = p.v; T = p.f[:, ::-1]; tn = tint(v) if tint else None
    if M4 is not None: v = v@M4[0].T+M4[1]
    return mesh(name, v, T, mat_, None, tn)
def lock(path, w, mat_='hair', flat=.55, up=(0, 1, 0), seed=0, grooves=3, root=.75, steps=40):
    """a lock of hair: fat in the middle, pointed at the end, combed"""
    rf = lambda t: w*(root+(1-root)*ss(0, .3, t))*(1-t**2.6)**.8
    def sh(T, a): return 1-.16*np.abs(np.cos(a*grooves+seed+1.6*T*np.sin(seed*7)))**6
    return tube(path, rf, mat_, 20, steps, flat=flat, up=up, shape=sh, tint=lambda T, a: (.80+.2*np.abs(np.sin(a*grooves+seed+1.6*T*np.sin(seed*7)))**.6)[:, None]*(.93+.07*math.sin(seed*13.7)), name='lock')
# ---- hand: hangs along -Z, palm toward -X, thumb to the front (-Y)
@tagged('hand')
def hand(at, d, s=1.0, side=1, long=1.0, curl=.35, slim=1.0, front=(0, -1, 0), cell=.0028, forearm=((.155, .0246), (.080, .0205))):
    """forearm: heights above the palm and radii. One skin with the hand: as a tube of its own it tore away from the hand whenever the wrist bent"""
    q = slim; J = []
    J.append(chain([(0, 0, z) for z, r in forearm]+[(0, 0, .05), (0, 0, .0), (0, .0, -.03)], [r*q for z, r in forearm]+[.019*q, .017*q, .022*q], 8*(2+len(forearm))))
    J.append(ell((0, .001, -.045), (.0165, .034*q, .037)))
    # fingers nearly as thick as they are apart, with a little more at the joints and soft tips, or a fist looks like a bunch of noodles
    for y, l, r in ((-.021, .072, .0084), (.000, .080, .0088), (.021, .068, .0082)):
        l *= long; J.append(chain([(0, y, -.056), (-.002*curl*2, y*1.12, -.066-l*.20), (-.006*curl*2, y*1.25, -.066-l*.42), (-.016*curl*2, y*1.31, -.066-l*.60), (-.030*curl*2, y*1.35, -.066-l*.78), (-.060*curl*2, y*1.3, -.066-l)], [r*1.12, r*1.03, r*1.08, r*1.0, r*1.02, r*.93], 14))
    J.append(chain([(0, -.016, -.022), (-.006, -.040, -.040), (-.011, -.046, -.053), (-.016, -.050, -.066), (-.024, -.050, -.066-.022*long)], [.0120, .0108, .0096, .0098, .0088], 12))
    f = join(.011, J[0], J[1], J[5]); g = join(.0024, J[2], J[3], J[4]); F = join(.010, f, g); z = -unit(A(*d)); y = A(*front); y = -unit(y-z*(y@z)); x = np.cross(y, z); R = np.stack([x*side, y, z], 1); v = skin(F, (-.10, -.085, -.21), (.045, .06, forearm[0][0]+.03), cell)
    P = (v.v*s)@R.T+A(*at); T = v.f if np.linalg.det(R) < 0 else v.f[:, ::-1]; nails = ss(-.052, -.02, v.v[:, 2]); t = np.stack([1+0*nails, .86+.14*nails, .80+.20*nails], 1); mesh('hand', P, T, 'skin', None, t); return R
