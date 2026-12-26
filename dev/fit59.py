# Fits the slim wizard's hand (hand59.py) to the real shape of a thing (isolated/held59.json, from dump59.gd): the pads touch, nothing sinks
# in by more than the flesh gives, thumb and fingers do not cross, and the wrist stays straight for the elbow both at rest and in use.
# blender --background --python fit59.py -- <name> <seed> <seconds>; all at once: bash fits.sh. Writes isolated/fit_<name>_<seed>.json
import sys, os, json, math, time; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from mathutils.bvhtree import BVHTree
from hand59 import Hand, FINGERS, rot
H = Hand(); SIZE = .78; GIVE = .0014; HERE = os.path.dirname(os.path.abspath(__file__)); ALL = json.load(open(os.path.join(HERE, 'isolated/held59.json')))
def A(*a): return np.array(a, float)
def unit(a): return A(*a)/np.linalg.norm(a)
def basis(back, thumb): x = unit(back); z = unit(np.cross(x, thumb)); return np.stack([x, np.cross(z, x), z], 1)          # columns: back of the hand, thumb, toward the wrist
def rv(r): a = np.linalg.norm(r); return rot(r, a) if a > 1e-9 else np.eye(3)
class Shape:
    """distance to the meshes of a thing around a place, on a grid; negative inside"""
    def __init__(s, name, at, parts=None, flip=1, reach=(.115, .125, .125), cell=.0025, boxes=(), paper=None):
        s.lo = np.array(at)-reach; s.cell = cell; s.n = np.ceil(2*np.array(reach)/cell).astype(int)+1; g = np.stack(np.meshgrid(*[np.arange(k)*cell for k in s.n], indexing='ij'), -1).reshape(-1, 3)+s.lo; best = np.full(len(g), .06)
        for p in ALL[name]['parts']:
            if parts and p['name'] not in parts or not p['v']: continue
            v = np.array(p['v']).reshape(-1, 3)*[flip, 1, 1]; f = np.array(p['f']).reshape(-1, 3); 
            if (v.max(0) < s.lo).any() or (v.min(0) > s.lo+s.n*cell).any(): continue
            _, a, b = np.unique(np.round(v, 5), axis=0, return_index=True, return_inverse=True); v = v[a]; f = b.reshape(-1)[f]; f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]; f = f if flip < 0 else f[:, ::-1]
            fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); vn = np.zeros_like(v); [np.add.at(vn, f[:, k], fn) for k in range(3)]; vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12); tree = BVHTree.FromPolygons(v.tolist(), f.tolist())
            near = np.nonzero(((g > v.min(0)-.05) & (g < v.max(0)+.05)).all(1))[0]
            for i in near:
                q = tree.find_nearest(g[i].tolist(), .05)
                if q[0] is None: continue
                P = np.array(q[0]); t = f[q[2]]; w = 1/np.maximum(np.linalg.norm(v[t]-P, axis=1), 1e-7); d = q[3]*(1 if (g[i]-P)@(w@vn[t]) >= 0 else -1)
                if d < best[i]: best[i] = d
        for c, h in boxes: q = np.abs(g-c)-h; best = np.minimum(best, np.linalg.norm(np.maximum(q, 0), axis=1)+np.minimum(q.max(1), 0))
        if paper:          # a bent sheet: how far before or behind it, wherever it is
            v = np.concatenate([np.array(p['v']).reshape(-1, 3) for p in ALL[name]['parts'] if p['name'] == paper]); u, k = np.unique(np.round(v[:, :2], 4), axis=0, return_inverse=True); k = k.reshape(-1); z = np.bincount(k, v[:, 2])/np.bincount(k); w = 1/(((g[:, None, :2]-u[None])**2).sum(-1)+1e-6)**1.5 if len(g) < 3e4 else None
            if w is None: xy = g.reshape(*s.n, 3)[:, :, 0, :2].reshape(-1, 2); w = 1/(((xy[:, None]-u[None])**2).sum(-1)+1e-6)**1.5; h = np.repeat((w@z)/w.sum(1), s.n[2])
            lo, hi = u.min(0), u.max(0); out = np.maximum(np.maximum(lo-g[:, :2], g[:, :2]-hi), 0); q = np.abs(g[:, 2]-h)-.0021; best = np.minimum(best, np.hypot(np.linalg.norm(out, axis=1), np.maximum(q, 0))+np.minimum(q, 0)*(out.sum(1) == 0)); s.height = lambda x, y: float(h.reshape(s.n)[int((x-s.lo[0])/cell), int((y-s.lo[1])/cell), 0])
        s.d = best.reshape(s.n)
    def __call__(s, P):
        q = np.clip((P-s.lo)/s.cell, 0, s.n-1.001); i = q.astype(int); f = q-i; o = 0
        for a in (0, 1):
            for b in (0, 1):
                for c in (0, 1): o = o+s.d[i[:, 0]+a, i[:, 1]+b, i[:, 2]+c]*(f[:, 0] if a else 1-f[:, 0])*(f[:, 1] if b else 1-f[:, 1])*(f[:, 2] if c else 1-f[:, 2])
        return o
