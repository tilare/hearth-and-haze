# Takes the artist's hand out of Godot XR Tools (CC0, see ASSETS.md) into artist_hand.npz: welded, quads back, once subdivided, with weights,
# poses (kept from the file that is there), the layout of its texture, which digit a nail belongs to, and the relief of its skin in millimeters.
# blender --background --python take.py -- <addons/godot-xr-tools/hands>
import bpy, bmesh, sys, os, numpy as np
SRC = sys.argv[-1]; HERE = os.path.dirname(os.path.abspath(__file__)); D = dict(np.load(os.path.join(HERE, 'artist_hand.npz'))); names = list(D['names'])
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=SRC+'/model/Hand_Nails_R.gltf'); m = next(q for q in bpy.data.objects if q.name.startswith('mesh_Hand')); m.modifiers.clear(); m.parent = None
bm = bmesh.new(); bm.from_mesh(m.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.join_triangles(bm, faces=bm.faces, angle_face_threshold=.7, angle_shape_threshold=.9, cmp_uvs=True, cmp_seam=True); bm.to_mesh(m.data)
q = m.modifiers.new('s', 'SUBSURF'); q.levels = 1; e = m.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = e.to_mesh(); M = np.array(m.matrix_world); V = np.array([v.co for v in me.vertices])@M[:3, :3].T+M[:3, 3]; W = np.zeros((len(V), len(names))); g = [x.name for x in m.vertex_groups]
for v in me.vertices:
    for x in v.groups:
        if g[x.group] in names: W[v.index, names.index(g[x.group])] = x.weight
four = lambda q: (list(q)+[q[2]])[:4]; uv = me.uv_layers[0].data; F = np.array([four(p.vertices) for p in me.polygons]); U = np.array([[uv[l].uv[:] for l in four(p.loop_indices)] for p in me.polygons]); W /= W.sum(1, keepdims=True)
# nails are the small pieces at the top right of the layout
c = U.mean(1); at = dict(Index=0, Middle=1, Ring=2, Little=3, Thumb=4); nf = np.full(len(F), -1); top = (c[:, 0] > .55) & (c[:, 1] > .78) & ~((c[:, 0] < .8) & (c[:, 1] < .87)) & ~((c[:, 0] < .82) & (c[:, 1] < .85))
for i in np.nonzero(top)[0]: n = names[int(W[F[i]].sum(0).argmax())].split('_')[0]; nf[i] = at.get(n, -1)
print('NAILS', [(n, int((nf == k).sum()), c[nf == k].mean(0).round(3).tolist() if (nf == k).any() else None) for n, k in at.items()], 'longest edge in the layout', np.abs(U-np.roll(U, 1, 1)).max().round(3), 'bad', int((np.ptp(U, axis=1).max(1) > .1).sum()))
def image(n): i = bpy.data.images.load(SRC+'/textures/'+n); i.colorspace_settings.name = 'Non-Color'; return np.array(i.pixels[:]).reshape(i.size[1], i.size[0], -1)          # rows from the bottom
n = image('hands_normal.png')[..., :3]*2-1; S = len(n); mask = np.zeros((S, S), bool)
for q in U:
    a = np.floor(q.min(0)*S).astype(int); b = np.ceil(q.max(0)*S).astype(int)
    if (b-a).max() < 60: mask[max(a[1], 0):b[1]+1, max(a[0], 0):b[0]+1] = True
z = np.maximum(n[..., 2], .25); gx, gy = -n[..., 0]/z*mask, -n[..., 1]/z*mask; fx, fy = np.meshgrid(np.fft.fftfreq(S)*2*np.pi, np.fft.fftfreq(S)*2*np.pi); k = fx**2+fy**2; k[0, 0] = 1
H = np.fft.ifft2((-1j*fx*np.fft.fft2(gx)-1j*fy*np.fft.fft2(gy))/k).real; blur = lambda a, s: np.fft.ifft2(np.fft.fft2(a)*np.exp(-k*s*s/2)).real; w = np.maximum(blur(mask.astype(float), 14), .05); H = (H-blur(H*mask, 14)/w)*mask
edge = np.linalg.norm(V[F]-V[np.roll(F, 1, 1)], axis=-1); flat = np.linalg.norm((U-np.roll(U, 1, 1))*S, axis=-1); mm = np.median((edge/np.maximum(flat, 1e-6))[flat > .5])*1000; print('SKIN one pixel is %.3f mm, relief %.2f to %.2f mm' % (mm, *np.percentile(H[mask]*mm, [1, 99]))); veins = 1-image('hands_occlusionRoughnessMetallic.png')[..., 1]/np.median(image('hands_occlusionRoughnessMetallic.png')[..., 1][mask])
print('CHANNELS', [np.percentile(image('hands_occlusionRoughnessMetallic.png')[..., k][mask], [1, 50, 99]).round(2).tolist() for k in range(3)])
keep = {k: v for k, v in D.items() if k.startswith('pose_') or k in ('names', 'heads', 'tails', 'par')}; np.savez_compressed(os.path.join(HERE, 'artist_hand.npz'), V=V, W=W, F=F, UV=U.astype('f4'), nail=nf.astype('i1'), relief=(H*mm).astype('f2'), veins=np.clip(veins, 0, 1).astype('f2'), **keep); print('DONE', len(V), len(F))
