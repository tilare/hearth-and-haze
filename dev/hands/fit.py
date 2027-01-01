# Finds how the wizard's whole hand holds a thing. Every digit only closes along the poses of the artist who made the hand, so nothing
# can come out that a hand does not do; where the hand lies and how far each digit closes is searched: pads touch, nothing sinks in, and the
# wrist stays straight for an arm with a real elbow, at rest and in use. blender --background --python fit.py -- <name> <seconds> <seed>
import sys, os, math, json, time; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, '..')]; sys.dont_write_bytecode = True
import numpy as np, wizhand as Z, things as F5
from mathutils import Matrix, Quaternion
SIZE, WRIST, FORE, UPPER = .78, .016, .265, .300; A = lambda *a: np.array(a, float); OUT = os.path.join(HERE, '..', 'isolated'); S0, HANGS = A(.20, -.30, .08), A(.45, -1, .15)
h = Z.build(); DIG = {f: [Z.I[f'{f}_{q}_R'] for q in ('Metacarpal', 'Proximal', 'Intermediate', 'Distal', 'Tip') if f'{f}_{q}_R' in Z.I] for f in Z.FN}; QU = {n: [Matrix(r.tolist()).to_quaternion() for r in R] for n, R in Z.POSE.items()}
near = h['V'][:, 2] < .004; near[~near] = False; V0, W0, NAIL = h['V'][near], h['W'][near], h['nail'][near]; small = dict(h, V=V0, W=W0)
def normals():
    n = np.zeros_like(h['V']); f = h['F']; c = np.cross(h['V'][f[:, 2]]-h['V'][f[:, 0]], h['V'][f[:, 3]]-h['V'][f[:, 1]]); [np.add.at(n, f[:, k], c) for k in range(4)]; return (n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12))[near]
N0 = normals(); N0 *= np.sign((N0*[1, 0, 0]*(V0-V0.mean(0))).sum())
PAD = [(W0[:, DIG[f][-2:]].sum(1) > .5) & (N0[:, 0] < (-.3 if f != 'Thumb' else -.1)) & ~NAIL for f in Z.FN]; PAD.append((W0[:, [i for f in Z.FN for i in DIG[f][1:]]].sum(1) < .2) & (N0[:, 0] < -.5))
TIP = [W0[:, DIG[f][-2:]].sum(1) > .8 for f in Z.FN]
def along(path, i, t): t = min(max(t, 0), len(path)-1.0001); k = int(t); return QU[path[k]][i].slerp(QU[path[k+1]][i], t-k)
def quats(g, x):
    """every digit along its path; the thumb also goes some of the way (the last number) toward a second pose, for it can close and lie down apart from each other"""
    q = {i: along(g['paths'][k], i, x[k]) for k, f in enumerate(Z.FN) for i in DIG[f]}; t = min(max(x[11], 0), 1)
    for i in DIG['Thumb']: q[i] = q[i].slerp(QU[g.get('thumb', 'Thumb')][i], t)
    return q
def matrices(q): R = np.array([np.eye(3)]*len(Z.names)); [R.__setitem__(i, np.array(v.to_matrix())) for i, v in q.items()]; return R
def unit(a): return a/np.linalg.norm(a)
def elbow(w, s, p_=HANGS, f=FORE*SIZE, u=UPPER*SIZE):
    v = s-w; d = np.linalg.norm(v); far = min(max(d, .05), (f+u)*.985); v = v/d; a = (f*f-u*u+far*far)/(2*far); p = p_-v*(p_@v); return w+v*a+unit(p)*math.sqrt(max(f*f-a*a, 0))
