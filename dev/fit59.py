# Fits the slim wizard's hand (hand59.py) to the real shape of a thing (isolated/held59.json, from dump59.gd): the pads touch, nothing sinks
# in by more than the flesh gives, thumb and fingers do not cross, and the wrist stays straight for the elbow both at rest and in use.
# Above all the hand stays close to the shape a hand has when it holds such a thing (x0 of each): fingers side by side, bent alike. Left to
# themselves they reach the same places like tentacles, which is what the user saw. look59.py draws what came out.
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
    def __init__(s, name, at, parts=None, flip=1, reach=(.115, .125, .125), cell=.0025, boxes=(), paper=None, full=None):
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
            lo, hi = u.min(0), u.max(0); out = np.maximum(np.maximum(lo-g[:, :2], g[:, :2]-hi), 0); q = np.abs(g[:, 2]-h)-.0040; best = np.minimum(best, np.hypot(np.linalg.norm(out, axis=1), np.maximum(q, 0))+np.minimum(q, 0)*(out.sum(1) == 0)); s.height = lambda x, y: float(h.reshape(s.n)[int((x-s.lo[0])/cell), int((y-s.lo[1])/cell), 0])
        if full: best = np.minimum(full(g), .06)          # a hollow thing, taken as if it were not
        s.d = best.reshape(s.n)
    def __call__(s, P):
        q = np.clip((P-s.lo)/s.cell, 0, s.n-1.001); i = q.astype(int); f = q-i; o = 0
        for a in (0, 1):
            for b in (0, 1):
                for c in (0, 1): o = o+s.d[i[:, 0]+a, i[:, 1]+b, i[:, 2]+c]*(f[:, 0] if a else 1-f[:, 0])*(f[:, 1] if b else 1-f[:, 1])*(f[:, 2] if c else 1-f[:, 2])
        return o
LO = A(-.15, -.05, -.15, -.05, -.15, -.05, -.3, -.6, -.2, 0); HI = A(1.6, 1.75, 1.6, 1.75, 1.6, 1.75, 1.1, .6, .9, .17); RAD = dict(index=.0100, middle=.0104, ring=.0098, thumb=.0112); SLEEVE = .040
def closest(a, b, c, d):
    u, v = b-a, d-c; t = np.linspace(0, 1, 6)[:, None]; P, Q = a+u*t, c+v*t; return np.linalg.norm(P[:, None]-Q[None], axis=-1).min()
