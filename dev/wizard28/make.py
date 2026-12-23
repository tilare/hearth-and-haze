# The wizard of the mirror. Build it with: bash go.sh (blender --background --python make.py -- kaykit_mage.glb <out.glb>, with Blender 5.3)
# Skeleton and clips: KayKit Adventurers by Kay Lousberg (CC0). Everything else is made here. Z is up, it faces -Y.
import bpy, sys, math, random
from mathutils import Vector as V, Matrix
from math import sin, cos, pi, tau, exp
src, out = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
rig = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
for o in list(bpy.data.objects):
    if o.type == 'MESH': bpy.data.objects.remove(o)
KEEP = ['Idle','Unarmed_Idle','Walking_A','Walking_B','Walking_C','Sit_Chair_Idle','Sit_Chair_Down','Sit_Floor_Idle','Lie_Idle','Spellcast_Raise','Spellcasting','Use_Item','Interact','Cheer','Jump_Idle','Running_A','Walking_Backwards']
for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
rig.animation_data.action = None
for a in list(bpy.data.actions):
    if a.name not in KEEP: bpy.data.actions.remove(a)
# --- proportions: longer legs, closer together
K = 1.25; LIFT = .598 * K - .598; HIPX = .115
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT'); E = rig.data.edit_bones
gone = [b.name for b in E if 'IK' in b.name or 'control' in b.name]
for n in gone: E.remove(E[n])
for b in E: b.use_connect = False
pos = {b.name: (b.head.copy(), b.tail.copy()) for b in E}
def moved(n, p):
    s = 1 if p.x > 0 else -1
    if any(q in n for q in ['leg','foot','toes']): return V((HIPX * s, p.y * K, p.z * K))
    if n in ('root',): return p
    if n == 'hips': return p * K
    return p + V((0, 0, LIFT))
for n, (h, t) in pos.items(): E[n].head = moved(n, h); E[n].tail = moved(n, t)
def bone(n, parent, h, t):
    b = E.new(n); b.head = V(h); b.tail = V(t); b.parent = E[parent]; b.use_connect = False; return b
SH = 1.107 + LIFT; EYE = V((.121, -.168, 1.650)); ER = .112
NC = 12; RINGS = [.86, .73, .60, .48]
def robe_r(z):   # half widths of the robe at a height
    k = [(1.33,.135,.125),(1.24,.200,.160),(1.10,.235,.195),(.95,.228,.198),(.86,.218,.194),(.73,.315,.285),(.60,.390,.355),(.48,.445,.412)]
    if z >= k[0][0]: return k[0][1:]
    for a, b in zip(k, k[1:]):
        if z >= b[0]:
            t = (a[0]-z)/(a[0]-b[0]); t = t*t*(3-2*t)*.4+t*.6; return (a[1]+(b[1]-a[1])*t, a[2]+(b[2]-a[2])*t)
    return k[-1][1:]
def ang(i): return tau * i / NC
for i in range(NC):
    pts = []
    for z in RINGS: rx, ry = robe_r(z); pts.append((sin(ang(i))*rx, -cos(ang(i))*ry, z))
    p = 'hips'
    for j in range(3): bone(f'skirt_{i}_{j}', p, pts[j], pts[j+1]); p = f'skirt_{i}_{j}'
for s, d in (('l',1),('r',-1)):
    bone('sleeve_%s_0'%s, 'lowerarm.'+s, (d*.47,0,SH), (d*.59,0,SH)); bone('sleeve_%s_1'%s, 'sleeve_%s_0'%s, (d*.59,0,SH), (d*.71,0,SH))
    # the grips in dev/arms29.py are computed from these places: change them together
    bone('fingers.'+s, 'hand.'+s, (d*.870,.005,SH), (d*.913,.005,SH-.004)); bone('tips.'+s, 'fingers.'+s, (d*.913,.005,SH-.004), (d*.95,.005,SH-.014))
    bone('index.'+s, 'hand.'+s, (d*.866,-.032,SH), (d*.907,-.040,SH-.003)); bone('index_tip.'+s, 'index.'+s, (d*.907,-.040,SH-.003), (d*.945,-.0445,SH-.014))
    bone('thumb.'+s, 'hand.'+s, (d*.812,-.032,SH-.006), (d*.852,-.066,SH-.011)); bone('thumb_tip.'+s, 'thumb.'+s, (d*.852,-.066,SH-.011), (d*.892,-.089,SH-.020))
    bone('stache.'+s, 'head', (0,-.265,1.525), (d*.15,-.22,1.47))
    e = V((EYE.x*d, EYE.y, EYE.z)); bone('eye.'+s, 'head', e, e+V((0,-.09,0))); bone('lid_up.'+s, 'head', e, e+V((0,-.09,0))); bone('lid_low.'+s, 'head', e, e+V((0,-.09,0)))
    bone('brow.'+s, 'head', (d*.12,-.21,1.775), (d*.12,-.30,1.775))
bone('jaw', 'head', (0,-.10,1.50), (0,-.21,1.47))
BZ = [(0,-.262,1.33),(0,-.312,1.20),(0,-.350,1.08),(0,-.334,.97),(0,-.318,.86)]     # these are final measures: it hangs in front of the robe
bone('mouth', 'head', (0,-.195,1.478), (0,-.30,1.478)); bone('hat_eye', 'head', (0,-.262,1.905), (0,-.36,1.905))
p = 'jaw'
for j in range(4): bone(f'beard_{j}', p, BZ[j], BZ[j+1]); p = f'beard_{j}'
HP = [(0,.004,1.80),(0,.006,1.93),(0,.016,2.05),(.004,.040,2.17),(.022,.088,2.285),(.060,.160,2.372),(.108,.240,2.392),(.140,.300,2.345)]
HT = [HP[1],HP[2],HP[3],HP[4],HP[5],HP[7]]
p = 'head'
for j in range(1,5): bone(f'hat_{j}', p, HT[j], HT[j+1]); p = f'hat_{j}'
HEAD = 1.24; Q = .80; NECK0 = 1.241+LIFT; HIP0 = .598*K
def zmap(z): return z*.96 if z < HIP0 else HIP0*.96+(z-HIP0)*Q
def warp(p, kind):
    if kind == 'final': return V(p)
    if kind == 'head': c = V((0,0,NECK0)); return V((0,0,zmap(NECK0)))+(p-c)*HEAD
    if kind == 'arm':
        x = abs(p.x); x2 = x if x < .2 else .2+(x-.2)*.97 if x < .71 else x-.0153; return V((math.copysign(x2,p.x), p.y, zmap(SH)+(p.z-SH)))
    if kind == 'leg': return V((p.x, p.y*.96, p.z*.96))
    return V((p.x, p.y, zmap(p.z)))