def tilted(up, left, x, y, z, on=0): M = F5.rot([0, 1, 0], math.radians(left))@F5.rot([1, 0, 0], math.radians(up)); return np.column_stack([M, A(x, y, z)-M[:, 2]*on]).ravel().tolist()          # on: how far along itself, FORWARD in player/wand.gd
WRAP = ['Default pose', 'Grip 5', 'Grip 4', 'Grip 3', 'Grip 2', 'Grip 1', 'Grip']; PINCH = ['Pinch Flat', 'Pinch Tight', 'Hold', 'Grip']; REST = ['Pinch Flat', 'Grip 3', 'Grip']
G = dict(
    # a fist: all four fingers through the handle and back around it, the thumb over its shoulder
    tankard=dict(at=(.1095, .102, -.0016), B=F5.rot([0, 1, 0], .55), hold=[-.030, .002, -.072], x0=[5.5, 5.5, 5.5, 5.5, 4.2], up=.3, paths=[WRAP]*5, want=(1.4, 1.4, 1.4, 1.4, 1, 1.4), around=([0, 1, 0], (0, 1, 2, 3), .006), thumb_at=(.096, .157, .002), alike=30, place=.014, turn=.45),
    pipe=dict(parts=['Bowl', 'Stem'], at=(0, -.066, -.533), B=F5.basis([1, 0, 0], [0, 1, .1]), hold=[-.056, .024, -.058], x0=[3.2, 3.2, 3.2, 3.2, 2.2], paths=[WRAP]*5, want=(1, 1, 1, .8, 1, .6), spin=([0, 1, 0], .8), place=.008, turn=.25),
    joint=dict(at=(0, 0, -.0030), clear=.014, B=F5.stick((-.55, -.80, -.25))[0], hold=[-.052, .030, -.088], x0=[1.8, .75, .6, .5, 1.8], paths=[PINCH, REST, REST, REST, PINCH], want=(1.5, 0, 0, 0, 1.5, 0), pinch=0, spin=([0, 0, 1], 1.6), alike=.3, place=.014, turn=.35),
    # as one holds a wand: thumb and index finger pinch it below the bead, the thumb lying along it, three fingers curl around the handle
    wand=dict(at=(0, 0, .057), B=F5.rot([0, 0, 1], .45)@F5.stick((-.05, math.sin(.70), -math.cos(.70)))[0], hold=[-.032, -.004, -.064], x0=[1.3, 5.35, 5.4, 5.6, .3], up=.35, paths=[['Pistol', 'Pinch Tight', 'Hold', 'Grip'], WRAP, WRAP, WRAP, ['Pinch Flat', 'Hold', 'Grip']], want=(1.6, 1.5, 1.5, 1.4, 1.6, 1.0), pinch=.002, around=([0, 0, 1], (1, 2, 3), .004), alike=10, place=.016, turn=.13, poses=[tilted(34, 26, .19, -.245, -.43, .054), tilted(24, 21, .15, -.215, -.53, .054)]))
