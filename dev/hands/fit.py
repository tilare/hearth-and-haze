# Finds how the wizard's whole hand holds a thing. Every digit only closes along the poses of the artist who made the hand, so nothing
# can come out that a hand does not do; where the hand lies and how far each digit closes is searched: pads touch, nothing sinks in, and the
# wrist stays straight for an arm with a real elbow, at rest and in use. blender --background --python fit.py -- <name> <seconds> <seed>
import sys, os, math, json, time; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, '..')]; sys.dont_write_bytecode = True
import numpy as np, wizhand as Z, fit59 as F5
from mathutils import Matrix, Quaternion
SIZE, WRIST, FORE, UPPER = .78, .016, .350, .385; A = lambda *a: np.array(a, float); OUT = os.path.join(HERE, '..', 'isolated'); S0, HANGS = A(.20, -.30, .08), A(.45, -1, .15)
h = Z.build(); DIG = {f: [Z.I[f'{f}_{q}_R'] for q in ('Metacarpal', 'Proximal', 'Intermediate', 'Distal', 'Tip') if f'{f}_{q}_R' in Z.I] for f in Z.FN}; QU = {n: [Matrix(r.tolist()).to_quaternion() for r in R] for n, R in Z.POSE.items()}
near = h['V'][:, 2] < .004; near[~near] = False; V0, W0, NAIL = h['V'][near], h['W'][near], h['nail'][near]; small = dict(h, V=V0, W=W0)
def normals():
    n = np.zeros_like(h['V']); f = h['F']; c = np.cross(h['V'][f[:, 2]]-h['V'][f[:, 0]], h['V'][f[:, 3]]-h['V'][f[:, 1]]); [np.add.at(n, f[:, k], c) for k in range(4)]; return (n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12))[near]
N0 = normals(); N0 *= np.sign((N0*[1, 0, 0]*(V0-V0.mean(0))).sum())
PAD = [(W0[:, DIG[f][-2:]].sum(1) > .5) & (N0[:, 0] < (-.3 if f != 'Thumb' else -.1)) & ~NAIL for f in Z.FN]; PAD.append((W0[:, [i for f in Z.FN for i in DIG[f][1:]]].sum(1) < .2) & (N0[:, 0] < -.5))
def along(path, i, t): t = min(max(t, 0), len(path)-1.0001); k = int(t); return QU[path[k]][i].slerp(QU[path[k+1]][i], t-k)
def quats(g, x): return {i: along(g['paths'][k], i, x[k]) for k, f in enumerate(Z.FN) for i in DIG[f]}
def matrices(q): R = np.array([np.eye(3)]*len(Z.names)); [R.__setitem__(i, np.array(v.to_matrix())) for i, v in q.items()]; return R
def unit(a): return a/np.linalg.norm(a)
def elbow(w, s):
    f, u = FORE*SIZE, UPPER*SIZE; v = s-w; d = np.linalg.norm(v); far = min(max(d, .05), (f+u)*.985); v = v/d; a = (f*f-u*u+far*far)/(2*far); p = HANGS-v*(HANGS@v); return w+v*a+unit(p)*math.sqrt(max(f*f-a*a, 0))
WRAP = ['Default pose', 'Grip 5', 'Grip 4', 'Grip 3', 'Grip 2', 'Grip 1', 'Grip']; PINCH = ['Pinch Flat', 'Pinch Tight', 'Hold', 'Grip']; REST = ['Pinch Flat', 'Grip 3', 'Grip']
G = dict(
    tankard=dict(at=(.099, .088, -.0016), B=F5.rot([0, 1, 0], .55), hold=[-.030, .002, -.074], x0=[5.0, 5.0, 5.0, 5.0, 4.2], paths=[WRAP]*5, want=(1, 1, 1, .7, .8, .6), place=.010, turn=.35),
    pipe=dict(parts=['Bowl', 'Stem'], at=(0, -.066, -.533), B=F5.basis([1, 0, 0], [0, 1, .1]), hold=[-.056, .024, -.058], x0=[3.2, 3.2, 3.2, 3.2, 2.2], paths=[WRAP]*5, want=(1, 1, 1, .8, 1, .6), spin=([0, 1, 0], .8), place=.008, turn=.25),
    joint=dict(at=(0, 0, -.034), B=F5.stick((-.12, -.99, -.05))[0], hold=[-.052, .030, -.088], x0=[1.8, .75, .6, .5, 1.8], paths=[PINCH, REST, REST, REST, PINCH], want=(1.5, 0, 0, 0, 1.5, 0), spin=([0, 0, 1], 1.6), alike=.3, place=.014, turn=.35),
    wand=dict(at=(0, 0, .015), B=F5.rot([0, 0, 1], .30)@F5.stick((-.05, math.sin(.95), -math.cos(.95)))[0], hold=[-.029, .006, -.068], x0=[4.6, 5.2, 5.3, 5.4, 4.4], paths=[WRAP]*5, want=(1.2, 1.2, 1, .6, 1.2, .5), alike=14, place=.014, turn=.16, poses=[[1, 0, 0, .19, 0, .985, -.174, -.20, 0, .174, .985, -.46], [1, 0, 0, .16, 0, 1, 0, -.17, 0, 0, 1, -.54]]))