def kind_of(b):
    n = b.name
    if 'beard' in n: return 'final'
    if n == 'head' or any(q.name == 'head' for q in b.parent_recursive): return 'head'
    if any(q in n for q in ['arm','wrist','hand','sleeve','finger','thumb']): return 'arm'
    return 'leg' if any(q in n for q in ['leg','foot','toes']) else 'body'
for b in E: k0 = kind_of(b); h, t = warp(b.head.copy(),k0), warp(b.tail.copy(),k0); b.head = h; b.tail = t
kinds = []
def part(k):
    kinds.append((len(vs), k))
bpy.ops.object.mode_set(mode='OBJECT')
for a in bpy.data.actions:
  for bag in [g for l in a.layers for t in l.strips for g in t.channelbags]:
    for f in list(bag.fcurves):
        n = f.data_path.split('"')[1] if '"' in f.data_path else ''
        if n in gone or 'scale' in f.data_path: bag.fcurves.remove(f); continue
        if n == 'hips' and 'location' in f.data_path:
            for q in f.keyframe_points: q.co.y *= K*.96; q.handle_left.y *= K*.96; q.handle_right.y *= K*.96
# --- materials: solid colors, as in the room
def lin(h): return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4))+(1,)
COL = dict(robe='5b2a78', lining='2f1546', trim='3a1650', cape_trim='3a1650', cuff_trim='3a1650', hat='5b2a78', hat_lining='2f1546', hat_band='3a1650', gold='d99a34', skin='cf8f63', beard='e6e0d8', boot='6e3f24', sole='3c2012', stocking='3a2b4d', eye='f6ecd2', mouth='2a0c18', cord='e8b04a')
mats = {}
for n, h in COL.items():
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = lin(h); b.inputs['Roughness'].default_value = .25 if n in ('eye',) else .9; m.use_backface_culling = False; mats[n] = m
names = list(mats); vs, fs, fm, wt, uvs, col = [], [], [], [], [], []
def add(v, f, m, w, uv=None, c=None):
    # uv: for every face, one pair per corner. c: for every vertex, how open it lies (1) or how deep in a fold (0), and its blush.
    o = len(vs); vs.extend(v); wt.extend(w); fs.extend([tuple(i+o for i in q) for q in f]); fm.extend(m); uvs.extend(uv or [[(0,0)]*len(q) for q in f]); col.extend(c or [(1,0)]*len(v))
def spline(p, t):   # Catmull-Rom through tuples of any length, t from 0 to 1
    n = len(p)-1; x = min(max(t,0),1)*n; i = min(int(x), n-1); u = x-i; a,b,c,d = p[max(i-1,0)], p[i], p[i+1], p[min(i+2,n)]
    return tuple(.5*((2*b[k])+(-a[k]+c[k])*u+(2*a[k]-5*b[k]+4*c[k]-d[k])*u*u+(-a[k]+3*b[k]-3*c[k]+d[k])*u**3) for k in range(len(b)))
def tube(path, sides, steps, mat, weight, up=(0,0,1), shape=None, cap=True, ts=None, tint=None):
    """path: x y z rx ry. rx runs along side = dir x up, ry along the other. shape(t, a) scales the radius."""
    v, f, m, w, C = [], [], [], [], []; T = ts or [i/steps for i in range(steps+1)]
    for t in T:
        q = spline(path, t); c = V(q[:3]); d = (V(spline(path, min(t+.01,1))[:3])-V(spline(path, max(t-.01,0))[:3])).normalized(); s = d.cross(V(up)).normalized(); n = s.cross(d).normalized()
        for i in range(sides):
            a = tau*i/sides; r = shape(t, a) if shape else 1; p = c+s*(cos(a)*max(q[3],.0005)*r)+n*(sin(a)*max(q[4],.0005)*r); v.append(p); w.append(weight(p, t, a)); C.append(tint(t, a) if tint else (1,0))
    R = len(T)
    for j in range(R-1):
        for i in range(sides):
            k = (i+1)%sides; f.append((j*sides+i, (j+1)*sides+i, (j+1)*sides+k, j*sides+k)); m.append(names.index(mat(j, i, T[j]) if callable(mat) else mat))
    if cap:
        for j in (0, R-1):
            f.append(tuple(j*sides+i for i in (reversed(range(sides)) if j else range(sides)))); m.append(names.index(mat(max(j-1,0),0,T[j]) if callable(mat) else mat))
    add(v, f, m, w, None, C)
def ball(c, r, mat, weight, seg=16, rings=10, axis=None):
    """mat(colatitude 0..1) may be a function; the pole points to axis."""
    c = V(c); r = V(r) if hasattr(r,'__len__') else V((r,r,r)); M = V(axis or (0,0,1)).to_track_quat('Z','Y').to_matrix(); v, f, m, w = [], [], [], []
    for j in range(rings+1):
        for i in range(seg):
            b = pi*j/rings; a = tau*i/seg; d = M @ V((sin(b)*cos(a), sin(b)*sin(a), cos(b))); p = c+V((d.x*r.x,d.y*r.y,d.z*r.z)); v.append(p); w.append(weight(p) if callable(weight) else weight)
    for j in range(rings):
        for i in range(seg):
            k = (i+1)%seg; f.append((j*seg+i,(j+1)*seg+i,(j+1)*seg+k,j*seg+k)); m.append(names.index(mat((j+.5)/rings) if callable(mat) else mat))
    add(v, f, m, w)
