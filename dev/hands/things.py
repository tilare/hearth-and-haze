# What the hands hold, for fit.py: the real shapes (isolated/held59.json, written by dump59.gd through fit.sh), and turns. Needs Blender's Python.
import os, json, math, numpy as np
from mathutils.bvhtree import BVHTree
ALL = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../isolated/held59.json')))
def rot(k,a):
    k=np.array(k,float); k/=np.linalg.norm(k); c,s=math.cos(a),math.sin(a); K=np.array([[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]]); return np.eye(3)+s*K+(1-c)*K@K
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
def stick(way):
    """a stick along Z whose end at -Z points `way` in the hand (back, thumb, wrist)"""
    w = unit(way); z = -w; x = A(1, 0, 0)-z*z[0]; x /= np.linalg.norm(x); B = np.stack([x, np.cross(z, x), z], 1).T
    return B, None
BOOK = [1, 0, 0, 0, 0, .988, .156, -.01, 0, -.156, .988, -.222]          # where the Grimoire is while it is read
# the lute before the figure, as in AT in player/wizard/wizard_held.gd: change both
LUTE = (.09, -.44, -.29), (-12, 178, -52)
def lute_pose(): r = [math.radians(v) for v in LUTE[1]]; M = rot([0, 1, 0], r[1])@rot([1, 0, 0], r[0])@rot([0, 0, 1], r[2]); return np.column_stack([M, LUTE[0]]).reshape(-1).tolist()
