# The wizard's arms as their owner sees them: player/wizard/arm_l.glb and arm_r.glb. bash dev/hands/arm.sh
# An artist's hand made into a wizard's (wizhand.py), one skin with the forearm, and a sleeve for every robe that bends at a real elbow.
# In the file: fingers along -Z, thumb +Y, the palm of the right hand to -X, of the left one to +X. WizardOwnArm repeats WRIST, FORE and UPPER.
import sys, os, math; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, '..', 'wizard56')]
import numpy as np, bpy, wizhand as Z, skin as K
from whole import WRIST, FORE, UPPER, E
from make import kit, surface, lighter, shade, A, ss, curve, noise3, sleeve, surf, cord, mat, colors, Vector, TOL, IDS, SKIN as BASE
FOLDER = sys.argv[sys.argv.index('--')+1]; TOL['sleeve'] = .00045
SLEEVES = dict(Panel=('deep', None), Coat=('robe', 'trim'), Walk=('robe', None), Night=('robe', 'trim'))
from mathutils.bvhtree import BVHTree
END = E+UPPER; CUFF = .056
SLEEVE_KEEPS = .46   # of its triangles. The hand keeps all: it is never more than one or two that are drawn
def hand_():
    h = Z.build(); V, W, F, paint = h['V'], h['W'], h['F'], h['paint']; cut = .004; keep = ~((V[F][:, :, 2] > cut).any(1)); F = F[keep]; UV = h['UV'][keep]; nf = h['nf'][keep]; used = np.zeros(len(V), bool); used[F.ravel()] = True; new = np.cumsum(used)-1; V, W, paint, F = V[used], W[used], paint[used], new[F]; S, C, L = h['S'][used], h['C'][used], h['L'][used]
    edges = {}
    for f in F:
        q = list(dict.fromkeys(map(int, f)))
        for a, b in zip(q, q[1:]+q[:1]): edges[(a, b)] = 1
    nx = {a: b for a, b in edges if (b, a) not in edges and V[a][2] > -.05 and V[a][2] > cut-.02}; start = max(nx, key=lambda i: V[i][2]); ring = [start]
    while nx[ring[-1]] != start: ring.append(nx[ring[-1]])
    m = len(ring); R0 = V[ring]; c = R0.mean(0); a = np.unwrap(np.arctan2(R0[:, 1]-c[1], R0[:, 0]-c[0])); turn = np.sign(a[-1]-a[0])*math.tau*np.arange(m)/m; a = turn+(a-turn).mean(); Vs, Ws, Ps, Fs, Us, prev, off = [V], [W], [paint], [F], [UV], ring, len(V); last = cut-.004; u0, v0, uw, vh = K.ARM
    for z in np.concatenate([np.linspace(cut+.005, .07, 12), np.linspace(.085, E-.06, 6), np.linspace(E-.045, E+.045, 9), np.linspace(E+.07, END, 7)]):
        # evenly around the arm, or a strip folds over; narrow behind the hand, the two bones of the forearm beside each other, and the knob of the outer one
        t = float(ss(cut-.004, .050, z)); big = 1+.07*float(ss(.010, .0, z))+.30*float(ss(.045, .17, z))-.14*float(ss(.19, E, z))-.10*float(np.exp(-((z-E)/.03)**2))+.34*float(ss(E, E+.14, z)); knob = .0032*np.exp(-((z-.030)/.011)**2)*np.exp(-(((a+1.15+math.pi) % math.tau-math.pi)/.5)**2); r = np.stack([np.cos(a)*(.0172*big+knob), np.sin(a)*(.0212*big+knob)], 1); P = np.empty((m, 3)); P[:, :2] = (R0[:, :2])*(1-t)+r*t; P[:, 2] = R0[:, 2]*(1-t)*(1-t)+z*(1-(1-t)*(1-t)) if t < 1 else z
        P[:, 2] = np.maximum(P[:, 2], z-.006*(1-t)); Vs.append(P); w = np.zeros((m, W.shape[1])); w[:, 0] = 1; Ws.append(w); Ps.append(np.ones((m, 3))*(1-knob[:, None]*25*np.array([0, .11, .13]))); cur = list(range(off, off+m)); off += m
        Fs.append(np.array([[prev[(k+1) % m], prev[k], cur[k], cur[(k+1) % m]] for k in range(m)])); at = lambda k, y: [u0+uw*k/m, v0+vh*float(K.along(y))]; Us.append(np.array([[at(k+1, last), at(k, last), at(k, z), at(k+1, z)] for k in range(m)])); prev = cur; last = z
    V, W, paint, F, UV = [np.concatenate(q) for q in (Vs, Ws, Ps, Fs, Us)]; more = len(V)-len(S); S = np.concatenate([S, np.full((more, 5), 9.)]); C, L = [np.concatenate([q, np.zeros((more, 5))]) for q in (C, L)]; nf = np.concatenate([nf, np.full(len(F)-len(nf), -1)])
    T = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]); UV = np.concatenate([UV[:, [0, 1, 2]], UV[:, [0, 2, 3]]]); nf = np.concatenate([nf, nf]); ok = (T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2]); T, UV, nf = T[ok], UV[ok], nf[ok]
    # where the two meet, points and normals are evened out, or the light breaks in a line around the wrist
    I = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); I = np.concatenate([I, I[:, ::-1]]); n_ = np.bincount(I[:, 0], minlength=len(V))[:, None]; mean = lambda X: np.stack([np.bincount(I[:, 0], X[I[:, 1], k], len(V)) for k in range(3)], 1)/n_; soft = lambda lo, hi: (ss(lo, lo+.014, V[:, 2])*(1-ss(hi-.02, hi, V[:, 2])))[:, None]
    for _ in range(24): V = V+(mean(V)-V)*.5*soft(-.014, .060)
    N = np.zeros_like(V); fn = np.cross(V[T[:, 1]]-V[T[:, 0]], V[T[:, 2]]-V[T[:, 0]]); [np.add.at(N, T[:, k], fn) for k in range(3)]; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    for _ in range(8): N = N+(mean(N)-N)*.6*soft(-.022, .075); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    if (N*V*[1, 1, 0])[V[:, 2] > .1].sum() < 0: T = T[:, ::-1]; UV = UV[:, ::-1]; N = -N
    tree = BVHTree.FromPolygons(V.tolist(), T.tolist()); rng = np.random.default_rng(1); u = rng.normal(size=(48, 3)); u /= np.linalg.norm(u, axis=1)[:, None]; dark = np.ones(len(V))
    for i in range(len(V)):
        r = u*np.sign(u@N[i])[:, None]; w = r@N[i]; hit = 0
        for k in range(48):
            x = tree.ray_cast((V[i]+N[i]*.0011).tolist(), r[k].tolist(), .035)
            if x[0] is not None: hit += w[k]*(1-x[3]/.035)
        dark[i] = 1-hit/w.sum()
    paint = paint*(.55+.45*dark[:, None]); np.savez_compressed(os.path.join(HERE, 'whole_arm.npz'), V=V.astype('f4'), N=N.astype('f4'), T=T.astype('i4'), UV=K.place(UV).astype('f4'), paint=paint.astype('f4'), W=W.astype('f4'))          # for the figure, dev/wizard56/whole.py
    return h, V, N, T, paint, W, K.place(UV), dict(S=S, C=C, L=L, nf=nf)