def mix(*q):
    o = {}
    for n, x in q:
        if x > .003: o[n] = o.get(n,0)+x
    s = sum(o.values()); return {n: x/s for n, x in o.items()}
def ss(a, b, x): t = min(max((x-a)/(b-a),0),1); return t*t*(3-2*t)
def loft(rows, sides, mat, weight, point, flip=False, uv=None, tint=None):
    """rows of values, point(row, angle) gives the place. Closed around, open at both ends. uv(row number, turn 0..1) for embroidery."""
    v, w, f, m, U, C = [], [], [], [], [], []
    for r in rows:
        for i in range(sides): a = tau*i/sides; p = point(r, a); v.append(p); w.append(weight(p, r, a)); C.append(tint(r, a) if tint else (1,0))
    for j in range(len(rows)-1):
        for i in range(sides):
            k = (i+1)%sides; q = (j*sides+i, (j+1)*sides+i, (j+1)*sides+k, j*sides+k); u = [uv(j,i/sides),uv(j+1,i/sides),uv(j+1,(i+1)/sides),uv(j,(i+1)/sides)] if uv else [(0,0)]*4
            f.append(q[::-1] if flip else q); U.append(u[::-1] if flip else u); m.append(names.index(mat(j, i)))
    add(v, f, m, w, U, C)
def fused(make, voxel, rounds, mat, weight, tint=None):
    """Whatever make() adds becomes one smooth skin."""
    global vs, fs, fm, wt, uvs, col
    keep = (vs, fs, fm, wt, uvs, col); vs, fs, fm, wt, uvs, col = [], [], [], [], [], []; make(); me = bpy.data.meshes.new('x'); me.from_pydata(vs, [], fs); vs, fs, fm, wt, uvs, col = keep
    o = bpy.data.objects.new('x', me); bpy.context.collection.objects.link(o); q = o.modifiers.new('r','REMESH'); q.mode = 'VOXEL'; q.voxel_size = voxel; q = o.modifiers.new('s','SMOOTH'); q.factor = .5; q.iterations = rounds
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); v = [x.co.copy() for x in e.vertices]; f = [tuple(x.vertices) for x in e.polygons]; bpy.data.objects.remove(o)
    add(v, f, [names.index(mat)]*len(f), [weight(p) for p in v], None, [tint(p) for p in v] if tint else None)
# --- the robe: folds grow toward the hem; it turns inward there, so cloth has a thickness
def body_w(p, z, a):
    if z > .86: return mix(('chest', ss(1.02,1.16,z)), ('spine', ss(.84,.98,z)*(1-ss(1.02,1.16,z))), ('hips', 1-ss(.84,.98,z)))
    x = (a % tau)/tau*NC; i = int(x) % NC; u = x-int(x); u = u*u*(3-2*u); o = []
    seg = next((j for j in range(3) if z >= RINGS[j+1]-1e-4), 2); t = min(max((RINGS[seg]-z)/(RINGS[seg]-RINGS[seg+1]),0),1)
    top = 1-ss(.86,.78,z) if False else ss(.78,.86,z)
    for c, q in ((i,1-u),((i+1)%NC,u)):
        o += [(f'skirt_{c}_{seg}', q*(.5+.5*min(t*2,1) if seg else 1)*(1-top)), (f'skirt_{c}_{max(seg-1,0)}', q*(.5-.5*min(t*2,1) if seg else 0)*(1-top))]
    return mix(('hips', top), *o)
def fold(z, a):
    g = ss(.92,.52,z); return 1+g*(.050*sin(9*a+.6)+.030*sin(5*a+2.1)+.018*sin(14*a+1.0))+.012*sin(6*a+1)*(1-g)
S = 144
ZO = [1.36,1.30,1.22,1.14,1.06,.98,.92,.88,.86,.84,.80,.74,.69,.64,.60,.575,.55,.525,.50,.475,.45,.425,.412,.40]
ZF = lambda z: z if z > .86 else .86-(.86-z)*.38/.46
zs = [ZF(z) for z in ZO]
rows = [(z,0) for z in zs]+[(ZF(.392),.010),(ZF(.40),.024),(ZF(.46),.030),(ZF(.56),.032),(ZF(.66),.034)]
def robe_p(r, a):
    z, inn = r; rx, ry = robe_r(z); g = fold(z,a); return V((sin(a)*(rx*g-inn), -cos(a)*(ry*g-inn), z+(.012*sin(4*a+1)+.008*sin(7*a))*ss(.62,.48,z)))
BAND = (.575,.425)
def robe_m(j, i):
    if j >= len(ZO)-1: return 'lining'
    return 'trim' if BAND[0] >= ZO[j] > BAND[1]+.001 else 'robe'
loft(rows, S, robe_m, lambda p, r, a: body_w(p, r[0], a), robe_p, uv=lambda j, u: (u*20, (BAND[0]-ZO[min(j,len(ZO)-1)])/(BAND[0]-BAND[1])), tint=lambda r, a: (.72+.28*min(max((fold(r[0],a)-.93)/.13,0),1) if ss(.95,.45,r[0]) > .1 else 1, 0))
# --- the cape over the shoulders, which hides where the sleeves begin
def cape_r(u): return spline([(1.405,.150,.140),(1.385,.170,.158),(1.345,.235,.185),(1.275,.318,.240),(1.18,.368,.288),(1.07,.410,.330)], u)
cu = [0,.08,.16,.25,.33,.42,.5,.58,.65,.70,.74,.78,.82,.86,.90,.94,.97,1.0]; crow = [(u,0) for u in cu]+[(1.0,.012),(.9,.022),(.7,.026)]
def cape_p(r, a):
    z, rx, ry = cape_r(r[0]); g = 1+ss(.3,1,r[0])*(.030*sin(8*a+.4)+.018*sin(13*a+2)); dip = ss(.4,1,r[0]); r2 = 1-.22*ss(.0,.8,cos(a)); fz = -.05*cos(a)*dip   # longer at the back, open to the beard in front
    side = abs(sin(a)); return V((sin(a)*(rx*g-r[1]), -cos(a)*(ry*g-r[1])*r2, z-fz*-1-.045*side**2*dip))