def solve(name, seconds, seed):
    g = G[name]; at = A(*g['at']); sdf = F5.Shape(name, g['at'], g.get('parts')); rng = np.random.default_rng(seed); E = [np.array(p).reshape(3, 4) for p in g.get('poses') or F5.ALL[name].get('poses', [])]; x0 = np.concatenate([g['x0'], g['hold'], [0, 0, 0]]).astype(float); sc = A(*[.5]*5, *[.005]*3, *[.12]*3); top = [len(p)-1 for p in g['paths']]
    def f(x, out=False):
        P0 = Z.pose(small, matrices(quats(g, x))); R = g['B']@F5.rv(x[8:11]); P = (P0-x[5:8])@R.T*SIZE+at; d = sdf(P); e = (np.minimum(d+.0012, 0)**2).sum()*90+np.minimum(d+.0022, 0).min()**2*500; t = []
        for q, w in zip(PAD, g['want']): n = np.sort(d[q]); k = max(len(n)//4, 2); t.append(n[0]); e += w*(np.maximum(n[:k], 0).mean()**2*16+max(n[0], 0)**2*40)
        c = x[:4]; e += g.get('alike', 4)*6e-6*(np.diff(c)**2).sum()+3e-5*(((x-x0)/A(*[2]*5, *[g['place']]*3, *[g['turn']]*3))**2).sum()+1e-3*sum(max(-x[k], 0)**2+max(x[k]-top[k], 0)**2 for k in range(5)); b = []
        for m in E:
            best = 9
            for a in ([0] if not g.get('spin') else np.linspace(-g['spin'][1], g['spin'][1], 9)):
                Q = R if not g.get('spin') else F5.rot(g['spin'][0], a)@R; o = at-0; w = Q@((A(0, 0, WRIST)-x[5:8])*SIZE)+o; w_ = m[:, :3]@w+m[:, 3]; v = unit(elbow(w_, S0)-w_); best = min(best, math.acos(np.clip(v@(m[:, :3]@Q[:, 2]), -1, 1)))
            b.append(best); e += .004*max(best-.35, 0)**2
        return (e, d, t, b) if out else e
    n = 11; lam = 13; mu = 6; w_ = np.log(mu+.5)-np.log(np.arange(1, mu+1)); w_ /= w_.sum(); m = x0+(rng.normal(size=n)*sc*.5 if seed > 1 else 0); s = .6; C = np.ones(n); best = (x0, f(x0)); end = time.time()+seconds
    while time.time() < end and s > .01:
        Y = rng.normal(size=(lam, n))*np.sqrt(C); X = m+s*Y*sc; v = np.array([f(q) for q in X]); o = np.argsort(v)[:mu]; m = m+s*(w_@Y[o])*sc; C = .85*C+.15*(w_@Y[o]**2); better = v[o[0]] < best[1]; s *= 1.06 if better else .975
        if better: best = (X[o[0]], v[o[0]])
    x = best[0]; e, d, t, b = f(x, True); R = g['B']@F5.rv(x[8:11]); print(f'FIT {name}:{seed} cost {e*1e4:.2f} deepest {d.min()*1000:.1f} mm gaps '+' '.join('%.1f' % (k*1000) for k in t)+'  wrist '+' '.join('%.0f' % math.degrees(k) for k in b)+'  closes '+' '.join('%.2f' % k for k in x[:5]))
    order = [i for f_ in Z.FN for i in DIG[f_]]; q = quats(g, x); flat = lambda q_: [round(float(c), 5) for i in order for c in (q_[i].x, q_[i].y, q_[i].z, q_[i].w)]
    return dict(cost=e, basis=R.T.round(5).tolist(), origin=(at-R@x[5:8]*SIZE).round(5).tolist(), at=list(g['at']), axis=list(g.get('spin', ([0, 1, 0], 0))[0]), play=g.get('spin', (0, .08))[1], closed=flat(q), open=flat({i: QU['Rounded'][i] for i in order}), x=x.round(4).tolist())
def pet():
    # the left hand on the cat: flat, soft, fingers together. Mirrored, for it lies on no thing with a shape of its own
    q = {i: QU['Straight'][i].slerp(QU['Rounded'][i], .42 if 'Thumb' not in Z.names[i] else .55) for f in Z.FN for i in DIG[f]}; o = {i: QU['Straight'][i].slerp(QU['Rounded'][i], .75) for i in q}
    flat = lambda q_: [round(float(c), 5) for f in Z.FN for i in DIG[f] for c in (q_[i].x, -q_[i].y, -q_[i].z, q_[i].w)]
    return dict(cost=0, basis=np.eye(3).tolist(), origin=[-.021*SIZE, 0, .066*SIZE], at=[0, 0, 0], axis=[0, 1, 0], play=0, closed=flat(q), open=flat(o))
if __name__ == '__main__':
    if 'pet' in sys.argv: json.dump(pet(), open(os.path.join(OUT, 'grip_pet_1.json'), 'w')); sys.exit()
    a = sys.argv[sys.argv.index('--')+1:]; json.dump(solve(a[0], float(a[1]), int(a[2])), open(os.path.join(OUT, f'grip_{a[0]}_{a[2]}.json'), 'w'))
