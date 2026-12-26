# The slim wizard's own right hand (player/wizard/own_r.glb), bent as WizardOwnArm does it, so that grips can be measured on it.
# Its space: fingers along -Z, thumb +Y, palm to -X, at the size of the whole wizard. Needs numpy.
import os, math, numpy as np
from handmesh import load, world, rot
HERE = os.path.dirname(os.path.abspath(__file__)); FINGERS = ('index', 'middle', 'ring', 'thumb'); LAST = .75
class Hand:
    def __init__(s):
        j, read = load(os.path.join(HERE, '../player/wizard/own_r.glb')); W = world(j); node = next(n for n in j['nodes'] if n.get('name') == 'Hand' and 'mesh' in n); p = j['meshes'][node['mesh']]['primitives'][0]; a = p['attributes']; sk = j['skins'][node['skin']]
        s.names = [j['nodes'][i]['name'] for i in sk['joints']]; s.o = {n: W[i][:3, 3] for n, i in zip(s.names, sk['joints'])}; s.V = read(a['POSITION']); s.N = read(a['NORMAL']); s.F = read(p['indices']).astype(int).reshape(-1, 3)
        J = read(a['JOINTS_0']).astype(int); Q = read(a['WEIGHTS_0']); keep = s.V[:, 2] < s.o['wrist'][2]+.04; new = np.cumsum(keep)-1; s.F = new[s.F[keep[s.F].all(1)]]; s.V, s.N, J, Q = s.V[keep], s.N[keep], J[keep], Q[keep]; s.w = np.zeros((len(s.V), len(s.names)))
        for k in range(4): np.add.at(s.w, (np.arange(len(s.V)), J[:, k]), Q[:, k])
        s.w /= s.w.sum(1, keepdims=True); part = np.stack([s.w[:, [s.names.index(f'{f}_{k}') for k in range(3)]].sum(1) for f in FINGERS], 1); s.part = np.where(part.max(1) > .5, part.argmax(1), 4); tip = np.stack([s.w[:, [s.names.index(f'{f}_{k}') for k in (1, 2)]].sum(1) for f in FINGERS], 1).max(1) > .5
        q = s.o['thumb_2']-s.o['thumb_1']; q /= np.linalg.norm(q); s.thumb_axis = np.cross(q, [-1, 0, 0]); s.thumb_axis /= np.linalg.norm(s.thumb_axis); s.end = {f: s.V[s.part == i][np.argmin(s.V[s.part == i][:, 2])] for i, f in enumerate(FINGERS)}
        s.pads = [(s.part == i) & tip & (s.N[:, 0] < -.45) for i in range(4)]+[(s.part == 4) & (s.N[:, 0] < -.5) & (s.V[:, 2] < -.03)]
        s.ix = {n: i for i, n in enumerate(s.names)}
    def bones(s, x):
        """x: knuckle and further joints of index, middle and ring, then the thumb toward the palm, along the fingers, bend, and how far the outer fingers close up to the middle one"""
        def about(p, R): m = np.eye(4); m[:3, :3] = R; m[:3, 3] = p-R@p; return m
        B = {n: np.eye(4) for n in s.names}
        for i, f in enumerate(FINGERS):
            up = np.eye(4)
            for k in range(3):
                n = f'{f}_{k}'
                if f == 'thumb': R = rot([0, 0, 1], x[6])@rot([1, 0, 0], -x[7]) if k == 0 else rot(s.thumb_axis, x[8]*(1 if k == 1 else LAST))
                elif k == 0: R = rot([0, 1, 0], x[2*i])@rot([1, 0, 0], (i-1)*x[9])
                else: R = rot([0, 1, 0], x[2*i+1]*(1 if k == 1 else LAST))
                up = up@about(s.o[n], R); B[n] = up
        return B
    def pose(s, x):
        B = s.bones(x); A = np.array([B[n] for n in s.names]).reshape(len(s.names), 16); M = (s.w@A).reshape(-1, 4, 4); s.lines = {f: [(B[f'{f}_{k}']@np.append(s.o[f'{f}_{k}'], 1))[:3] for k in range(3)]+[(B[f'{f}_2']@np.append(s.end[f], 1))[:3]] for f in FINGERS}; return np.einsum('nij,nj->ni', M[:, :3, :3], s.V)+M[:, :3, 3]
if __name__ == '__main__':
    h = Hand(); print(len(h.V), {k: v.round(4).tolist() for k, v in h.o.items()}); print([int(p.sum()) for p in h.pads], h.V.min(0).round(3), h.V.max(0).round(3), h.thumb_axis.round(2))