def save(folder, name, A):
    im = bpy.data.images.new(name, A.shape[1], A.shape[0], alpha=False); im.colorspace_settings.name = 'Non-Color'; im.pixels.foreach_set(np.concatenate([A[::-1], np.ones(A.shape[:2]+(1,))], -1).astype('f4').ravel()); im.filepath_raw = os.path.join(folder, name); im.file_format = 'PNG'; im.save(); bpy.data.images.remove(im)
def sleeve_of(m, cuff):
    L = END-CUFF; mid = (E-CUFF)/L
    with kit.tag('sleeve'):
        k = np.linspace(0, 1, 9); p = [A(0, .004*math.sin(q*5), CUFF+L*(1-q)) for q in k]; f0 = sleeve(p, [.082, .081, .079, .076, .072, .066, .059, .055, .057], 5, .14, 1, 0, .008, cap_=False)
        def f(u, v):
            P = f0(u, v); v = np.asarray(v, float); C = curve(p, v); q = ss(.05, .2, v)*(1-ss(.97, 1, v)); a = 2.2*np.sin(u+1)+.9*np.sin(2*u+v*11); w = np.sin(v*72+a)*(.35+.65*noise3(np.stack([np.sin(u)*1.2, np.cos(u)*1.2, v*15], 1)+3)); bend = np.exp(-((v-1+mid)/.07)**2); return C+(P-C)*(1+q*(.030+.055*bend)*(w+.45*np.sin(v*45-1.4*a+2)))[:, None]
        surf('sleeve', f, np.linspace(0, 1, 260), m, 110, .005, bands=[(.965, 1.0, cuff)] if cuff else ()); cord(f, .992, .0036, n=110)