def solve(name, sdf, at, B, x0, want=(1, 1, 1, 1, .6), elbow=(.33, -.50, 0), poses=None, flip=1, extra=None, comfort=1., seed=1, seconds=40, free=(.010, .35), arm=True, spin=None, loose=(.28, .35), firm=1.):
    """x: 10 of the fingers (see Hand.bones), 3 where the hand lies on `at`, 3 how it is turned away from B. spin: axis the hand may turn around while held, and how far.
    free: how far place and turn may go from where they start; loose: the same for fingers and thumb, in radians; firm: how much all that counts"""
    at = A(*at); x0 = np.concatenate([x0, np.zeros(3)]).astype(float); assert len(x0) == 16; rng = np.random.default_rng(seed); E = []
    for p in poses if poses is not None else ALL[name].get('poses', []):
        m = np.array(p).reshape(3, 4); e = m[:, :3].T@(A(*elbow)-m[:, 3]); E.append(e*[flip, 1, 1])
    wr = H.o['wrist']; tight = A(*[1/loose[0]]*6, *[1/loose[1]]*3, 1/.05, *[1/free[0]]*3, *[1/free[1]]*3)
    def bend(x, R):
        out = []
        for e in E:
            best = 9
            for a in ([0] if spin is None else np.linspace(-spin[1], spin[1], 9)):
                S = R if spin is None else rot(spin[0], a)@R; w = S@((wr-x[10:13])*SIZE)+at; g = e-w; g = g/np.linalg.norm(g); best = min(best, math.acos(np.clip(g@S[:, 2], -1, 1)))
            out.append(best)
        return out
    def f(x, full=False):
        V = H.pose(x[:10]); R = B@rv(x[13:16]); P = (V-x[10:13])@R.T*SIZE+at; d = sdf(P); e = (np.minimum(d+GIVE, 0)**2).sum()*80+np.minimum(d+.0025, 0).min()**2*400; t = []
        for q, w in zip(H.pads, want): near = np.sort(d[q]); k = len(near)//4; g = np.maximum(near[:k], 0).mean(); t.append(near[0]); e += w*(g**2*16+max(near[0], 0)**2*30)
        L = H.lines; T = L['thumb']
        for n in ('index', 'middle', 'ring'):
            for k in (0, 1, 2): e += max(RAD['thumb']+RAD[n]-.001-min(closest(T[1], T[2], L[n][k], L[n][k+1]), closest(T[2], T[3], L[n][k], L[n][k+1])), 0)**2*60
        # tips must not go into the palm
        for n in ('index', 'middle', 'ring'): e += max(L[n][3][0]+.018, 0)**2*20 if L[n][3][2] > -.09 else 0
        e += firm*2.5e-5*(((x-x0)*tight)**2).sum()+5*(np.maximum(LO-x[:10], 0)**2+np.maximum(x[:10]-HI, 0)**2).sum()
        u = (x-x0)[:6]; e += firm*2e-3*((u[0]-u[2])**2+(u[2]-u[4])**2+(u[1]-u[3])**2+(u[3]-u[5])**2); b = bend(x, R)
        for q in b: e += comfort*.004*max(q-.35, 0)**2
        if arm and E:
            w = R@((wr-x[10:13])*SIZE)+at
            for el in E: g = el-w; g /= np.linalg.norm(g); e += (np.maximum(SLEEVE-sdf(w+g*np.array([.015, .04, .07])[:, None]), 0)**2).sum()*3
        if extra: e += extra(x, P, d, R)
        return (e, P, d, t, b) if full else e
    # CMA-ES: a cloud of tries that takes the shape of the valley it is in
    sc = A(*[.15]*9, .03, *[.008]*3, *[.15]*3); best = None; runs = 2; n = 16; lam = 18; mu = 9; w_ = np.log(mu+.5)-np.log(np.arange(1, mu+1)); w_ /= w_.sum(); mue = 1/(w_**2).sum(); cc = (4+mue/n)/(n+4+2*mue/n); cs = (mue+2)/(n+mue+5); c1 = 2/((n+1.3)**2+mue); cm = min(1-c1, 2*(mue-2+1/mue)/((n+2)**2+mue)); ds = 1+2*max(0, math.sqrt((mue-1)/(n+1))-1)+cs; chi = math.sqrt(n)*(1-1/(4*n)+1/(21*n*n))
    for r in range(runs):
        m = x0+(rng.normal(size=n)*sc*.45 if r or seed > 1 else 0); s = .4; C = np.eye(n); pc = np.zeros(n); ps = np.zeros(n); end = time.time()+seconds/runs; g = 0
        while time.time() < end and s > 2e-4:
            ev, Q = np.linalg.eigh((C+C.T)/2); D_ = np.sqrt(np.maximum(ev, 1e-14)); y = rng.normal(size=(lam, n))*D_@Q.T; X = m+s*y*sc; v = np.array([f(q) for q in X]); o = np.argsort(v)[:mu]; yw = w_@y[o]; m = m+s*yw*sc; g += 1
            if best is None or v[o[0]] < best[1]: best = (X[o[0]], v[o[0]])
            ps = (1-cs)*ps+math.sqrt(cs*(2-cs)*mue)*(Q@((Q.T@yw)/D_)); h = np.linalg.norm(ps)/math.sqrt(1-(1-cs)**(2*g)) < (1.4+2/(n+1))*chi; pc = (1-cc)*pc+h*math.sqrt(cc*(2-cc)*mue)*yw; C = (1-c1-cm)*C+c1*np.outer(pc, pc)+cm*(y[o].T*w_)@y[o]; s *= math.exp(min((cs/ds)*(np.linalg.norm(ps)/chi-1), 1))
    x = best[0]; e, P, d, t, b = f(x, True); R = B@rv(x[13:16]); q = lambda v: [round(float(k), 4) for k in v]
    print(f'FIT {name}:{seed} tries {g*lam} cost {e*1e4:.2f}  deepest {d.min()*1000:.1f} mm  gaps '+' '.join(f'{n} {k*1000:.1f}' for n, k in zip([*FINGERS, 'palm'], t))+'  wrist '+' '.join('%.0f' % math.degrees(k) for k in b)+'  bends '+' '.join('%.1f' % k for k in x[:9]))
    return dict(thing=name, flip=flip, cost=e, at=q(at), basis=[q(R[:, i]) for i in range(3)], index=q(x[0:2]), middle=q(x[2:4]), ring=q(x[4:6]), thumb=q(x[6:9]), close=round(float(x[9]), 4), hold=q(x[10:13]))