def cape_w(p, r, a):
    s = 'l' if p.x > 0 else 'r'; q = ss(.10,.30,abs(p.x))*ss(.25,.9,r[0])*.62; return mix(('chest',1-q),('upperarm.'+s,q))
loft(crow, S, lambda j, i: 'lining' if j >= len(cu)-1 else 'cape_trim' if .699 <= cu[j] < .939 else 'robe', cape_w, cape_p, uv=lambda j, u: (u*18, (cu[min(j,len(cu)-1)]-.70)/.24), tint=lambda r, a: (.8+.2*(.5+.5*sin(8*a+.4)),0))
# the collar, standing up and turned over
loft([0,1,2,3,4,5,6], 64, lambda j, i: 'gold' if j == 3 else 'lining' if j > 3 else 'robe', lambda p, r, a: mix(('chest',.7),('head',.3)),
     lambda r, a: (lambda q: V((sin(a)*q[1], -cos(a)*q[1]*.95+.01, q[0]+.035*(.5-.5*cos(a))-.03*(.5+.5*cos(a)))))([(1.375,.150),(1.41,.165),(1.445,.192),(1.462,.212),(1.462,.200),(1.43,.170),(1.38,.140)][r]), flip=True)
# --- arms, sleeves, hands
def groove(x): return (1-abs(sin(x*.5)))**2.2
def eye_uv(o, c, look):      # the distance from the pupil's middle is the angle, 1 on the far side
    side = V((0,0,1)).cross(look).normalized(); high = look.cross(side)
    g = []
    for i in range(o, len(vs)):
        p = (V(vs[i])-c).normalized(); b = math.acos(max(-1,min(1,p.dot(look))))/pi; q = V((p.dot(side),p.dot(high))); q = q.normalized() if q.length > 1e-6 else q; g.append((.5+.5*b*q.x,.5+.5*b*q.y))
    for k, f in enumerate(fs):
        if f[0] >= o: uvs[k] = [g[i-o] for i in f]