def thin(P, N, T, C, I, share):
    """fewer triangles, with normals, paint read off the fine surface."""
    me = bpy.data.meshes.new('t'); me.from_pydata(P.tolist(), [], T.tolist()); ob = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(ob); d = ob.modifiers.new('d', 'DECIMATE'); d.ratio = share
    e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles(); Q = np.array([v.co[:] for v in e.vertices]); D = np.array([t.vertices[:] for t in e.loop_triangles]); ob.to_mesh_clear(); bpy.data.objects.remove(ob)
    tree = BVHTree.FromPolygons(P.tolist(), T.tolist()); B = np.zeros((len(Q), 3)); K = np.zeros((len(Q), 3), int)
    for i, q in enumerate(Q):
        x, _, f, _ = tree.find_nearest(q.tolist()); K[i] = T[f]; a, b, c = P[K[i]]; u, v, w = b-a, c-a, np.array(x[:])-a; uu, uv, vv, wu, wv = u@u, u@v, v@v, w@u, w@v; det = max(uu*vv-uv*uv, 1e-20); m, n = (vv*wu-uv*wv)/det, (uu*wv-uv*wu)/det; B[i] = np.clip([1-m-n, m, n], 0, 1); B[i] /= B[i].sum()
    mix = lambda X: (X[K]*B[..., None]).sum(1); M = mix(N); M /= np.maximum(np.linalg.norm(M, axis=1, keepdims=True), 1e-12)
    return (Q, M, D, mix(C), I[K[np.arange(len(Q)), B.argmax(1)]])
def main_():
    for m in ('tongue', 'bone', 'glass', 'lip'): mat(m)
    colors(); h, V, N, T, P, W, SKIN, attr = hand_(); assert np.isfinite(V).all() and np.isfinite(P).all(), 'invalid points'; parts = {}; skin_id = IDS.index('skin'); base = BASE
    for n, (m, c) in SLEEVES.items(): kit.MADE.clear(); sleeve_of(m, c); parts['Sleeve_'+n] = list(kit.MADE)
    G = lighter({k: [surface(e) for e in v] for k, v in parts.items()}); [shade(v, []) for v in G.values()]; K.bake(h, V, SKIN, T, attr, FOLDER, save); out = {'Hand': (V, N, T, P*base, np.full(len(V), skin_id))}; G = {k: [thin(*q[:5], SLEEVE_KEEPS) for q in v] for k, v in G.items()}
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
            u = me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv', q[L][:, [0, 1]].ravel()); u = me.uv_layers.new(name='UV2'); u.data.foreach_set('uv', np.stack([q[L][:, 2], 0*L-(k == 'Hand')], 1).ravel())
            # the third layer arrives as CUSTOM0: where the skin lies in skin.png. The -1 above says that there is one
            if k == 'Hand': u = me.uv_layers.new(name='Skin'); u.data.foreach_set('uv', (SKIN[:, ::-1] if s < 0 else SKIN).reshape(-1, 2).ravel())
            z = q[:, 2]; G_ = {}
            if k == 'Hand':
                a, b = ss(-.024, .016, z), ss(.014, .060, z); w = W.copy(); none = w[:, 0]+w[:, Z.I['Palm_R']]; fing = 1-none
                for n in bones: G_[short(n)] = w[:, Z.I[n]]*(1-a)
                rest = none+fing*a; G_['hand'] = none*(1-a); G_['wrist'] = rest*0+a*(1-b); far = ss(E-.045, E+.045, z); G_['forearm'] = a*b*(1-far); G_['upper'] = a*b*far
            else: far = ss(E-.075, E+.075, z); G_['forearm'] = 1-far; G_['upper'] = far
            names = list(G_); M = np.stack([G_[n] for n in names], 1); low = np.sort(M, 1)[:, -4][:, None] if M.shape[1] > 4 else 0; M = np.where(M >= low, M, 0); M /= M.sum(1, keepdims=True)
            for j, n in enumerate(names):
                g = ob.vertex_groups.new(name=n)
                for i in np.nonzero(M[:, j] > .002)[0]: g.add([int(i)], float(M[i, j]), 'REPLACE')
            ob.parent = rig; ob.modifiers.new('a', 'ARMATURE').object = rig; print('PART', side, k, len(q), len(tt))
        bpy.ops.export_scene.gltf(filepath=os.path.join(FOLDER, f'arm_{side}.glb'), export_format='GLB', export_animations=False, export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True, export_normals=True, export_texcoords=True)
main_()