B_ = F5.basis; FLAT = ['Straight', 'Cup', 'Grip Shaft', 'Grip 1']; BOOK = np.array(F5.BOOK, float).ravel().tolist()
def tumbler(g): return np.maximum(np.hypot(g[:, 0], g[:, 2])-(.0305+.0085*np.clip(g[:, 1]/.118, 0, 1)**1.4), np.maximum(g[:, 1]-.119, -g[:, 1]))
G.update(
    # two fingers through the small handle, the thumb on its shoulder, the other two curled below
    teacup=dict(at=(.1015, .056, 0), B=F5.rot([0, 1, 0], .55), hold=[-.028, .012, -.072], x0=[5.6, 5.6, 5.8, 5.8, 4.4], up=.4, paths=[WRAP]*5, want=(1.4, 1.4, .3, 0, 1, .8), around=([0, 1, 0], (0, 1), .005), thumb_at=(.094, .104, .002), alike=10, place=.016, turn=.5),
    glass=dict(shape=dict(parts=['none'], full=tumbler), at=(0, .058, 0), B=B_([.95, 0, .32], [0, 1, 0]), hold=[-.058, .012, -.058], x0=[3.1, 3.1, 3.1, 3.1, 2.2], paths=[WRAP]*5, want=(1, 1, 1, .8, 1, .6), spin=([0, 1, 0], .9), place=.010, turn=.3),
    can=dict(at=(0, .118, .139), B=B_([1, 0, .1], [0, 1, -.15]), hold=[-.030, .002, -.072], x0=[5.5, 5.5, 5.5, 5.5, 5.0], up=.2, paths=[WRAP]*5, want=(1.4, 1.4, 1.4, 1.4, 1.2, 1.4), around=([0, 1, -.1], (0, 1, 2, 3), .006), alike=30, place=.014, turn=.6),
    rod=dict(parts=['Rod'], at=(0, .215, 0), B=B_([.95, 0, .30], [-.15, .9, .40]), hold=[-.034, .002, -.072], x0=[5.3, 5.3, 5.3, 5.3, 4.8], up=.3, paths=[WRAP]*5, want=(1.4, 1.4, 1.4, 1.4, 1.2, 1.4), around=([0, 1, 0], (0, 1, 2, 3), .005), alike=30, spin=([0, 1, 0], 1.4), place=.014, turn=.5),
    # a leaf: thumb before it, four flat fingers behind
    letter=dict(shape=dict(parts=['none'], paper='Sheet'), at=(.086, -.070, 0), B=B_([.55, .10, -.80], np.cross(F5.unit([.35, -.92, .15]), F5.unit([.55, .10, -.80]))), hold=[-.040, .014, -.098], x0=[1.3, 1.3, 1.3, 1.3, 1.6], up=.1, paths=[FLAT]*5, want=(1, 1, 1, .7, 1.2, 0), clamp=(None, .082, 9), alike=30, place=.025, turn=.5),
    book=dict(shape=dict(parts=['none'], boxes=[(A(.09, 0, -.0115), A(.099, .134, .0145))]), at=(.184, -.080, -.012), B=B_([.62, .30, -.72], np.cross(F5.unit([.62, -.72, .24]), F5.unit([.62, .30, -.72]))), hold=[-.040, .012, -.080], x0=[1.1, 1.1, 1.1, 1.1, 1.2], up=.1, paths=[FLAT]*5, want=(1, 1, 1, .7, 1.2, .2), clamp=(0, .172, .150), alike=30, place=.025, turn=.45, poses=[BOOK]),
    # the left hand, worked out as a right one in the mirror: thumb behind the neck, fingertips down on the strings
    neck=dict(thing='lute', flip=-1, at=(0, .66, .020), B=B_([-.35, 0, -.94], [0, 1, 0]), hold=[-.050, 0, -.072], x0=[3.8, 3.8, 3.8, 3.8, 3.0], up=.3, paths=[WRAP]*5, want=(1.2, 1.2, 1.2, 1, 1, .2), fret=(.045, -.010, .030), alike=12, place=.030, turn=.8),
    # the same hand of the figure, which comes from below the neck. It is larger than one's own compared to the lute (LUTE_SCALE), at the size of the figure, and has the figure's shoulder; the pose is LUTE in things.py and AT in WizardHeld
    below=dict(thing='lute', flip=-1, size=1., arm=(A(.121, -.046, 0), A(.75, -.80, .25), .272, .278), at=(0, .58, .034), B=B_([-.85, 0, .5], [0, 1, 0]), hold=[-.050, 0, -.072], x0=[3.4, 3.4, 3.4, 3.4, 2.6], up=.3, paths=[WRAP]*5, want=(1.2, 1.2, 1.2, 1, 1, .2), fret=(.047, -.004, .022), alike=12, place=.030, turn=.8, poses=[F5.lute_pose()]),
    strum=dict(thing='lute', at=(-.012, .15, .056), B=B_([0, 0, 1], [.5, .85, 0]), hold=[-.050, .010, -.140], x0=[.9, .9, .9, .9, .8], up=.1, paths=[['Rounded', 'Grip 4', 'Grip 3', 'Grip 2']]*5, want=(.8, .8, .5, 0, .6, 0), spin=([0, 0, 1], .5), alike=10, place=.030, turn=.5))