arm_from = {}
for s, d in (('l',1),('r',-1)):
    def aw(p, t=0, a=0, s=s, d=d):
        x = p.x*d; e = ss(.40,.51,x); h = ss(.742,.80,x); k = ss(.66,.745,x); return mix(('upperarm.'+s,(1-e)),('lowerarm.'+s,e*(1-h)*(1-k)),('wrist.'+s,e*(1-h)*k),('hand.'+s,h))
    part('arm')
    arm_from[s] = len(vs)
    def arm(p, *_, s=s, d=d):
        x = p.x*d; e = ss(.40,.51,x); h = ss(.735,.805,x); g = ss(.855,.895,x); t = ss(.895,.935,x)
        # thumb or hand: whichever line is closer, with a soft border between them
        a, ab = V((x-.815,p.y+.034)), V((.077,-.055)); k = max(0,min(1,a.dot(ab)/ab.dot(ab))); q = V((x-.84,p.y+.029)), V((.10,-.015)); m = max(0,min(1,q[0].dot(q[1])/q[1].dot(q[1])))
        th = ss(-.010,.016,(q[0]-q[1]*m).length-(a-ab*k).length)*ss(-.1,.45,k) if -p.y > .02 else 0
        i = ss(.007,.020,-p.y)*(1-th); tt = ss(.30,.62,k); o = h*(1-th)*(1-i)
        return mix(('upperarm.'+s,1-e),('lowerarm.'+s,e*(1-h)*(1-ss(.66,.745,x))),('wrist.'+s,e*(1-h)*ss(.66,.745,x)),('thumb.'+s,h*th*(1-tt)),('thumb_tip.'+s,h*th*tt),('hand.'+s,h*(1-th)*(1-g)),('index.'+s,h*i*g*(1-t)),('index_tip.'+s,h*i*g*t),('fingers.'+s,o*g*(1-t)),('tips.'+s,o*g*t))
    def limb(d=d):
        n = lambda p, *_: {}
        tube([(d*x,0,SH,r,r) for x,r in [(.22,.050),(.35,.041),(.454,.037),(.58,.036),(.70,.030),(.79,.031),(.83,.030)]], 14, 16, 'skin', n)
        ball((d*.835,.002,SH-.004), (.056,.052,.031), 'skin', {}, 16, 12)
        for y, l, q in [(-.036,.078,.0165),(.004,.088,.0172),(.043,.074,.0160)]:
            tube([(d*.850,y*.85,SH,q,q),(d*(.862+l*.40),y*1.10,SH,q*1.02,q),(d*(.862+l*.80),y*1.22,SH-.008,q,q),(d*(.862+l*1.02),y*1.24,SH-.015,q*.7,q*.7),(d*(.862+l*1.08),y*1.24,SH-.017,q*.2,q*.2)], 12, 14, 'skin', n)
        tube([(d*.800,-.016,SH-.004,.021,.021),(d*.832,-.050,SH-.008,.020,.019),(d*.862,-.074,SH-.014,.018,.017),(d*.886,-.086,SH-.019,.012,.012),(d*.892,-.089,SH-.020,.004,.004)], 12, 12, 'skin', n)
    fused(limb, .0062, 5, 'skin', arm)
    def sw(p, t=0, a=0, s=s, d=d):
        x = p.x*d; e = ss(.38,.50,x); b0 = ss(.47,.57,x); b1 = ss(.57,.69,x); return mix(('upperarm.'+s,1-e),('lowerarm.'+s,e*(1-b0)),('sleeve_%s_0'%s,e*b0*(1-b1)),('sleeve_%s_1'%s,e*b0*b1))
    prof = [(.20,.108),(.26,.102),(.32,.096),(.38,.094),(.43,.096),(.48,.104),(.53,.118),(.57,.133),(.605,.147),(.63,.156),(.655,.165),(.68,.173),(.700,.179),(.710,.181),(.714,.176),(.706,.166),(.66,.145),(.58,.100)]
    def sp(r, a, d=d):
        x, q = prof[r]; g = 1+ss(.46,.70,x)*(.045*sin(6*a)+.028*sin(9*a+1)); g += .018*sin(x*52)*(1-ss(.44,.6,x)); return V((d*x, d*sin(a)*q*g, SH+cos(a)*q*g-.02*ss(.46,.70,x)))
    loft(list(range(len(prof))), 72, lambda j, i: 'lining' if j >= 13 else 'cuff_trim' if 8 <= j < 12 else 'robe', lambda p, r, a: sw(p), sp, uv=lambda j, u: (u*12, (prof[j][0]-.605)/.095), tint=lambda r, a: (.78+.22*(.5+.5*sin(6*a)),0))
    arm_from[s] = (arm_from[s], len(vs))
    # --- legs and boots
    def lw(p, *_, s=s):
        n = ss(.42,.32,p.z); k = ss(.21,.15,p.z); return mix(('upperleg.'+s,1-n),('lowerleg.'+s,n*(1-k)),('foot.'+s,k))
    X = d*HIPX; part('leg')
    tube([(X,0,.66,.052,.052),(X,-.004,.50,.043,.043),(X,-.008,.365,.039,.039),(X,.010,.25,.034,.034),(X,.02,.17,.032,.032)], 20, 40, 'stocking', lw, up=(0,1,0), tint=lambda t,a: (1,t))
    def fw(p, *_, s=s):
        k = ss(.23,.15,p.z); t = ss(-.10,-.17,p.y)*(k); return mix(('lowerleg.'+s,1-k),('foot.'+s,k-t),('toes.'+s,t))
    o = len(vs)
    tube([(X,.024,.235,.070,.070),(X,.024,.19,.067,.069),(X,.024,.14,.074,.080),(X,-.012,.088,.086,.090),(X*1.04,-.09,.074,.094,.080),(X*1.08,-.185,.074,.099,.080),(X*1.10,-.262,.072,.080,.066),(X*1.10,-.300,.071,.050,.044),(X*1.10,-.318,.070,.010,.010)], 28, 44, lambda j,i,t: 'boot', fw, up=(0,1,.35))
    for q in range(o, len(vs)): vs[q].z = max(vs[q].z, .012)
    tube([(X+.079*cos(a),.024+.079*sin(a),.235+.006*sin(3*a+d),.016,.022) for a in [tau*i/16 for i in range(17)]], 12, 48, 'sole', fw, cap=False)
    o = len(vs)   # the sole
    loft([(.0,.97),(.0,1),(.020,1.035),(.027,1.02),(.030,.96)], 48, lambda j,i:'sole', lambda p,r,a: fw(V((p.x,p.y,0))), lambda r,a: V((X*1.05+sin(a)*(.098+.012*cos(a))*r[1], -.135-cos(a)*.182*r[1], r[0])), flip=True)
    # --- eye, lids, brow, ear
    part('head')
    e = V((EYE.x*d,EYE.y,EYE.z)); look = V((d*.16,-1,-.02)).normalized()
    o = len(vs); ball(e, ER, 'eye', {'eye.'+s:1}, 36, 28, axis=look); eye_uv(o, e, look)
    for n, lo, hi, q in (('lid_up.'+s,0,.50,1.085),('lid_low.'+s,.50,1,1.065)):      # half shells about the axis through the eye
        v,f,m,w = [],[],[],[]; A,B = 32,16
        for j in range(B+1):
            for i in range(A+1):
                a = pi*i/A; b = (lo if lo else -.0)*pi+(pi*.5)*(j/B); el = pi/2-b if not lo else -(b-pi/2); th = a-pi/2
                p = V((sin(th)*1.0, -cos(th)*cos(el), cos(th)*sin(el))); v.append(e+p*ER*(q-.05*(1 if j==(B if not lo else 0) else 0))); w.append({n:1})
        for j in range(B):
            for i in range(A): f.append((j*(A+1)+i,(j+1)*(A+1)+i,(j+1)*(A+1)+i+1,j*(A+1)+i+1)); m.append(names.index('skin'))
        add(v,f,m,w)
    tube([(d*.020,-.262,1.744,.007,.009),(d*.045,-.280,1.758,.015,.018),(d*.085,-.292,1.773,.018,.023),(d*.135,-.284,1.782,.017,.022),(d*.190,-.248,1.776,.013,.017),(d*.235,-.195,1.760,.008,.010),(d*.262,-.155,1.744,.002,.002)], 18, 40, 'beard', lambda p,t,a,s=s: {'brow.'+s:1}, shape=lambda t,a: 1-.16*groove(a*4+t*7), tint=lambda t,a: (1-.45*groove(a*4+t*7),0))
    # the ear: a rolled rim, a hollow, a fold inside it, and a lobe
    c0 = V((d*.283,.022,1.612)); out_ = V((d*.80,-.60,0)).normalized(); back = V((d*.60,.80,0)).normalized(); v,f,m,w,C = [],[],[],[],[]; A,B = 40,22
    for j in range(B+1):
        q = j/B; front = q <= .64; k = q/.64 if front else 1-(q-.64)/.36
        for i in range(A):
            a = tau*i/A; wide = .058*(.74+.30*sin(a)-.06*sin(3*a))*(1.08 if cos(a) > 0 else .74); high = .096*(1.0 if sin(a) > 0 else .92)
            if front: h = .034*exp(-((k-.84)/.12)**2)*(1-.75*max(0,-cos(a))**2*(1 if sin(a)<.6 else 0)) - .026*(1-ss(.0,.66,k)) + .024*exp(-((k-.50)/.10)**2)*max(0,cos(a-.5))
            else: h = -.004-.026*sin(min(k,1)*pi*.5+pi*.5) if k < 1 else 0
            v.append(c0+back*(cos(a)*wide*k+.012)+V((0,0,sin(a)*high*k))+out_*(h+.012)); w.append({'head':1}); C.append((1-.85*(1-ss(.10,.44,k))-.45*exp(-((k-.68)/.07)**2)*max(0,cos(a-.5)) if front else 1, .55*ss(.5,1,k)))
    for j in range(B):
        for i in range(A):
            k = (i+1)%A; q = (j*A+i,(j+1)*A+i,(j+1)*A+k,j*A+k); f.append(q if d > 0 else q[::-1]); m.append(names.index('skin'))
    add(v,f,m,w,None,C)
