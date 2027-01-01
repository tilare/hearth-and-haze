# The wizard's arms as their owner sees them: own_l.glb and own_r.glb. bash arms.sh (Blender --background --python arms.py -- <folder>)
# The very hand of make.py, finer, on a straight arm, with a sleeve for every robe. In the file: fingers along -Z, thumb +Y, the palm of
# the right hand to -X, of the left one to +X, the origin where the palm begins; at the size of the whole wizard.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make import *; import make as MK
FOLDER = sys.argv[sys.argv.index('--')+1]; HS = MK.HS; W0 = .045*HS; LONG = .30
MK.TOL["hand"] = .00010; MK.TOL["sleeve"] = .00045
MK.twisted = lambda P: np.concatenate([turned(P, A(0, 0, 0), A(0, 0, 1), s*(ss(.16, 0, (P[:, 2]-W0)/LONG)+ss(.055, .020, P[:, 2]/HS))) for s in (1, -1)], 1)
SLEEVES = dict(Panel=('deep', None), Coat=('robe', 'trim'), Walk=('robe', None), Night=('robe', 'trim'))
def flesh():
    hand((0, 0, 0), (0, 0, -1), HS, 1, kit.LONG_, .40, .82, cell=.0019, forearm=[((W0+LONG*k)/HS, r/HS/.82) for k, r in ((.95, .0150), (.6, .0145), (.3, .0140), (.1, .0132))])
def sleeve_of(m, cuff):
    with kit.tag('sleeve'):
        p = [A(0, .004*math.sin(k*3), W0+LONG*(1-k)) for k in (0, .25, .5, .75, 1)]; f0 = sleeve(p, [.042, .039, .037, .038, .034], 5, .14, 1, 0, .008, cap_=False)
        def f(u, v):
            # folds of uneven depth that run askew and end, or it would look like beads on a string
            P = f0(u, v); v = np.asarray(v, float); C = curve(p, v); q = ss(.12, .45, v)*(1-ss(.95, 1, v)); a = 2.2*np.sin(u+1)+.9*np.sin(2*u+v*5); w = np.sin(v*34+a)*(.35+.65*noise3(np.stack([np.sin(u)*1.2, np.cos(u)*1.2, v*7], 1)+3)); return C+(P-C)*(1+q*(.10*w+.05*np.sin(v*21-1.4*a+2)))[:, None]
        surf('sleeve', f, np.linspace(0, 1, 170), m, 150, .005, bands=[(.93, 1.0, cuff)] if cuff else ()); cord(f, .985, .0036, n=120)
def own_w(P, cloth):
    W = {}; t = (P[:, 2]-W0)/LONG; far = ss(.25, 1, t); near = ss(.16, 0, t)*(0 if cloth else 1); q = P/HS; h = 0*t if cloth else ss(.055, .020, q[:, 2])
    put(W, 'elbow', far); put(W, 'forearm', (1-far)*(1-near)); put(W, 'wrist', (1-far)*near*(1-h)); w0 = (1-far)*near*h
    if cloth: return W
    F = {f: along(q, FING[f]) for f in FING}; dd = np.stack([F[f][0]-(.003 if f == 'thumb' else 0) for f in FING], 1); g = np.exp(-(dd-dd.min(1, keepdims=True))/.0022); g /= g.sum(1, keepdims=True)
    for i, f in enumerate(FING):
        t = F[f][1]; root = ss(-.060, -.080, q[:, 2]) if f != 'thumb' else ss(.0, .95, t)*ss(.034, .012, F[f][0]); w = w0*g[:, i]; put(W, 'hand', w*(1-root)); b, c = ss(.78, 1.22, t), ss(1.80, 2.20, t); put(W, f'{f}_0', w*root*(1-b)); put(W, f'{f}_1', w*root*b*(1-c)); put(W, f'{f}_2', w*root*b*c)
    return W
def main_():
    for m in ('tongue', 'bone', 'glass', 'lip'): mat(m)
    colors(); kit.MADE.clear(); flesh(); G = {'Hand': list(kit.MADE)}
    for n, (m, c) in SLEEVES.items(): kit.MADE.clear(); sleeve_of(m, c); G['Sleeve_'+n] = list(kit.MADE)
    G = lighter({k: [surface(e) for e in v] for k, v in G.items()}); shade(G['Hand'], []); [shade(v, []) for k, v in G.items() if k != 'Hand']
    for side, s in (('l', -1), ('r', 1)):
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
        for m in list(bpy.data.materials): bpy.data.materials.remove(m)
        to = lambda P: np.stack([P[..., 0]*s, -P[..., 2], -P[..., 1]], -1)          # what the file turns into the space above
        ad = bpy.data.armatures.new('Rig'); rig = bpy.data.objects.new('Rig', ad); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
        H = {'hand': (None, A(0, 0, W0), A(0, 0, -.045)), 'wrist': ('hand', A(0, 0, W0), A(0, 0, W0+.03)), 'forearm': ('wrist', A(0, 0, W0), A(0, 0, W0+LONG*.5)), 'elbow': ('forearm', A(0, 0, W0+LONG), A(0, 0, W0+LONG+.05))}
        for f, Q in FING.items():
            for j in range(3): H[f'{f}_{j}'] = ('hand' if j == 0 else f'{f}_{j-1}', Q[j]*HS, Q[j+1]*HS)
        for n, (p, h, t) in H.items():
            b = ad.edit_bones.new(n); b.head = Vector(V3(to(h))); b.tail = Vector(V3(to(t)))
            if p: b.parent = ad.edit_bones[p]
        bpy.ops.object.mode_set(mode='OBJECT'); mt = bpy.data.materials.new('Cloth')
        for k, parts in G.items():
            o = np.cumsum([0]+[len(q[0]) for q in parts[:-1]]); P, N, C, I = [np.concatenate([q[i] for q in parts]) for i in (0, 1, 3, 4)]; T = np.concatenate([q[2]+j for q, j in zip(parts, o)]); T = T[:, ::-1] if s < 0 else T
            # `to` alone mirrors, and so does s < 0
            T = T[:, ::-1]
            ob = as_mesh(k, V3(to(P)), T, to(N), rig, mt); me = ob.data; c = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); c.data.foreach_set('color', np.concatenate([np.clip(C*.5, 0, 1), (I*8/255)[:, None]], 1).ravel()); me.color_attributes.active_color = c
            L = T.ravel(); u = me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv', V3(P)[L][:, [0, 1]].ravel()); u = me.uv_layers.new(name='UV2'); u.data.foreach_set('uv', np.stack([V3(P)[L][:, 2], 0*L], 1).ravel()); weigh(ob, own_w(P, k != 'Hand'), len(P)); print('PART', side, k, len(P), len(T))
        bpy.ops.export_scene.gltf(filepath=os.path.join(FOLDER, f'own_{side}.glb'), export_format='GLB', export_animations=False, export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True, export_normals=True, export_texcoords=True)
if __name__ == '__main__': main_()