def solve(name, seconds, seed):
    g = G[name]; at = A(*g['at']); thing = g.get('thing', name); flip = g.get('flip', 1); sdf = F5.Shape(thing, g['at'], flip=flip, **(g.get('shape') or dict(parts=g.get('parts')))); mirror = np.diag([flip, 1, 1]); rng = np.random.default_rng(seed); E = [mirror@np.array(p, float).reshape(3, 4)@np.diag([flip, 1, 1, 1]) for p in g.get('poses') or F5.ALL[thing].get('poses', [])]; leaf = (g['clamp'][0] if g['clamp'][0] is not None else sdf.height(g['clamp'][1], g['at'][1])) if 'clamp' in g else 0; x0 = np.concatenate([g['x0'], g['hold'], [0, 0, 0], [g.get('up', 0)]]).astype(float); sc = A(*[.5]*5, *[.005]*3, *[.12]*3, .12); top = [len(p)-1 for p in g['paths']]
    SIZE = g.get('size', .78); S_, *arm = g.get('arm', (S0,))
    def f(x, out=False):
        P0 = Z.pose(small, matrices(quats(g, x))); R = g['B']@F5.rv(x[8:11]); P = (P0-x[5:8])@R.T*SIZE+at; d = sdf(P); e = (np.minimum(d+.0012, 0)**2).sum()*90+np.minimum(d+.0022, 0).min()**2*500; t = []
        for q, w in zip(PAD, g['want']): n = np.sort(d[q]); k = max(len(n)//4, 2); t.append(n[0]); e += w*(np.maximum(n[:k], 0).mean()**2*16+max(n[0], 0)**2*40)
        if 'pinch' in g:          # thumb and index finger press from opposite sides, at one place along it
            i_, t_ = [P[PAD[k]][np.argsort(d[PAD[k]])[:8]].mean(0) for k in (0, 4)]; u_, v_ = [c[:2]/max(np.linalg.norm(c[:2]), 1e-6) for c in (i_, t_)]; w_z = g['pinch'] if g['pinch'] else at[2]; e += .0012*(1+u_@v_)+.6*max(abs(i_[2]-t_[2])-.005, 0)**2+.8*max(abs((i_[2]+t_[2])/2-w_z)-.002, 0)**2
        if 'around' in g:          # the fingertips come back around it, toward the heel of the hand, and do not just reach past
            ax = A(*g['around'][0])
            for k in g['around'][1]: T = P[TIP[k]].mean(0)-at; T = R.T@(T-ax*(T@ax)); e += 2.5*max(g['around'][2]-T[2], 0)**2
        if 'clamp' in g:          # thumb flat before it, all fingers flat behind it, none further in than they should be
            q = P[PAD[4]]; e += 3*max(leaf+.004-q[:, 2].mean(), 0)**2+2*max(q[:, 0].mean()-g['clamp'][1], 0)**2
            for k in range(4): q = P[PAD[k]]; e += 3*max(q[:, 2].max()-leaf+.002, 0)**2+.8*np.ptp(q[:, 2])**2+2*max(q[:, 0].mean()-g['clamp'][2], 0)**2
        if 'fret' in g:
            z_, x_, back = g['fret']; e += 6*max(P[TIP[4]].mean(0)[2]-back, 0)**2
            for k in range(4): q = P[PAD[k]]; q = q[np.argsort(d[PAD[k]])[:8]].mean(0); e += 3*max(z_-q[2], 0)**2+2*max(abs(q[0]-x_)-.012, 0)**2
        if 'thumb_at' in g: e += 2.5*max(np.linalg.norm(P[TIP[4]].mean(0)-g['thumb_at'])-.008, 0)**2
        for k in (1, 2, 3) if 'clear' in g else (): e += .3*max(g['clear']-d[W0[:, DIG[Z.FN[k]][1:]].sum(1) > .5].min(), 0)**2*40          # it burns down to there
        c = x[:4] if g['paths'][0] is g['paths'][1] else x[1:4]; e += g.get('alike', 4)*6e-6*(np.diff(c)**2).sum()+3e-5*(((x-x0)/A(*[2]*5, *[g['place']]*3, *[g['turn']]*3, .6))**2).sum()+1e-3*(max(-x[11], 0)**2+max(x[11]-1, 0)**2)+1e-3*sum(max(-x[k], 0)**2+max(x[k]-top[k], 0)**2 for k in range(5)); b = []
        for m in E:
            best = 9
            for a in ([0] if not g.get('spin') else np.linspace(-g['spin'][1], g['spin'][1], 9)):
                Q = R if not g.get('spin') else F5.rot(g['spin'][0], a)@R; o = at-0; w = Q@((A(0, 0, WRIST)-x[5:8])*SIZE)+o; w_ = m[:, :3]@w+m[:, 3]; v = unit(elbow(w_, S_, *arm)-w_); best = min(best, math.acos(np.clip(v@(m[:, :3]@Q[:, 2]), -1, 1)))
            b.append(best); e += .004*max(best-.35, 0)**2
        return (e, d, t, b) if out else e
    n = 12; lam = 14; mu = 6; w_ = np.log(mu+.5)-np.log(np.arange(1, mu+1)); w_ /= w_.sum(); go = np.array(json.load(open(os.path.join(HERE, 'grips.json')))[name]['x']) if os.environ.get('GO_ON') else x0; m = go+(rng.normal(size=n)*sc*.3 if seed > 1 else 0); s = .3 if os.environ.get('GO_ON') else .6; C = np.ones(n); best = (go, f(go)); end = time.time()+seconds
    while time.time() < end and s > .01:
        Y = rng.normal(size=(lam, n))*np.sqrt(C); X = m+s*Y*sc; v = np.array([f(q) for q in X]); o = np.argsort(v)[:mu]; m = m+s*(w_@Y[o])*sc; C = .85*C+.15*(w_@Y[o]**2); better = v[o[0]] < best[1]; s *= 1.06 if better else .975
        if better: best = (X[o[0]], v[o[0]])
    x = best[0]; e, d, t, b = f(x, True); R = g['B']@F5.rv(x[8:11]); print(f'FIT {name}:{seed} cost {e*1e4:.2f} deepest {d.min()*1000:.1f} mm gaps '+' '.join('%.1f' % (k*1000) for k in t)+'  wrist '+' '.join('%.0f' % math.degrees(k) for k in b)+'  closes '+' '.join('%.2f' % k for k in x[:5])+' thumb %.2f' % x[11])
    order = [i for f_ in Z.FN for i in DIG[f_]]; q = quats(g, x); flat = lambda q_: [round(float(c), 5) for i in order for c in (q_[i].x, q_[i].y, q_[i].z, q_[i].w)]
    return dict(cost=e, basis=R.T.round(5).tolist(), origin=(at-R@x[5:8]*SIZE).round(5).tolist(), at=list(g['at']), axis=list(g.get('spin', ([0, 1, 0], 0))[0]), play=g.get('spin', (0, .08))[1], closed=flat(q), open=flat({i: QU['Rounded'][i] for i in order}), x=x.round(4).tolist())
def pet():
    # the left hand on the cat: flat, soft, fingers together. Mirrored, for it lies on no thing with a shape of its own
    q = {i: QU['Straight'][i].slerp(QU['Rounded'][i], .42 if 'Thumb' not in Z.names[i] else .55) for f in Z.FN for i in DIG[f]}; o = {i: QU['Straight'][i].slerp(QU['Rounded'][i], .75) for i in q}
    flat = lambda q_: [round(float(c), 5) for f in Z.FN for i in DIG[f] for c in (q_[i].x, -q_[i].y, -q_[i].z, q_[i].w)]
    return dict(cost=0, basis=np.eye(3).tolist(), origin=[-.021*SIZE, 0, .066*SIZE], at=[0, 0, 0], axis=[0, 1, 0], play=0, closed=flat(q), open=flat(o))
def free():
    # empty hands of the figure: from open to a fist. Curls in WizardMotion say how much
    flat = lambda n: [round(float(c), 5) for f in Z.FN for i in DIG[f] for c in (QU[n][i].x, QU[n][i].y, QU[n][i].z, QU[n][i].w)]
    return dict(cost=0, basis=np.eye(3).tolist(), origin=[0, 0, 0], at=[0, 0, 0], axis=[0, 1, 0], play=0, closed=flat('Grip'), open=flat('Straight'))
if __name__ == '__main__':
    if 'free' in sys.argv: json.dump(free(), open(os.path.join(OUT, 'grip_free_1.json'), 'w')); sys.exit()
    if 'pet' in sys.argv: json.dump(pet(), open(os.path.join(OUT, 'grip_pet_1.json'), 'w')); sys.exit()
    a = sys.argv[sys.argv.index('--')+1:]; json.dump(solve(a[0], float(a[1]), int(a[2])), open(os.path.join(OUT, f'grip_{a[0]}_{a[2]}.json'), 'w'))