# --- head
part('head')
def face():
    n = lambda *_: {}
    ball((0,0,1.640), (.285,.240,.240), 'skin', {}, 40, 28); ball((0,-.02,1.545), (.245,.215,.165), 'skin', {}, 32, 20)
    tube([(0,-.205,1.655,.020,.024),(0,-.262,1.620,.030,.032),(0,-.300,1.580,.045,.043),(0,-.297,1.553,.038,.034),(0,-.262,1.535,.014,.012)], 20, 20, 'skin', n, up=(0,1,.6))
    for d in (1,-1):
        ball((d*.222,-.105,1.648), (.045,.078,.100), 'skin', {}, 20, 14)      # the temple, over the corner of the eye
        ball((d*.036,-.268,1.556), (.026,.028,.022), 'skin', {}, 14, 10); ball((d*.165,-.158,1.545), (.066,.052,.052), 'skin', {}, 16, 12)
    tube([(0,-.13,1.42,.060,.060),(0,.0,1.28,.062,.062)], 16, 5, 'skin', n)
fused(face, .0090, 16, 'skin', lambda p: {'head':1}, lambda p: (1, .75*exp(-((p.x/.06)**2+((p.y+.30)/.05)**2+((p.z-1.572)/.05)**2))+.45*exp(-(((abs(p.x)-.19)/.055)**2+((p.z-1.53)/.05)**2))*(1 if p.y < -.05 else 0)))
ball((0,-.195,1.478), (.082,.056,.042), 'mouth', {'mouth':1}, 20, 12)
# hair at the back
tube([(0,.04,1.80,.250,.215),(0,.085,1.70,.276,.190),(0,.120,1.58,.272,.155),(0,.152,1.47,.236,.100),(0,.200,1.39,.205,.055),(0,.238,1.31,.140,.040),(.004,.262,1.25,.060,.022),(.012,.268,1.22,.004,.004)], 84, 40, 'beard', lambda p,t,a: {'head':1}, up=(0,1,0), shape=lambda t,a: 1-.055*groove(a*8+sin(t*5+a)*1.2), tint=lambda t,a: (1-.5*groove(a*8+sin(t*5+a)*1.2),0))
part('final')
# --- beard: hangs from the jaw in locks, and moustache on the head
def bw(p, t, a):
    z = p.z; zz = [b[2] for b in BZ]
    if z > zz[0]-.01: return mix(('jaw',1))
    x = next((k for k in range(4) if z >= zz[k+1]), 3); u = min(max((zz[x]-z)/(zz[x]-zz[x+1]),0),1); names4 = ['jaw','beard_0','beard_1','beard_2','beard_3']
    # each joint is halfway between two bones, so the weights meet there from both sides
    if u < .5: return mix((names4[x], .5-u), (names4[x+1], .5+u))
    return mix((names4[x+1], 1.5-u), (names4[min(x+2,4)], u-.5))
wave = lambda t, a: a*8+1.3*sin(t*4.2+a*1.0)+.6*sin(t*9)
tube([(0,-.186,1.330,.205,.055),(0,-.226,1.292,.236,.080),(0,-.272,1.225,.246,.092),(0,-.318,1.145,.228,.088),(0,-.346,1.065,.186,.078),(0,-.336,.985,.136,.064),(.002,-.326,.920,.084,.046),(.010,-.318,.868,.036,.026),(.026,-.322,.832,.003,.003)], 96, 56, 'beard', bw, up=(0,1,0), shape=lambda t,a: 1-.115*groove(wave(t,a))*ss(0,.12,t), tint=lambda t,a: (1-.75*groove(wave(t,a))*ss(0,.12,t),0))
part('head')
for d, s in ((1,'l'),(-1,'r')):
    tube([(d*.262,-.085,1.690,.002,.003),(d*.262,-.092,1.655,.012,.020),(d*.250,-.098,1.600,.026,.038),(d*.226,-.112,1.525,.040,.052),(d*.182,-.140,1.46,.046,.054),(d*.140,-.170,1.41,.030,.034),(d*.12,-.18,1.39,.004,.004)], 24, 26, 'beard', lambda p,t,a: mix(('head',1-ss(.4,1,t)),('jaw',ss(.4,1,t))), shape=lambda t,a: 1-.10*groove(a*4+t*5), tint=lambda t,a: (1-.45*groove(a*4+t*5),0))
    tube([(d*.002,-.268,1.530,.018,.020),(d*.040,-.282,1.526,.031,.034),(d*.090,-.268,1.502,.032,.035),(d*.138,-.236,1.462,.024,.026),(d*.176,-.216,1.434,.014,.015),(d*.204,-.212,1.440,.007,.007),(d*.218,-.212,1.456,.001,.001)], 24, 44, 'beard', lambda p,t,a,s=s,d=d: mix(('head',1-ss(.0,.05,p.x*d)),('stache.'+s,ss(.0,.05,p.x*d))), shape=lambda t,a: 1-.13*groove(a*4+t*6), tint=lambda t,a: (1-.45*groove(a*4+t*6),0))