FIST = [1.25, 1.25, 1.3, 1.25, 1.35, 1.25, .75, .1, .45, .13]
def about(r, d=.0): return [-.018-r/SIZE, d, -.072]          # what lies on the origin when something round of this radius is in the fist
# ---- the things
def tankard(**k):
    # a fist around the handle, the thumb over its shoulder
    at = (.1095, .088, -.0016); return solve('tankard', Shape('tankard', at), at, rot([0, 1, 0], .75), FIST[:6]+[.95, -.05, .55, .13]+about(.010), want=(1, 1, .8, 1.2, .8), loose=(.28, .3), **k)
def teacup(**k):
    # as the tankard: three fingers through the handle, the thumb over its shoulder
    at = (.1015, .052, 0); return solve('teacup', Shape('teacup', at, reach=(.115, .125, .125), cell=.002), at, rot([0, 1, 0], .75), FIST[:6]+[.95, -.05, .55, .15]+about(.007), want=(1, 1, .8, 1.2, .8), loose=(.28, .3), **k)
def glass(**k):
    # around a glass of water: all fingers side by side, the thumb across from them
    at = (0, .058, 0); return solve('glass', Shape('glass', at, ['none'], full=lambda g: (lambda r: np.maximum(np.hypot(g[:, 0], g[:, 2])-r, np.maximum(g[:, 1]-.119, -g[:, 1])))(.0305+.0085*np.clip(g[:, 1]/.118, 0, 1)**1.4)), at, basis([.95, 0, .32], [0, 1, 0]), [.72, .62, .72, .62, .72, .62, .62, .1, .30, .12]+about(.034), spin=([0, 1, 0], .9), **k)
def can(**k):
    at = (0, .112, .138); return solve('can', Shape('can', at), at, basis([1, 0, .3], [0, 1, -.15]), FIST+about(.011), elbow=(.38, -.60, 0), want=(1, 1, 1, .8, .9), **k)
def rod(**k):
    at = (0, .215, 0); return solve('rod', Shape('rod', at, ['Rod']), at, basis([.92, 0, .39], [-.27, .72, .64]), [.85, .95, .95, .95, 1.05, .95, .5, .1, .2, .10, -.037, .008, -.060], spin=([0, 1, 0], 1.4), want=(1, 1, 1, 1, .6), free=(.02, .5), **k)
def pipe(**k):
    at = (0, -.066, -.533); return solve('pipe', Shape('pipe', at, ['Bowl', 'Stem']), at, basis([1, 0, 0], [0, 1, .1]), [.8, .6, .8, .6, .8, .6, .6, .1, .3, .10]+about(.031), spin=([0, 1, 0], .8), **k)