LO = A(-.25, -.2, -.25, -.2, -.25, -.2, -.5, -.6, -.5); HI = A(1.6, 1.6, 1.6, 1.6, 1.6, 1.6, 1.7, .7, 1.1); RAD = dict(index=.0100, middle=.0104, ring=.0096, thumb=.0108); SLEEVE = .040
def closest(a, b, c, d):
    u, v = b-a, d-c; t = np.linspace(0, 1, 6)[:, None]; P, Q = a+u*t, c+v*t; return np.linalg.norm(P[:, None]-Q[None], axis=-1).min()
def solve(name, sdf, at, B, x0, want=(1, 1, 1, 1, .6), elbow=(.33, -.50, 0), poses=None, flip=1, extra=None, comfort=1., seed=1, seconds=40, free=(.012, .5), arm=True, spin=None):
    """x: 9 of the fingers, 3 where the hand lies on `at`, 3 how it is turned away from B. spin: axis the hand may turn around while held, and how far"""
    at = A(*at); x0 = np.concatenate([x0, np.zeros(3)]).astype(float); rng = np.random.default_rng(seed); E = []
    for p in poses if poses is not None else ALL[name].get('poses', []):
        m = np.array(p).reshape(3, 4); e = m[:, :3].T@(A(*elbow)-m[:, 3]); E.append(e*[flip, 1, 1])
    wr = H.o['wrist']; free = A(*[1/.5]*9, *[1/free[0]]*3, *[1/free[1]]*3)
    def bend(x, R):
        out = []
        for e in E:
            best = 9
            for a in ([0] if spin is None else np.linspace(-spin[1], spin[1], 7)):
                S = R if spin is None else rot(spin[0], a)@R; w = S@((wr-x[9:12])*SIZE)+at; g = e-w; g = g/np.linalg.norm(g); best = min(best, math.acos(np.clip(g@S[:, 2], -1, 1)))
            out.append(best)
        return out
    def f(x, full=False):
        V = H.pose(x[:9]); R = B@rv(x[12:15]); P = (V-x[9:12])@R.T*SIZE+at; d = sdf(P); sink = np.minimum(d+GIVE, 0); e = (sink**2).sum()*60+np.minimum(d+.004, 0).min()**2*200; t = []
        for q, w in zip(H.pads, want): near = np.sort(d[q]); k = len(near)//4; g = np.maximum(near[:k], 0).mean(); t.append(near[0]); e += w*(g**2*12+max(near[0], 0)**2*20)
        L = H.lines; T = L['thumb']
        for n in ('index', 'middle', 'ring'):
            for k in (0, 1, 2): e += max(RAD['thumb']+RAD[n]-.0015-min(closest(T[1], T[2], L[n][k], L[n][k+1]), closest(T[2], T[3], L[n][k], L[n][k+1])), 0)**2*40
        e += 4e-5*(((x-x0)*free)**2).sum()+(np.maximum(LO-x[:9], 0)**2+np.maximum(x[:9]-HI, 0)**2).sum(); e += 3e-5*((x[0]-x[2])**2+(x[2]-x[4])**2+(x[1]-x[3])**2+(x[3]-x[5])**2); b = bend(x, R)
        for q, el in zip(b, E): e += comfort*.004*max(q-.45, 0)**2
        if arm and E:
            w = R@((wr-x[9:12])*SIZE)+at
            for el in E: g = el-w; g /= np.linalg.norm(g); e += (np.maximum(SLEEVE-sdf(w+g*np.array([.015, .04, .07])[:, None]), 0)**2).sum()*3
        if extra: e += extra(x, P, d, R)
        return (e, P, d, t, b) if full else e
    sc = A(*[.25]*9, *[.010]*3, *[.2]*3); best = None; runs = 5
    for r in range(runs):
        x = x0+(rng.normal(size=15)*sc*1.0 if r or seed > 1 else 0); v = f(x); s = 1.; end = time.time()+seconds/runs
        while time.time() < end and s > 1e-4:
            y = x+rng.normal(size=15)*sc*s*(rng.random(15) < .4); w = f(y)
            if w < v: x, v, s = y, w, min(s*1.35, 1.5)
            else: s *= .985
        if best is None or v < best[1]: best = (x, v)
    x = best[0]; e, P, d, t, b = f(x, True); R = B@rv(x[12:15]); q = lambda v: [round(float(k), 4) for k in v]
    print(f'FIT {name}:{seed} cost {e*1e4:.2f}  deepest {d.min()*1000:.1f} mm  gaps '+' '.join(f'{n} {k*1000:.1f}' for n, k in zip([*FINGERS, 'palm'], t))+'  wrist '+' '.join('%.0f' % math.degrees(k) for k in b))
    return dict(cost=e, at=q(at), basis=[q(R[:, i]) for i in range(3)], index=q(x[0:2]), middle=q(x[2:4]), ring=q(x[4:6]), thumb=q(x[6:9]), hold=q(x[9:12]))
