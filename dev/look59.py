# Draws grips as fit59.py left them, without the game: the thing, the hand, and the forearm it leads to, at rest and in use.
# blender --background --python look59.py -- <out folder> <fit_*.json or names in grips59.json>; all at once: bash looks.sh
import sys, os, json, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np
from mathutils import Matrix, Vector
from hand59 import Hand, rot
HERE = os.path.dirname(os.path.abspath(__file__)); H = Hand(); ALL = json.load(open(os.path.join(HERE, 'isolated/held59.json'))); G = json.load(open(os.path.join(HERE, 'grips59.json'))); a = sys.argv[sys.argv.index('--')+1:]; to = a[0]
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; S.render.engine = 'BLENDER_WORKBENCH'; S.render.resolution_x = S.render.resolution_y = 340; q = S.display.shading; q.light = 'STUDIO'; q.color_type = 'OBJECT'; q.show_cavity = True; q.cavity_type = 'BOTH'; q.show_shadows = True; S.world = bpy.data.worlds.new('w'); S.view_settings.view_transform = 'Standard'
c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(c); S.camera = c; c.data.clip_start = .005; c.data.sensor_fit = 'VERTICAL'
def add(v, f, col):
    m = bpy.data.meshes.new('m'); m.from_pydata(np.asarray(v).tolist(), [], np.asarray(f).tolist()); m.polygons.foreach_set('use_smooth', [True]*len(m.polygons)); o = bpy.data.objects.new('m', m); o.color = (*col, 1); S.collection.objects.link(o); return o
def see(eye, at, up, fov, path):
    z = np.array(eye, float)-at; z /= np.linalg.norm(z); x = np.cross(up, z); x /= np.linalg.norm(x); y = np.cross(z, x); M = np.eye(4); M[:3, :3] = np.stack([x, y, z], 1); M[:3, 3] = eye; c.matrix_world = Matrix(M.tolist()); c.data.angle = math.radians(fov); S.render.filepath = path; bpy.ops.render.render(write_still=True)
for name in a[1:]:
    g = json.load(open(name)) if name.endswith('.json') else G[name]; n = os.path.basename(name).replace('.json', '').replace('fit_', ''); thing = g.get('thing') or n; size = 1. if n.startswith('below') else .78; flip = g.get('flip', 1)
    for o in list(bpy.data.objects):
        if o != c: bpy.data.objects.remove(o)
    for p in ALL[thing]['parts']:
        if p['v'] and p['name'] not in ('LeftPage', 'RightPage', 'Leaf'): add(np.array(p['v']).reshape(-1, 3)*[flip, 1, 1], np.array(p['f']).reshape(-1, 3), (.55, .55, .62))
    x = [*g['index'], *g['middle'], *g['ring'], *g['thumb'], g.get('close', 0)]; R = np.array(g['basis']).T; at = np.array(g['at']); hold = np.array(g['hold']); P = (H.pose(x)-hold)@R.T*size+at; add(P, H.F, (.85, .5, .32))
    w = R@((H.o['wrist']-hold)*size)+at; m = at*.5+P[(H.part < 4)].mean(0)*.5; poses = {'wand': [[1, 0, 0, .17, 0, .99, -.07, -.19, 0, .07, .99, -.51]], 'book': [[1, 0, 0, 0, 0, .988, .156, -.01, 0, -.156, .988, -.222]]}.get(thing, ALL[thing].get('poses', []))
    for i, p in enumerate(poses):
        T = np.array(p).reshape(3, 4); e = T[:, :3].T@(np.array([.33, -.5, 0])-T[:, 3])*[flip, 1, 1]; d = (e-w)/np.linalg.norm(e-w); s = np.cross(d, [0, 0, 1.]); s /= np.linalg.norm(s); u = np.cross(s, d); k = np.arange(16)*math.tau/16; ring = lambda t, r: w+d*t+(s*np.cos(k)[:, None]+u*np.sin(k)[:, None])*r; o = add(np.concatenate([ring(.0, .013), ring(.3, .015)]), [(j, (j+1) % 16, 16+(j+1) % 16, 16+j) for j in range(16)], (.3, .1, .45) if i == 0 else (.1, .35, .45))
        eye = T[:, :3].T@(-T[:, 3])*[flip, 1, 1]; up = T[:, :3].T@np.array([0, 1., 0]); see(eye, m, up, 34, f'{to}/l_{n}_{i}.png'); o.hide_render = i == 1
    for i, v in enumerate(((-.34, .10, .02), (-.05, .08, -.36), (.02, .36, .08), (.34, .08, -.06), (.05, -.33, .08), (.22, .12, .30))): see(m+np.array(v)*size/.78, m, np.array([0, 1., 0]) if abs(v[1]) < .3 else np.array([0, 0, -1.]), 36, f'{to}/l_{n}_{i+2}.png')