def stick(way):
    """a stick along Z whose end at -Z points `way` in the hand (back, thumb, wrist)"""
    w = unit(way); z = -w; x = A(1, 0, 0)-z*z[0]; x /= np.linalg.norm(x); B = np.stack([x, np.cross(z, x), z], 1).T
    def extra(q, P, d, R):          # thumb and index finger press from opposite sides
        i, t = [P[H.pads[n]][np.argsort(d[H.pads[n]])[:6]].mean(0) for n in (0, 3)]; u, v = [c[:2]/max(np.linalg.norm(c[:2]), 1e-6) for c in (i, t)]; return .0006*(1+u@v)+.5*max(abs(i[2]-t[2])-.006, 0)**2
    return B, extra
def joint(**k):
    # between the pads of thumb and index finger, which reach up to it nearly straight, so that the hand stays below and beside it at the lips;
    # the other two stand off, each a little straighter than the one before
    at = (0, 0, -.034); B, extra = stick((-.12, -.99, -.05)); return solve('joint', Shape('joint', at), at, B, [.80, .55, .52, .50, .34, .42, .70, .05, .20, .02, -.056, .010, -.098], want=(1.5, 0, 0, 1.5, 0), extra=extra, spin=([0, 0, 1], 1.6), arm=False, free=(.02, .4), loose=(.15, .3), firm=2., elbow=(.36, -.52, 0), **k)
def wand(**k):
    # like a baton: its end in the palm, slanting out of the fist, the thumb laid along it and opposite the index finger. The thumb is up and the
    # back of the hand to the right, and it has to stay so: left to a straight wrist, the hand ends up lying on top or even upside down
    poses = [[1, 0, 0, .19, 0, .985, -.174, -.20, 0, .174, .985, -.46], [1, 0, 0, .16, 0, 1, 0, -.17, 0, 0, 1, -.54]]
    slant = math.radians(float(os.environ.get('SLANT', 42))); at = (0, 0, .015); B, grip = stick((-.08, math.sin(slant), -math.cos(slant))); B = rot([0, 0, 1], .35)@B
    def extra(x, P, d, R): return .0012*(1+(lambda u, v: u@v)(*[(lambda c: c[:2]/max(np.linalg.norm(c[:2]), 1e-6))(P[H.pads[n]][np.argsort(d[H.pads[n]])[:6]].mean(0)) for n in (0, 3)]))+2*max(P[H.pads[3]].mean(0)[2]+.012, 0)**2
    return solve('wand', Shape('wand', at), at, B, [.95, .95, 1.15, 1.15, 1.25, 1.15, .45, .15, .15, .13, -.034, .004, -.066], want=(1.2, 1, .8, 1.6, .6), poses=poses, extra=extra, elbow=(.32, -.30, .04), free=(.012, .15), loose=(.3, .35), **k)
def pad(P, d, n): q = np.nonzero(H.pads[n])[0]; return P[q[np.argsort(d[q])[:8]]].mean(0)
def clamp(z, x1, x2=9):
    "a leaf held by its side: the thumb flat on its front, all fingers flat behind it"
    def extra(x, P, d, R):
        t = P[H.pads[3]].mean(0); e = 3*max(z+.004-t[2], 0)**2+2*max(t[0]-x1, 0)**2
        for n in (0, 1, 2): q = P[H.pads[n]]; e += 3*max(q[:, 2].max()-z+.002, 0)**2+.8*np.ptp(q[:, 2])**2+2*max(q[:, 0].mean()-x2, 0)**2
        return e
    return extra
LEAF = [1.15, .20, 1.15, .22, 1.15, .24, 1.05, .10, .10, .10]
def letter(**k):
    # by its lower right corner: the hand comes from below, fingers up behind it, the thumb before it
    at = (.086, -.070, 0); f = Shape('letter', at, ['none'], paper='Sheet'); return solve('letter', f, at, basis([.55, .10, -.80], np.cross(unit([.35, -.92, .15]), unit([.55, .10, -.80]))), [.55, .25, .55, .25, .55, .25, 1.15, .05, .20, .08, -.034, .014, -.098], want=(1, 1, .8, 1, 0), extra=clamp(f.height(.08, -.07), .082), free=(.02, .4), arm=False, **k)