FIST = [1.1, .8, 1.1, .8, 1.1, .8, .7, .1, .4]
def about(r, d=.0): return [-.021-r/SIZE, d, -.075]          # what lies on the origin when something round of this radius is in the fist
# ---- the things
def tankard(**k):
    at = (.099, .096, 0); return solve('tankard', Shape('tankard', at), at, rot([0, 1, 0], .5), FIST+about(.010), want=(1, 1, .7, .8, .4), **k)
def teacup(**k):
    at = (.086, .052, 0); return solve('teacup', Shape('teacup', at), at, rot([0, 1, 0], .4), [1.2, .9, 1.1, .8, 1.0, .7, .5, .1, .5]+about(.008), want=(1, 1, .3, 1, .1), **k)
def can(**k):
    at = (0, .112, .138); return solve('can', Shape('can', at), at, basis([1, 0, .2], [0, 1, -.15]), FIST+about(.011), elbow=(.38, -.60, 0), want=(1, 1, 1, .8, .6), **k)
def rod(**k):
    at = (0, .215, 0); return solve('rod', Shape('rod', at, ['Rod']), at, np.eye(3), FIST+about(.014), spin=([0, 1, 0], 1.4), **k)
def pipe(**k):
    at = (0, -.066, -.533); return solve('pipe', Shape('pipe', at, ['Bowl', 'Stem']), at, basis([1, 0, 0], [0, 1, .1]), [.8, .6, .8, .6, .8, .6, .6, .1, .3]+about(.031), spin=([0, 1, 0], .8), **k)
def stick(way, x0, thing, at, parts=None, want=(1, .3, 0, 1, 0), **k):
    """a stick along Z whose end at -Z points `way` in the hand (back, thumb, wrist)"""
    w = unit(way); z = -w; x = A(1, 0, 0)-z*z[0]; x /= np.linalg.norm(x); B = np.stack([x, np.cross(z, x), z], 1).T
    def extra(q, P, d, R):          # thumb and index finger press from opposite sides
        i, t = [P[H.pads[n]][np.argsort(d[H.pads[n]])[:6]].mean(0) for n in (0, 3)]; u, v = [c[:2]/max(np.linalg.norm(c[:2]), 1e-6) for c in (i, t)]; return .0006*(1+u@v)+.5*max(abs(i[2]-t[2])-.007, 0)**2
    return B, extra
def joint(**k):
    at = (0, 0, -.036); B, extra = stick((-.35, -.93, -.05), 0, 'joint', at); B = rot([0, 0, 1], .6)@B; return solve('joint', Shape('joint', at), at, B, [.75, .6, .55, .5, .45, .45, .7, -.1, .4, -.048, .034, -.128], want=(1, .0, 0, 1, 0), extra=extra, spin=([0, 0, 1], 1.6), arm=False, free=(.02, .8), **k)
def wand(**k):
    # like a baton: its end in the palm, out between the pads of thumb and index finger
    poses = [[1, 0, 0, .21, 0, .966, -.259, -.21, 0, .259, .966, -.42], [.966, 0, -.259, .16, 0, 1, 0, -.16, .259, 0, .966, -.46]]
    at = (0, 0, -.030); B, extra = stick((-.06, .42, -.90), 0, 'wand', at); B = rot([0, 0, 1], .6)@B; return solve('wand', Shape('wand', at), at, B, [.55, .7, .95, .9, 1.1, .9, .8, -.1, .3, -.042, .026, -.120], want=(1, .7, .4, 1, .3), extra=extra, spin=([0, 0, 1], .5), poses=poses, free=(.02, .6), **k)
