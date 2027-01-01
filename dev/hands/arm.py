# The wizard's arms as their owner sees them: player/wizard/arm_l.glb and arm_r.glb. bash dev/hands/arm.sh
# An artist's hand made into a wizard's (wizhand.py), one skin with the forearm, and a sleeve for every robe that bends at a real elbow.
# In the file: fingers along -Z, thumb +Y, the palm of the right hand to -X, of the left one to +X. WizardOwnArm repeats WRIST, FORE and UPPER.
import sys, os, math; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, '..', 'wizard56')]
import numpy as np, bpy, arms as OLD, wizhand as Z
from arms import kit, surface, lighter, shade, A, ss, curve, noise3, sleeve, surf, cord, mat, colors, SLEEVES, FOLDER, Vector
from mathutils.bvhtree import BVHTree
WRIST, FORE, UPPER = .016, .350, .385; E = WRIST+FORE; END = E+UPPER; CUFF = .056
HAND_KEEPS, NAILS_KEEP, SLEEVE_KEEPS = .44, .45, .46   # of their triangles: there are eight of these arms in tower and club (the group slim)
def hand_():
    h = Z.build(); V, W, F, paint = h['V'], h['W'], h['F'], h['paint']; skin = ~h['nail']; cut = .004; keep = ~((V[F][:, :, 2] > cut).any(1)); F = F[keep]; used = np.zeros(len(V), bool); used[F.ravel()] = True; new = np.cumsum(used)-1; V, W, paint, F = V[used], W[used], paint[used], new[F]; nail = h['nail'][used]
    edges = {}
    for f in F:
        q = list(dict.fromkeys(map(int, f)))
        for a, b in zip(q, q[1:]+q[:1]): edges[(a, b)] = 1
    nx = {a: b for a, b in edges if (b, a) not in edges and V[a][2] > -.05 and V[a][2] > cut-.02}; start = max(nx, key=lambda i: V[i][2]); ring = [start]
    while nx[ring[-1]] != start: ring.append(nx[ring[-1]])
    m = len(ring); R0 = V[ring]; c = R0.mean(0); a = np.arctan2(R0[:, 1]-c[1], R0[:, 0]-c[0]); Vs, Ws, Ps, Fs, prev, off = [V], [W], [paint], [F], ring, len(V)
    for z in np.concatenate([np.linspace(cut+.005, .07, 12), np.linspace(.085, .26, 9)]):
        # narrow behind the hand, the two bones of the forearm beside each other, and the knob of the outer one
        t = float(ss(cut-.004, .050, z)); big = 1+.20*float(ss(.06, .26, z)); knob = .0032*np.exp(-((z-.030)/.011)**2)*np.exp(-(((a+1.15+math.pi) % math.tau-math.pi)/.5)**2); r = np.stack([np.cos(a)*(.0172*big+knob), np.sin(a)*(.0212*big+knob)], 1); P = np.empty((m, 3)); P[:, :2] = (R0[:, :2])*(1-t)+r*t; P[:, 2] = R0[:, 2]*(1-t)*(1-t)+z*(1-(1-t)*(1-t)) if t < 1 else z
        P[:, 2] = np.maximum(P[:, 2], z-.006*(1-t)); Vs.append(P); w = np.zeros((m, W.shape[1])); w[:, 0] = 1; Ws.append(w); Ps.append(np.ones((m, 3))*(1-knob[:, None]*25*np.array([0, .11, .13]))); cur = list(range(off, off+m)); off += m
        Fs.append(np.array([[prev[(k+1) % m], prev[k], cur[k], cur[(k+1) % m]] for k in range(m)])); prev = cur
    V, W, paint, F = [np.concatenate(q) for q in (Vs, Ws, Ps, Fs)]
    T = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]); T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]; N = np.zeros_like(V); fn = np.cross(V[T[:, 1]]-V[T[:, 0]], V[T[:, 2]]-V[T[:, 0]]); [np.add.at(N, T[:, k], fn) for k in range(3)]; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    if (N*(V-np.array([0, 0, 0]))*[1, 1, 0])[V[:, 2] > .1].sum() < 0: T = T[:, ::-1]; N = -N
    tree = BVHTree.FromPolygons(V.tolist(), T.tolist()); rng = np.random.default_rng(1); u = rng.normal(size=(48, 3)); u /= np.linalg.norm(u, axis=1)[:, None]; dark = np.ones(len(V))
    for i in range(len(V)):
        r = u*np.sign(u@N[i])[:, None]; w = r@N[i]; hit = 0
        for k in range(48):
            x = tree.ray_cast((V[i]+N[i]*.0011).tolist(), r[k].tolist(), .035)
            if x[0] is not None: hit += w[k]*(1-x[3]/.035)
        dark[i] = 1-hit/w.sum()
    return h, np.concatenate([nail, np.zeros(len(V)-len(nail), bool)]), V, N, T, paint*(.55+.45*dark[:, None]), W