BOOK = [1, 0, 0, 0, 0, .988, .156, -.01, 0, -.156, .988, -.222]          # where the Grimoire is while it is read
def book(**k):
    # as the letter, for it is held upright and close: the hands come from below, or the elbows would stand out
    at = (.184, -.080, -.012); return solve('book', Shape('book', at, ['none'], boxes=[(A(.09, 0, -.0115), A(.099, .134, .0145))]), at, basis([.62, .30, -.72], np.cross(unit([.62, -.72, .24]), unit([.62, .30, -.72]))), [.70, .10, .70, .10, .70, .10, 1.0, .05, .15, .10, -.036, .012, -.070], want=(1, 1, .8, 1, .2), poses=[BOOK], extra=clamp(.0, .172, .150), free=(.02, .3), arm=False, comfort=2., **k)
def neck(**k):
    # the left hand, worked out as a right one in the mirror: it lies below the neck, palm up, the thumb behind; the fingers come around the far
    # edge and down onto the strings
    at = (0, .66, .020)
    def extra(x, P, d, R):
        e = 6*max(pad(P, d, 3)[2]-.030, 0)**2
        for n in (0, 1, 2): t = pad(P, d, n); e += 3*max(.045-t[2], 0)**2+2*max(abs(t[0]+.010)-.012, 0)**2
        return e
    return solve('lute', Shape('lute', at, flip=-1), at, basis([-.35, 0, -.94], [0, 1, 0]), [.75, 1.1, .75, 1.1, .75, 1.1, .5, .0, .3, .06, -.050, .0, -.066], want=(1, 1, 1, .8, .4), elbow=(-.33, -.5, 0), flip=-1, extra=extra, free=(.03, .7), **k)
def below(**k):
    # the same hand for the wizard others see: his lute turns away from him and hangs before his belly, so the wrist comes from below and behind.
    # He holds it at its real size, so his hand is as large as it is. The pose is that of WizardHeld.AT
    global SIZE; SIZE = 1.; at = (.0, .58, .034); r = [math.radians(v) for v in LUTE[1]]; M = rot([0, 1, 0], r[1])@rot([1, 0, 0], r[0])@rot([0, 0, 1], r[2]); pose = np.column_stack([M, LUTE[0]]).reshape(-1).tolist()
    def extra(x, P, d, R):
        e = 2*max(pad(P, d, 3)[2]-.022, 0)**2
        for n in (0, 1, 2): t = pad(P, d, n); e += 2*max(.047-t[2], 0)**2+1*max(abs(t[0]+.004)-.012, 0)**2
        return e
    return solve('lute', Shape('lute', at, flip=-1), at, basis([-.85, 0, .5], [0, 1, 0]), [.7, .9, .7, .9, .7, .9, .8, .1, .3, .05, -.045, .0, -.085], want=(1, 1, 1, 1, .0), elbow=(-.29, -.30, -.04), poses=[pose], flip=-1, extra=extra, free=(.02, .6), comfort=2., **k)
LUTE = (.09, -.44, -.29), (-12, 178, -52)
def strum(**k):
    at = (-.012, .15, .056); return solve('lute', Shape('lute', at), at, basis([.0, .0, 1], [.5, .85, 0]), [.45, .5, .45, .5, .45, .5, .4, .2, .1, .03, -.050, .01, -.150], want=(.6, .6, .6, .3, 0), spin=([0, 0, 1], .5), **k)
if __name__ == '__main__':
    n, seed, sec = (sys.argv[sys.argv.index('--')+1:]+['1', '40'])[:3]; r = globals()[n](seed=int(seed), seconds=float(sec)); json.dump(r, open(os.path.join(HERE, f'isolated/fit_{n}_{seed}.json'), 'w'))