def pad(P, d, n): q = np.nonzero(H.pads[n])[0]; return P[q[np.argsort(d[q])[:8]]].mean(0)
def front(z, x1, B=None):
    "the thumb lies before it and well over its edge, the fingers behind it"
    def extra(x, P, d, R):
        t = pad(P, d, 3); return 2*max(z+.006-t[2], 0)**2+2*max(t[0]-x1, 0)**2+sum(2*max(P[H.pads[n]].mean(0)[2]-z+.006, 0)**2 for n in (0, 1, 2))
    return extra
FLAT = [.05, .05, .05, .05, .05, .05, .55, -.1, .2]
def letter(**k):
    at = (.082, -.060, 0); f = Shape('letter', at, ['none'], paper='Sheet'); return solve('letter', f, at, basis([0, 0, -1], [-.55, .85, 0]), FLAT+[-.030, .030, -.125], want=(1, 1, .8, 1, 0), arm=False, extra=front(f.height(.08, -.06), .082), **k)
def book(**k):
    at = (.170, -.075, -.012); poses = [[1, 0, 0, 0, 0, .87, -.5, -.18, 0, .5, .87, -.42]]; return solve('book', Shape('book', at, ['none'], boxes=[(A(.09, 0, -.0115), A(.099, .134, .0145))]), at, basis([0, 0, -1], [-.45, .9, 0]), [.05, .05, .05, .05, .05, .05, .9, -.1, .2, -.040, .030, -.115], want=(1, 1, .8, 1, 0), arm=False, poses=poses, extra=front(.0, .172), **k)
def neck(**k):
    # the left hand, worked out as a right one in the mirror: from below, the thumb behind the neck, the fingertips on the strings
    at = (.012, .66, .034)
    def extra(x, P, d, R):
        e = 2*max(pad(P, d, 3)[2]-.022, 0)**2+.3*max(R[1, 1]+.8, 0)**2*.01
        for n in (0, 1, 2): t = pad(P, d, n); e += 2*max(.047-t[2], 0)**2+1*max(abs(t[0]+.004)-.012, 0)**2
        return e
    return solve('lute', Shape('lute', at, flip=-1), at, basis([.75, 0, .65], [0, -1, 0]), [.6, .9, .6, .9, .6, .9, .9, .1, .3, -.050, .0, -.085], want=(1, 1, 1, 1, .1), elbow=(-.33, -.5, 0), flip=-1, extra=extra, free=(.02, .6), **k)
def below(**k):
    # the same hand for the wizard others see: his lute turns away from him and hangs before his belly, so the wrist comes from below and behind.
    # He holds it at its real size, so his hand is as large as it is. The pose is that of WizardHeld.AT
    global SIZE; SIZE = 1.; at = (.0, .58, .034); r = [math.radians(v) for v in LUTE[1]]; M = rot([0, 1, 0], r[1])@rot([1, 0, 0], r[0])@rot([0, 0, 1], r[2]); pose = np.column_stack([M, LUTE[0]]).reshape(-1).tolist()
    def extra(x, P, d, R):
        e = 2*max(pad(P, d, 3)[2]-.022, 0)**2
        for n in (0, 1, 2): t = pad(P, d, n); e += 2*max(.047-t[2], 0)**2+1*max(abs(t[0]+.004)-.012, 0)**2
        return e
    return solve('lute', Shape('lute', at, flip=-1), at, basis([-.85, 0, .5], [0, 1, 0]), [.7, .9, .7, .9, .7, .9, .8, .1, .3, -.045, .0, -.085], want=(1, 1, 1, 1, .0), elbow=(-.29, -.30, -.04), poses=[pose], flip=-1, extra=extra, free=(.02, .6), comfort=2., **k)
LUTE = (.09, -.44, -.29), (-12, 178, -52)
def strum(**k):
    at = (-.012, .15, .056); return solve('lute', Shape('lute', at), at, basis([.0, .0, 1], [.5, .85, 0]), [.45, .5, .45, .5, .45, .5, .4, .2, .1, -.050, .01, -.150], want=(.6, .6, .6, .3, 0), spin=([0, 0, 1], .5), **k)
if __name__ == '__main__':
    n, seed, sec = (sys.argv[sys.argv.index('--')+1:]+['1', '40'])[:3]; r = globals()[n](seed=int(seed), seconds=float(sec)); json.dump(r, open(os.path.join(HERE, f'isolated/fit_{n}_{seed}.json'), 'w'))