# --- hat
NH = len(HP)-1
def hat_frame(t):
    c = V(spline(HP,t)); d = (V(spline(HP,min(t+.01,1)))-V(spline(HP,max(t-.01,0)))).normalized(); q = V((0,0,1)).rotation_difference(d); return c, q @ V((1,0,0)), q @ V((0,1,0)), d
# where along the spine, half widths, and height above it; the brim comes first, from below
HR = [(0,.262,.236,.004),(0,.300,.272,-.004),(0,.345,.318,-.012),(0,.380,.354,-.019),(0,.397,.371,-.021),(0,.403,.377,-.015),(0,.398,.372,-.008),(0,.375,.349,-.003),(0,.342,.315,.006),(0,.312,.284,.018),(0,.292,.263,.034)]
def crown(t): return spline([(.283,.253),(.254,.229),(.216,.199),(.166,.156),(.114,.109),(.070,.068),(.036,.036),(.004,.004)], t)
HN = len(HR); ts_ = [.028+.972*k/58 for k in range(59)]
for t in ts_: HR.append((t,)+crown(t)+(.034*(1-ss(.0,.10,t)),))
def hat_p(r, a, up=0.0):
    t, rx, ry, h = r; c, x, y, d = hat_frame(t); brim = ss(.29,.40,rx) if t == 0 else 0
    g = 1+ss(.10,.3,t)*(1-ss(.85,1,t))*(.030*sin(t*30+sin(a)*1.6)+.018*sin(2*a+t*14))
    return c+x*(sin(a)*(rx*g+up))-y*(cos(a)*(ry*g+up))+d*h+V((0,0,brim*(.016*sin(2*a+.9)+.012*sin(3*a+.2)-.016*(.5-.5*cos(a))+.010+.026*max(cos(a),0)**2)))
def tipw(t):
    x = t*NH-1; j = int(math.floor(x)); u = x-j; n = lambda k: 'head' if k < 1 else f'hat_{min(k,4)}'; u = u*u*(3-2*u); return mix((n(j),1-u),(n(j+1),u))
loft(HR, 96, lambda j,i: 'hat_lining' if j < 4 else 'hat', lambda p,r,a: tipw(r[0]), hat_p, flip=True, tint=lambda r,a: (.80+.20*(.5+.5*sin(r[0]*30+sin(a)*1.6)) if r[0] > .1 else 1,0))
# the band lies on it, with a cord along either edge
bt = [.030+.105*k/8 for k in range(9)]; hr = lambda t: (t,)+crown(t)+(.034*(1-ss(.0,.10,t)),)
loft([(bt[0],-.004)]+[(t,.0065) for t in bt]+[(bt[-1],-.004)], 96, lambda j,i: 'hat_band', lambda p,r,a: {'head':1}, lambda r,a: hat_p(hr(r[0]),a,r[1]), flip=True, uv=lambda j,u: (u*15, 1-(min(max(j-1,0),8))/8))
for t in (bt[0],bt[-1]): tube([tuple(hat_p(hr(t),tau*k/40,.007))+(.0075,.0075) for k in range(41)], 8, 120, 'gold', lambda p,t,a: {'head':1}, cap=False)
def sewn(t, a, r, turn=0):     # a star that follows the cloth
    c, x, y, d = hat_frame(t); rx = crown(t)[0]; L = (V(spline(HP,min(t+.01,1)))-V(spline(HP,max(t-.01,0)))).length/.02; v=[]; w=[]
    for ring in (0,.5,1):
        for k in range(10 if ring else 1):
            q = ring*(r if k%2==0 else r*.45); g = pi*k/5+turn; v.append(hat_p(hr(t+q*cos(g)/L), a+q*sin(g)/rx, .0035 if ring < 1 else .0015)); w.append(tipw(t))
    f = [(0,1+(k+1)%10,1+k) for k in range(10)]+[(1+k,1+(k+1)%10,11+(k+1)%10,11+k) for k in range(10)]; add(v,f,[names.index('gold')]*20,w)
for t, a, r, g in [(.24,.38,.036,.1),(.32,-.50,.029,-.2),(.45,.10,.026,.2),(.27,1.55,.031,.3),(.23,2.7,.034,0),(.40,-1.9,.026,.1),(.50,1.2,.020,-.1),(.26,-1.35,.024,.2),(.58,-.7,.016,0),(.40,2.9,.026,.2),(.22,-.12,.014,0),(.36,.75,.013,.3),(.34,-2.6,.030,.1)]: sewn(t,a,r,g)
# an eye that only opens on certain evenings
o = len(vs); ball((0,-.262,1.905), (.062,.040,.050), 'eye', {'hat_eye':1}, 28, 20, axis=(0,-1,0)); eye_uv(o, V((0,-.262,1.905)), V((0,-1,0)))
part('body')
# --- the cord around the waist, with a bow
cw = lambda p,t=0,a=0: {'hips':1}
tube([(.240*sin(a),-.216*cos(a),.872+.006*cos(a),.016,.018) for a in [tau*i/24 for i in range(25)]], 12, 96, 'cord', cw, cap=False)
B = V((.0,-.228,.872)); ball(B, (.024,.018,.022), 'cord', {'hips':1}, 16, 12)
for d in (1,-1):
    tube([(B.x,B.y,B.z,.009,.009),(B.x+d*.045,B.y-.022,B.z+.040,.010,.010),(B.x+d*.092,B.y-.022,B.z+.022,.011,.011),(B.x+d*.088,B.y-.016,B.z-.020,.010,.010),(B.x+d*.035,B.y-.012,B.z-.012,.009,.009),(B.x,B.y,B.z,.009,.009)], 12, 40, 'cord', cw)
    f0 = lambda p,t,a: body_w(p, min(p.z,.859), math.atan2(p.x,-p.y)) if p.z < .84 else {'hips':1}
    z1 = .66 if d > 0 else .70; x1 = B.x+d*.045
    tail = [(B.x,B.y-.006,B.z)]+[(B.x+d*.045*k, -robe_r(z)[1]*1.06-.012, z) for k, z in ((.45,.81),(.8,.75),(1,z1))]
    tube([(x,y,z,.0085,.0085) for x,y,z in tail], 10, 26, 'cord', f0); ball((x1,tail[-1][1],z1-.018), (.017,.015,.026), 'cord', f0(V((x1,tail[-1][1],z1)),0,0), 14, 10)