def sleeve_of(m, cuff):
    L = END-CUFF; mid = (E-CUFF)/L
    with kit.tag('sleeve'):
        k = np.linspace(0, 1, 9); p = [A(0, .004*math.sin(q*5), CUFF+L*(1-q)) for q in k]; f0 = sleeve(p, [.064, .062, .060, .058, .056, .051, .047, .045, .046], 5, .14, 1, 0, .008, cap_=False)
        def f(u, v):
            P = f0(u, v); v = np.asarray(v, float); C = curve(p, v); q = ss(.05, .2, v)*(1-ss(.97, 1, v)); a = 2.2*np.sin(u+1)+.9*np.sin(2*u+v*11); w = np.sin(v*72+a)*(.35+.65*noise3(np.stack([np.sin(u)*1.2, np.cos(u)*1.2, v*15], 1)+3)); bend = np.exp(-((v-1+mid)/.07)**2); return C+(P-C)*(1+q*(.030+.055*bend)*(w+.45*np.sin(v*45-1.4*a+2)))[:, None]
        surf('sleeve', f, np.linspace(0, 1, 260), m, 110, .005, bands=[(.965, 1.0, cuff)] if cuff else ()); cord(f, .992, .0036, n=110)
def thin(P, N, T, C, I, share, W=None):
    """fewer triangles, with normals, paint and weights read off the fine surface."""
    me = bpy.data.meshes.new('t'); me.from_pydata(P.tolist(), [], T.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(ob); d = ob.modifiers.new('d', 'DECIMATE'); d.ratio = share
    e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles(); Q = np.array([v.co[:] for v in e.vertices]); D = np.array([t.vertices[:] for t in e.loop_triangles]); ob.to_mesh_clear(); bpy.data.objects.remove(ob)
    tree = BVHTree.FromPolygons(P.tolist(), T.tolist()); B = np.zeros((len(Q), 3)); K = np.zeros((len(Q), 3), int)
    for i, q in enumerate(Q):
        x, _, f, _ = tree.find_nearest(q.tolist()); K[i] = T[f]; a, b, c = P[K[i]]; u, v, w = b-a, c-a, np.array(x[:])-a; uu, uv, vv, wu, wv = u@u, u@v, v@v, w@u, w@v; det = max(uu*vv-uv*uv, 1e-20); m, n = (vv*wu-uv*wv)/det, (uu*wv-uv*wu)/det; B[i] = np.clip([1-m-n, m, n], 0, 1); B[i] /= B[i].sum()
    mix = lambda X: (X[K]*B[..., None]).sum(1); M = mix(N); M /= np.maximum(np.linalg.norm(M, axis=1, keepdims=True), 1e-12)
    return (Q, M, D, mix(C), I[K[np.arange(len(Q)), B.argmax(1)]])+((mix(W),) if W is not None else ())
def main_():
    for m in ('tongue', 'bone', 'glass', 'lip'): mat(m)
    colors(); h, nail, V, N, T, P, W = hand_(); assert np.isfinite(V).all() and np.isfinite(P).all(), 'invalid points'; parts = {}; kit.MADE.clear(); OLD.flesh(); old = surface(kit.MADE[0]); skin_id = int(np.bincount(old[4].astype(int)).argmax()); base = np.percentile(old[3], 92, axis=0); print('SKIN', skin_id, base)
    for n, (m, c) in SLEEVES.items(): kit.MADE.clear(); sleeve_of(m, c); parts['Sleeve_'+n] = list(kit.MADE)
    G = lighter({k: [surface(e) for e in v] for k, v in parts.items()}); [shade(v, []) for v in G.values()]; out = {'Hand': None}; W_ = []; bits = []
    for m, share in ((~nail, HAND_KEEPS), (nail, NAILS_KEEP)): new = np.cumsum(m)-1; t = new[T[m[T[:, 0]]]]; *q, w = thin(V[m], N[m], t, P[m]*base, np.full(m.sum(), skin_id), share, W[m]); q[2] = q[2]+sum(len(b[0]) for b in bits); bits.append(q); W_.append(w)
    out['Hand'] = tuple(np.concatenate(q) for q in zip(*bits)); W = np.concatenate(W_); G = {k: [thin(*q[:5], SLEEVE_KEEPS) for q in v] for k, v in G.items()}
    for k, v in G.items(): o = np.cumsum([0]+[len(q[0]) for q in v[:-1]]); out[k] = tuple(np.concatenate(x) for x in ([q[0] for q in v], [q[1] for q in v], [q[2]+j for q, j in zip(v, o)], [q[3] for q in v], [q[4] for q in v]))
    bones = [n for n in Z.names if n != 'Wrist_R' and n != 'Palm_R']; short = lambda n: n[:-2]
    for side, s in (('l', -1), ('r', 1)):
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
        for m in list(bpy.data.materials): bpy.data.materials.remove(m)
        to = lambda q: np.stack([q[..., 0]*s, -q[..., 2], q[..., 1]], -1); ad = bpy.data.armatures.new('Rig'); rig = bpy.data.objects.new('Rig', ad); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
        H = {'hand': (None, A(0, 0, WRIST), A(0, 0, -.04)), 'wrist': ('hand', A(0, 0, WRIST), A(0, 0, WRIST+.03)), 'forearm': ('wrist', A(0, 0, WRIST), A(0, 0, E)), 'upper': ('forearm', A(0, 0, E), A(0, 0, END))}
        for n in bones: i = Z.I[n]; p = Z.names[Z.par[i]]; H[short(n)] = ('hand' if p == 'Wrist_R' else short(p), h['H'][i], h['T'][i])
        for n, (p, a, b) in H.items():
            e = ad.edit_bones.new(n); e.head = Vector(to(a)); e.tail = Vector(to(b))
            if p: e.parent = ad.edit_bones[p]
        bpy.ops.object.mode_set(mode='OBJECT'); mt = bpy.data.materials.new('Cloth')
        for k, (q, nn, tt, cc, ii) in out.items():
            me = bpy.data.meshes.new(k); f = tt[:, ::-1] if s < 0 else tt; me.from_pydata(to(q).tolist(), [], f.tolist()); me.materials.append(mt); ob = bpy.data.objects.new(k, me); bpy.context.collection.objects.link(ob); me.polygons.foreach_set('use_smooth', [True]*len(me.polygons)); me.normals_split_custom_set_from_vertices(to(nn).tolist())
            c = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); c.data.foreach_set('color', np.concatenate([np.clip(cc*.5, 0, 1), (ii*8/255)[:, None]], 1).ravel()); me.color_attributes.active_color = c; L = np.array([l.vertex_index for l in me.loops])
            u = me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv', q[L][:, [0, 1]].ravel()); u = me.uv_layers.new(name='UV2'); u.data.foreach_set('uv', np.stack([q[L][:, 2], 0*L], 1).ravel())
            z = q[:, 2]; G_ = {}
            if k == 'Hand':
                a, b = ss(-.024, .016, z), ss(.014, .060, z); w = W.copy(); none = w[:, 0]+w[:, Z.I['Palm_R']]; fing = 1-none
                for n in bones: G_[short(n)] = w[:, Z.I[n]]*(1-a)
                rest = none+fing*a; G_['hand'] = none*(1-a); G_['wrist'] = rest*0+a*(1-b); G_['forearm'] = a*b
            else: far = ss(E-.075, E+.075, z); G_['forearm'] = 1-far; G_['upper'] = far
            names = list(G_); M = np.stack([G_[n] for n in names], 1); low = np.sort(M, 1)[:, -4][:, None] if M.shape[1] > 4 else 0; M = np.where(M >= low, M, 0); M /= M.sum(1, keepdims=True)
            for j, n in enumerate(names):
                g = ob.vertex_groups.new(name=n)
                for i in np.nonzero(M[:, j] > .002)[0]: g.add([int(i)], float(M[i, j]), 'REPLACE')
            ob.parent = rig; ob.modifiers.new('a', 'ARMATURE').object = rig; print('PART', side, k, len(q), len(tt))
        bpy.ops.export_scene.gltf(filepath=os.path.join(FOLDER, f'arm_{side}.glb'), export_format='GLB', export_animations=False, export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True, export_normals=True, export_texcoords=True)
main_()
