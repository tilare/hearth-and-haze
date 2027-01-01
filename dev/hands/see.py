# Draws hands without the game, to judge a grip in seconds: see.sh [names] as in grips.json, or poses:<name>,<name> of the artist's. Into dev/b.jpg
import sys, os, json, math; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, '..')]; sys.dont_write_bytecode = True
import numpy as np, bpy, wizhand as Z
from mathutils import Matrix, Quaternion, Vector
SIZE = .78; OUT = os.path.join(HERE, '..', 'isolated'); h = Z.build(); order = [i for f in Z.FN for i in [Z.I[f'{f}_{q}_R'] for q in ('Metacarpal', 'Proximal', 'Intermediate', 'Distal', 'Tip') if f'{f}_{q}_R' in Z.I]]; ALL = json.load(open(os.path.join(OUT, 'held59.json')))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
sc = bpy.context.scene; sc.render.engine = 'BLENDER_WORKBENCH'; d = sc.display.shading; d.light = 'STUDIO'; d.color_type = 'OBJECT'; d.show_cavity = True; d.cavity_type = 'BOTH'; sc.render.resolution_x = sc.render.resolution_y = 420; sc.display.render_aa = '8'; cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 70; cd.clip_start = .01; sc.world = None or bpy.data.worlds.new('w'); d.background_type = 'VIEWPORT'; d.background_color = (.12, .10, .16)
def mesh(n, V, F, c): m = bpy.data.meshes.new(n); m.from_pydata(np.asarray(V).tolist(), [], [list(dict.fromkeys(map(int, f))) for f in F]); m.polygons.foreach_set('use_smooth', [True]*len(m.polygons)); o = bpy.data.objects.new(n, m); sc.collection.objects.link(o); o.color = c; return o
def shot(f, at, way, up, far): z = np.array(way, float); z /= np.linalg.norm(z); x = np.cross(up, z); x /= np.linalg.norm(x); y = np.cross(z, x); M = Matrix(np.vstack([np.column_stack([x, y, z, np.array(at)+z*far]), [0, 0, 0, 1]]).tolist()); cam.matrix_world = M; sc.render.filepath = f; bpy.ops.render.render(write_still=True)
a = sys.argv[sys.argv.index('--')+1:]; row = 0; jobs = []
for x in a:
    if x.startswith('poses:'): jobs += [('p', n) for n in (x[6:].split(',') if x[6:] != 'all' else list(Z.POSE))]
    else: jobs.append(('g', x))
for kind, n in jobs:
    obs = []
    if kind == 'p': V = Z.pose(h, Z.POSE[n])*SIZE; at = V[(h['V'][:, 2] < -.02)].mean(0); R = np.eye(3)
    else:
        name, _, seed = n.partition(':'); g = json.load(open(os.path.join(OUT, f'grip_{name}_{seed}.json'))) if seed else json.load(open(os.path.join(HERE, 'grips.json')))[name]; q = np.array(g['closed']).reshape(-1, 4); Rs = np.array([np.eye(3)]*len(Z.names))
        for i, v in zip(order, q): Rs[i] = np.array(Quaternion((v[3], v[0], v[1], v[2])).to_matrix())
        thing, flip = {'neck': ('lute', -1), 'strum': ('lute', 1)}.get(name, (name, 1)); R = np.array(g['basis']).T; V = Z.pose(h, Rs)*SIZE@R.T+np.array(g['origin']); at = np.array(g['at'])
        for p in ALL[thing]['parts']:
            if p['v'] and p['name'] not in ('Leaf', 'LeftPage', 'RightPage', 'Quill'): obs.append(mesh(p['name'], np.array(p['v']).reshape(-1, 3)*[flip, 1, 1], np.array(p['f']).reshape(-1, 3), (.35, .20, .11, 1)))
    F = h['F']; nail = h['nf'] >= 0; obs += [mesh('h', V, F[~nail], (.86, .58, .42, 1)), mesh('n', V, F[nail], (1, .86, .76, 1))]
    views = [R@np.array(v, float) for v in ((1, .25, 0), (-1, .2, 0), (.15, 1, .25), (-.6, .5, -.8), (.1, .35, 1), (-.3, -1, .1))]; up = [R@np.array(v, float) for v in ((0, 0, -1), (0, 0, -1), (0, 0, -1), (0, 1, 0), (0, 1, 0), (0, 0, -1))]
    for k, (v, u) in enumerate(zip(views, up)): shot(os.path.join(OUT, f'see_{row}_{k}.png'), at, v, u, .55)
    print('ROW', row, n); row += 1
    for o in obs: bpy.data.objects.remove(o)