# --- one mesh
kinds.append((len(vs), None))
for (a0, k0), (b0, _) in zip(kinds, kinds[1:]):
    for i in range(a0, b0): vs[i] = warp(V(vs[i]), k0)
me = bpy.data.meshes.new('Wizard'); me.from_pydata(vs, [], fs); [me.materials.append(mats[n]) for n in names]; me.polygons.foreach_set('material_index', fm)
ob = bpy.data.objects.new('Wizard', me); bpy.context.collection.objects.link(ob); ob.parent = rig; md = ob.modifiers.new('Armature','ARMATURE'); md.object = rig
groups = {}
for i, w in enumerate(wt):
    top = sorted(w.items(), key=lambda q: -q[1])[:4]; s = sum(q[1] for q in top)
    for n, x in top:
        assert n in rig.data.bones, n
        if n not in groups: groups[n] = ob.vertex_groups.new(name=n)
        groups[n].add([i], x/s, 'REPLACE')
lay = me.uv_layers.new(name='UVMap'); paint = me.color_attributes.new('Color','FLOAT_COLOR','POINT')
for q, u in zip(me.polygons, uvs):
    for k, l in enumerate(q.loop_indices): lay.data[l].uv = (u[k][0], 1-u[k][1])
for i, c in enumerate(col): paint.data[i].color = (c[0],c[1],0,1)
me.color_attributes.active_color = paint; me.update()
for q in me.polygons: q.use_smooth = True
print('WIZARD', len(vs), 'vertices', sum(len(f)-2 for f in fs), 'triangles', len(rig.data.bones), 'bones')
for a in bpy.data.actions: tr = rig.animation_data.nla_tracks.new(); tr.name = a.name; st = tr.strips.new(a.name, int(a.frame_range[0]), a)
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animation_mode='NLA_TRACKS', export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_optimize_animation_size=False, export_yup=True)

# --- the arms once more, each alone, for the eyes of the wizard: arm_l.glb and arm_r.glb beside the other file
import os
everything = [v.co.copy() for v in me.vertices]; bpy.data.objects.remove(ob)
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
rig.animation_data_clear()
rest = {b.name: (b.head_local.copy(), b.tail_local.copy(), b.matrix_local.copy()) for b in rig.data.bones}
for s in 'lr':
    lo, hi = arm_from[s]; pick = [i for i, f in enumerate(fs) if lo <= f[0] < hi]; used = sorted({fm[i] for i in pick})
    m2 = bpy.data.meshes.new('Arm'); m2.from_pydata(everything[lo:hi], [], [tuple(k-lo for k in fs[i]) for i in pick]); [m2.materials.append(mats[names[k]]) for k in used]
    m2.polygons.foreach_set('material_index', [used.index(fm[i]) for i in pick]); lay = m2.uv_layers.new(name='UVMap'); paint = m2.color_attributes.new('Color','FLOAT_COLOR','POINT')
    for q, i in zip(m2.polygons, pick):
        q.use_smooth = True
        for k, l in enumerate(q.loop_indices): lay.data[l].uv = (uvs[i][k][0], 1-uvs[i][k][1])
    for i in range(lo, hi): paint.data[i-lo].color = (col[i][0],col[i][1],0,1)
    m2.color_attributes.active_color = paint; m2.update()
    ad = bpy.data.armatures.new('Arm_'+s); ar = bpy.data.objects.new('Arm_'+s, ad); bpy.context.collection.objects.link(ar); ar.matrix_world = rig.matrix_world
    bpy.context.view_layer.objects.active = ar; bpy.ops.object.mode_set(mode='EDIT'); before = None
    for n, p in (('upperarm',None),('lowerarm','upperarm'),('wrist','lowerarm'),('hand','wrist'),('fingers','hand'),('tips','fingers'),('index','hand'),('index_tip','index'),('thumb','hand'),('thumb_tip','thumb'),('sleeve_%s_0','lowerarm'),('sleeve_%s_1','sleeve_%s_0')):
        full = lambda q: q % s if '%s' in q else q+'.'+s
        b = ad.edit_bones.new(full(n)); b.head, b.tail = rest[full(n)][0], rest[full(n)][1]; b.matrix = rest[full(n)][2]
        if p: b.parent = ad.edit_bones[full(p)]
    bpy.ops.object.mode_set(mode='OBJECT')
    o2 = bpy.data.objects.new('ArmMesh', m2); bpy.context.collection.objects.link(o2); o2.parent = ar; md = o2.modifiers.new('Armature','ARMATURE'); md.object = ar
    for i in range(lo, hi):
        top = sorted(wt[i].items(), key=lambda q: -q[1])[:4]; t = sum(q[1] for q in top)
        for n, x in top: (o2.vertex_groups.get(n) or o2.vertex_groups.new(name=n)).add([i-lo], x/t, 'REPLACE')
    for o in bpy.data.objects: o.select_set(o in (ar, o2))
    bpy.ops.export_scene.gltf(filepath=os.path.join(os.path.dirname(out), f'arm_{s}.glb'), export_format='GLB', use_selection=True, export_animations=False, export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True)
    print('ARM', s, hi-lo, 'vertices')
