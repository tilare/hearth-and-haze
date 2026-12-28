# The wizard: figure.glb. bash go.sh (Blender 5.3 --background --python make.py -- <out.glb>)
# The approved design (kit, wiz, small, robes and one file per robe) becomes a light model on a skeleton of its own.
# Design units: Z up, facing -Y, eyes at 1.008. In the file everything is SCALE times that, so the eyes are at 1.6 m.
# Meshes: Body (head, hat, arms), Legs_*, Boots_*, Robe_* (with sleeves, beard and hair), Trinket_*, Eyes, Mouth.
# Paint: COLOR.rgb is how light a place is (.5 leaves the color), COLOR.a says which color of the outfit (IDS).
# UV and UV2.x hold the place at rest, so grain stays on the cloth when it moves; UV2.y how far a point belongs to the skirt.
import sys, os, math; D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D)
from robes import *
import kit, more, importlib
from mathutils.bvhtree import BVHTree
import subprocess
OUT = sys.argv[sys.argv.index('--')+1]; SCALE = 1.6/1.008
IDS = ['robe', 'trim', 'lining', 'deep', 'mid', 'cream', 'amber', 'night', 'pants', 'sock', 'sock2', 'boot', 'sole', 'leather', 'gold', 'starlight', 'hat', 'hat_trim', 'hat_lining', 'skin', 'hair', 'dark', 'wood', 'teal', 'red', 'tongue', 'bone', 'glass', 'lip']
# how far a surface may move, in design units
TOL = dict(head=.00030, hand=.00020, hat=.00050, brow=.00050, side=.0008, hair=.0011, beard=.00085, stache=.00055, boot=.00050, leg=.0006, pants=.0008, sleeve=.00080, mantle=.0008, trinket=.00020, mouth=.0002, tongue=.0002, hung=.00018, bareleg=.0004, barearm=.0005, suit=.0006)
COMMON = .00080; CORD = .0036; CORDS = dict(Robe_Coat=.00025, Robe_Night=.00060, Robe_Panel=.00050)          # long cords, finer where a lap bends them; nobody may have more than 111,000 triangles
TWIST = 30          # a fault while twisted counts by the size of the whole mesh, and a hand is small
EYE = A(.054, -.092, 1.008); ER = .058
THIRD = A(0, -.083, 1.217); TR = .027      # the eye that opens on the hat during a trip: the bone hat_eye shrinks to hide it
# ---- skeleton
B = {}          # name: (parent, head, tail)
def bone(n, p, h, t): B[n] = (p, A(*h), A(*t))
RINGS = [.565, .425, .290, .155]; NC = 12
def bell(z): return np.interp(z, [.155, .29, .425, .565], [.150, .138, .122, .096]), np.interp(z, [.155, .29, .425, .565], [.134, .124, .110, .090])
SH, EL, WR = A(.076, 0, .790), A(.128, .028, .625), A(.138, -.070, .485)
CAPE_Z = [.815, .570, .330, .090]; CAPE_A = [100, 140, 180, 220, 260]
BEARD = [(0, -.112, .905), (0, -.132, .830), (0, -.140, .755), (0, -.142, .680), (0, -.140, .600)]
HAT = [(-x, y, 1.091+h) for x, y, h in HANG]; HJ = [2, 3, 4.5, 6, 8]          # joints along the crown
def hat_at(k): return curve(HAT, k/8)[0]
def finger_paths():
    """as in kit.hand, in the hand's own measures; s .78, long LONG_, curl .40"""
    c = .40*2; P = {}
    for n, y, l in (('index', -.021, .072), ('middle', 0, .080), ('ring', .021, .068)): l *= kit.LONG_; P[n] = [A(0, y, -.056), A(-.006*c, y*1.25, -.066-l*.42), A(-.030*c, y*1.35, -.066-l*.78), A(-.060*c, y*1.3, -.066-l)]
    P['thumb'] = [A(0, -.016, -.022), A(-.006, -.040, -.040), A(-.016, -.050, -.066), A(-.024, -.050, -.066-.022*kit.LONG_)]; return P
FING = finger_paths(); HS = .78
def hand_frame(s):
    d = unit((WR-EL)*A(s, 1, 1)); z = -d; y = A(0, -1, 0); y = -unit(y-z*(y@z)); x = np.cross(y, z); return np.stack([x*s, y, z], 1), WR*A(s, 1, 1)+d*.045*HS
def skeleton():
    bone('hips', None, (0, .010, .520), (0, .010, .600)); bone('spine', 'hips', (0, .010, .610), (0, .008, .700)); bone('chest', 'spine', (0, .008, .710), (0, .004, .860)); bone('neck', 'chest', (0, .004, .862), (0, 0, .910)); bone('head', 'neck', (0, 0, .912), (0, 0, 1.100))
    bone('jaw', 'head', (0, -.030, .925), (0, -.110, .905)); z_ = more.MC[1]; bone('lip_up', 'head', (0, -.150, z_+.013), (0, -.175, z_+.013)); bone('lip_low', 'jaw', (0, -.150, z_-.013), (0, -.175, z_-.013)); p = 'jaw'
    for j in range(4): bone(f'beard_{j}', p, BEARD[j], BEARD[j+1]); p = f'beard_{j}'
    bone('hat', 'head', (0, 0, 1.096), (0, .004, 1.170)); p = 'hat'; bone('hat_eye', p, THIRD, THIRD+A(0, -.05, 0))
    for j in range(4): bone(f'hat_{j+1}', p, hat_at(HJ[j]), hat_at(HJ[j+1])); p = f'hat_{j+1}'
    e = hat_at(8)-A(0, 0, .006); bone('trinket', p, e, e-A(0, 0, .075)); bone('hair_0', 'head', (0, .095, 1.030), (0, .118, .930)); bone('hair_1', 'hair_0', (0, .118, .930), (0, .112, .800))
    for i in range(NC):
        a = TAU*i/NC; q = [(math.sin(a)*bell(z)[0], -math.cos(a)*bell(z)[1], z) for z in RINGS]; p = 'hips'
        for j in range(3): bone(f'skirt_{i}_{j}', p, q[j], q[j+1]); p = f'skirt_{i}_{j}'
    for i, d in enumerate(CAPE_A):
        a = math.radians(d); q = [(math.sin(a)*rx, .02-math.cos(a)*ry, z) for z, rx, ry in zip(CAPE_Z, (.118, .155, .185, .205), (.085, .095, .115, .140))]; p = 'chest'
        for j in range(3): bone(f'cape_{i}_{j}', p, q[j], q[j+1]); p = f'cape_{i}_{j}'
    for n, s in (('l', 1), ('r', -1)):
        m = A(s, 1, 1); mid = EL*.45+WR*.55; R, at = hand_frame(s); h = lambda q: (q*HS)@R.T+at
        bone('shoulder.'+n, 'chest', A(.022, .004, .812)*m, SH*m); bone('upperarm.'+n, 'shoulder.'+n, SH*m, EL*m); bone('lowerarm.'+n, 'upperarm.'+n, EL*m, WR*m); bone('wrist.'+n, 'lowerarm.'+n, mid*m, WR*m); bone('hand.'+n, 'wrist.'+n, WR*m, h(A(0, 0, -.058)))
        for f, P in FING.items():
            p = 'hand.'+n
            for j in range(3): bone(f'{f}_{j}.{n}', p, h(P[j]), h(P[j+1])); p = f'{f}_{j}.{n}'
        bone('corner.'+n, 'head', (s*.030, -.140, z_), (s*.030, -.165, z_)); bone('stache.'+n, 'head', (s*.006, -.150, .930), (s*.098, -.118, .876)); e = EYE*m
        for b in ('eye.', 'lid_up.', 'lid_low.'): bone(b+n, 'head', e, e+A(0, -.06, 0))
        bone('brow.'+n, 'head', (s*.054, -.140, 1.083), (s*.054, -.190, 1.083)); bone('brow_out.'+n, 'brow.'+n, (s*.066, -.138, 1.084), (s*.112, -.115, 1.078)); bone('ear.'+n, 'head', (s*.094, 0, .987), (s*.150, .014, .997))
        bone('side.'+n, 'head', (s*.104, -.045, .985), (s*.112, -.050, .800))
        bone('upperleg.'+n, 'hips', (s*.045, .006, .500), (s*.049, -.010, .285)); bone('lowerleg.'+n, 'upperleg.'+n, (s*.049, -.010, .285), (s*.052, .008, .070)); bone('foot.'+n, 'lowerleg.'+n, (s*.052, .008, .070), (s*.060, -.065, .026)); bone('toes.'+n, 'foot.'+n, (s*.060, -.065, .026), (s*.072, -.140, .026))
skeleton()
# ---- which bone holds which point
def put(W, n, w): W[n] = W.get(n, 0)+w
def trunk_w(P):
    W = {}; z = P[:, 2]; c = ss(.655, .745, z); s = ss(.575, .635, z)*(1-c); h = 1-c-s; t = 1-ss(.520, .585, z); q = ss(.035, .080, np.abs(P[:, 0]))*ss(.740, .800, z)*.45*(1-ss(.87, .90, z)); nk = ss(.875, .905, z)*.6
    put(W, 'chest', c*(1-q)*(1-nk)); put(W, 'neck', c*nk*(1-q)); put(W, 'spine', s); put(W, 'hips', h*(1-t))
    for n, s_ in (('l', 1), ('r', -1)): put(W, 'shoulder.'+n, c*q*(P[:, 0]*s_ > 0))
    a = (np.arctan2(P[:, 0]/1.1, -P[:, 1]) % TAU)/TAU*NC; i = np.floor(a).astype(int); u = a-i; u = u*u*(3-2*u); x = np.interp(z, RINGS[::-1], [3, 2, 1, 0])          # 0 at the waist, 3 at the hem
    for j in range(3):
        w = np.clip(1-np.abs(np.clip(x, .5, 2.5)-.5-j), 0, 1)*h*t
        for k in range(NC): put(W, f'skirt_{k}_{j}', w*np.where(i % NC == k, 1-u, 0)+w*np.where((i+1) % NC == k, u, 0))
    return W
def mantle_w(P, much=.60):
    W = {}; q = ss(.045, .125, np.abs(P[:, 0]))*(1-ss(.835, .905, P[:, 2]))*much; nk = ss(.885, .915, P[:, 2])*.35
    for n, s in (('l', 1), ('r', -1)): put(W, 'upperarm.'+n, q*.6*(P[:, 0]*s > 0)); put(W, 'shoulder.'+n, q*.4*(P[:, 0]*s > 0))
    put(W, 'chest', (1-q)*(1-nk)); put(W, 'neck', (1-q)*nk); return W
def cape_w(P):
    W = {}; z = P[:, 2]; t = 1-ss(.760, .860, z); M = mantle_w(P, .45); a = np.degrees(np.arctan2(P[:, 0], -(P[:, 1]-.02))) % 360; x = np.interp(z, CAPE_Z[::-1], [3, 2, 1, 0]); k = np.clip((a-100)/40, 0, 4); i = np.minimum(np.floor(k).astype(int), 3); u = k-i; u = u*u*(3-2*u)
    for n, w in M.items(): put(W, n, w*(1-t))
    for j in range(3):
        w = np.clip(1-np.abs(np.clip(x, .5, 2.5)-.5-j), 0, 1)*t
        for c in range(5): put(W, f'cape_{c}_{j}', w*np.where(i == c, 1-u, 0)+w*np.where(i+1 == c, u, 0))
    return W
def along(P, path):
    """nearest place on a line of points: distance, and which piece plus how far on it"""
    best = np.full(len(P), 9.); at = np.zeros(len(P))
    for k in range(len(path)-1):
        a, d = path[k], path[k+1]-path[k]; t = np.clip((P-a)@d/(d@d), 0, 1); r = np.linalg.norm(P-a-t[:, None]*d, axis=1); q = r < best; best = np.where(q, r, best); at = np.where(q, k+t, at)
    return best, at
def arm_w(P):
    W = {}
    for n, s in (('l', 1), ('r', -1)):
        m = A(s, 1, 1); r, t = along(P, [SH*m, EL*m, WR*m]); me = P[:, 0]*s > 0; e = ss(.80, 1.22, t); k = ss(1.35, 1.85, t); h = ss(1.93, 2.0, t)*.5; sh = (1-ss(0, .12, t))*.25
        put(W, 'shoulder.'+n, me*sh); put(W, 'upperarm.'+n, me*(1-e)*(1-sh)); put(W, 'lowerarm.'+n, me*e*(1-k)); put(W, 'wrist.'+n, me*e*k*(1-h)); put(W, 'hand.'+n, me*e*k*h)
    return W
def hand_w(P):
    W = {}
    for n, s in (('l', 1), ('r', -1)):
        me = P[:, 0]*s > 0; m = A(s, 1, 1); k = ss(1.35, 1.85, along(P, [SH*m, EL*m, WR*m])[1]); R, at = hand_frame(s); q = (P-at)@R/HS; w0 = ss(.055, .020, q[:, 2]); F = {f: along(q, FING[f]) for f in FING}; dd = np.stack([F[f][0]-(.003 if f == 'thumb' else 0) for f in FING], 1); g = np.exp(-(dd-dd.min(1, keepdims=True))/.0022); g /= g.sum(1, keepdims=True); put(W, 'lowerarm.'+n, me*(1-w0)*(1-k)); put(W, 'wrist.'+n, me*(1-w0)*k)
        for i, f in enumerate(FING):
            t = F[f][1]; root = ss(-.060, -.080, q[:, 2]) if f != 'thumb' else ss(.0, .95, t)*ss(.034, .012, F[f][0]); w = me*w0*g[:, i]; put(W, 'hand.'+n, w*(1-root)); b, c = ss(.78, 1.22, t), ss(1.80, 2.20, t); put(W, f'{f}_0.{n}', w*root*(1-b)); put(W, f'{f}_1.{n}', w*root*b*(1-c)); put(W, f'{f}_2.{n}', w*root*b*c)
    return W
def head_w(P):
    W = {}; q = P.copy(); q[:, 0] = np.abs(q[:, 0]); d = (q-EYE)/ER; od, oh = .16, .64; s = np.sqrt(((d[:, 0]-.04)/.90)**2+((d[:, 2]+od)/oh)**2); r = np.linalg.norm(d, axis=1)
    nose = np.minimum(along(q, [A(0, -.12, .980), A(0, -.152, .958), A(0, -.160, .944)])[0]/.034, 9); lid = (1-ss(1.08, 1.95, s))*(1-ss(1.25, 1.75, r))*(d[:, 1] < .25)*(1-(1-ss(.95, 1.35, nose))*ss(1.02, 1.30, s)); up = ss(-.10, .10, d[:, 2]+od); ear = ss(.100, .112, q[:, 0])*(q[:, 2] > .93)*(q[:, 1] > -.05); nk = 1-ss(.875, .925, P[:, 2]); jw = (1-ss(.905, .960, P[:, 2]))*ss(-.02, -.07, P[:, 1])*.7*(1-nk); rest = (1-lid)*(1-ear)*(1-nk)
    put(W, 'neck', nk); put(W, 'jaw', rest*jw); put(W, 'head', rest*(1-jw))
    for n, s_ in (('l', 1), ('r', -1)): me = P[:, 0]*s_ > 0; put(W, 'lid_up.'+n, me*lid*up); put(W, 'lid_low.'+n, me*lid*(1-up)); put(W, 'ear.'+n, me*ear*(1-lid)*(1-nk))
    return W
def beard_w(P):
    W = {}; F_ = P[:, 1] < -.085; a_, b_, c_, s_ = more.lip_w(P, .030); a_, b_, c_ = [q*F_ for q in (a_, b_, c_)]; near = F_*(1-ss(.030, .060, np.abs(P[:, 0]))); z = np.array([b[2] for b in BEARD]); x = np.interp(P[:, 2], z[::-1], [4, 3, 2, 1, 0]); t = 1-ss(.880, .915, P[:, 2]); hd = np.maximum(ss(.925, .960, P[:, 2]), near*ss(more.MC[1]-.002, more.MC[1]+.012, P[:, 2])); put(W, 'jaw', (1-t)*(1-hd)); put(W, 'head', (1-t)*hd); x = np.clip(x, 0, 3.5); names = ['jaw', 'beard_0', 'beard_1', 'beard_2', 'beard_3']
    for k in range(5): put(W, names[k], np.clip(1-np.abs(x+.5-k), 0, 1)*t)
    for n in W: W[n] = W[n]*(1-a_-b_-c_)
    put(W, 'lip_up', a_); put(W, 'lip_low', b_); put(W, 'corner.l', c_*(P[:, 0] > 0)); put(W, 'corner.r', c_*(P[:, 0] <= 0)); return W
def leg_w(P):
    W = {}; z = P[:, 2]
    for n, s in (('l', 1), ('r', -1)): me = P[:, 0]*s > 0; h = ss(.455, .520, z)*.6; k = 1-ss(.245, .325, z); f = 1-ss(.060, .105, z); put(W, 'hips', me*h); put(W, 'upperleg.'+n, me*(1-h)*(1-k)); put(W, 'lowerleg.'+n, me*(1-h)*k*(1-f)); put(W, 'foot.'+n, me*(1-h)*k*f)
    return W
def boot_w(P):
    W = {}; z = P[:, 2]
    for n, s in (('l', 1), ('r', -1)): me = P[:, 0]*s > 0; k = ss(.050, .090, z)*ss(-.045, -.015, P[:, 1]); t = (1-ss(-.095, -.045, P[:, 1]))*(1-k); put(W, 'lowerleg.'+n, me*k); put(W, 'toes.'+n, me*t); put(W, 'foot.'+n, me*(1-k-t))
    return W
def hat_w(P):
    """each point goes along with the piece of the crown whose cloth it is, not with the nearest one: the side of the crown is closer to the
    middle of the tip that hangs beside it than to its own, was pulled along by it, and the lining came through"""
    k = np.linspace(0, 8, 65); C = curve(HAT, k/8); R = curve(np.array(HR_(.113, .115)), k/8).mean(1); best = np.full(len(P), 9.); t = np.zeros(len(P))
    for i in range(64):
        d = C[i+1]-C[i]; u = np.clip((P-C[i])@d/(d@d), 0, 1); far = np.linalg.norm(P-C[i]-u[:, None]*d, axis=1)-(R[i]+(R[i+1]-R[i])*u); m = far < best; best[m] = far[m]; t[m] = i+u[m]
    W = {}; t = np.where(P[:, 2] < 1.14, 0, t/8); x = np.interp(t, [1.3]+[(a+b)/2 for a, b in zip(HJ, HJ[1:])], [0, 1, 2, 3, 4]); names = ['hat', 'hat_1', 'hat_2', 'hat_3', 'hat_4']
    for k in range(5): put(W, names[k], np.clip(1-np.abs(x-k), 0, 1))
    return W
def chain_w(P, z, names):
    W = {}; x = np.interp(P[:, 2], z[::-1], np.arange(len(z))[::-1])
    for k, n in enumerate(names): put(W, n, np.clip(1-np.abs(x-k), 0, 1))
    return W
def side_w(P, kind):
    W = {}
    for n, s in (('l', 1), ('r', -1)):
        me = P[:, 0]*s > 0; x = np.abs(P[:, 0])
        if kind == 'side': k = 1-ss(.86, 1.0, P[:, 2]); put(W, 'side.'+n, me*k); put(W, 'head', me*(1-k))
        if kind == 'stache': k = ss(.0, .040, x); put(W, 'stache.'+n, me*k); put(W, 'head', me*(1-k))
        if kind == 'brow': k = ss(.050, .090, x); put(W, 'brow_out.'+n, me*k); put(W, 'brow.'+n, me*(1-k))
    return W
def suit_w(P):
    """a bathing suit: a trunk that goes along with the legs and arms that come out of it"""
    import swim; W = {}; z = P[:, 2]; x = P[:, 0]; a = swim.in_sleeve(P); g = (1-a)*(1-ss(.455, .560, z)); b = (1-a)*(1-ss(.455, .560, z)*0-(1-ss(.455, .560, z))); c = ss(.655, .745, z); s = ss(.575, .635, z)*(1-c); nk = ss(.850, .895, z)*.6
    put(W, 'chest', b*c*(1-nk)); put(W, 'neck', b*c*nk); put(W, 'spine', b*s); put(W, 'hips', b*(1-c-s))
    for n, w in arm_w(P).items(): put(W, n, w*a)
    h = ss(.455, .540, z)*.7; w_ = .0002+.016*ss(.455, .485, z)          # below the crotch every point belongs to one leg, exactly like the skin
    for n, s_ in (('l', 1), ('r', -1)): me = ss(-w_, w_, x*s_); put(W, 'hips', g*me*h); put(W, 'upperleg.'+n, g*me*(1-h))
    return W
def barearm_w(P):
    """like arm_w, but at the wrist like the hand it runs into"""
    W = {}
    for n, s in (('l', 1), ('r', -1)):
        m = A(s, 1, 1); r, t = along(P, [SH*m, EL*m, WR*m]); me = P[:, 0]*s > 0; e = ss(.80, 1.22, t); k = ss(1.35, 1.85, t); R, at = hand_frame(s); w0 = ss(.055, .020, ((P-at)@R/HS)[:, 2])*(t > 1.5); sh = (1-ss(0, .12, t))*.25
        put(W, 'shoulder.'+n, me*sh); put(W, 'upperarm.'+n, me*(1-e)*(1-sh)); put(W, 'lowerarm.'+n, me*e*(1-k)); put(W, 'wrist.'+n, me*e*k*(1-w0)); put(W, 'hand.'+n, me*e*k*w0)
    return W
def bareleg_w(P):
    """leg and foot in one"""
    W = {}; low = ss(.13, .10, P[:, 2])
    for n, w in leg_w(P).items(): put(W, n.replace('foot.', 'lowerleg.'), w*(1-low))
    for n, w in boot_w(P).items(): put(W, n, w*low)
    return W
WAYS = dict(suit=suit_w, barearm=barearm_w, bareleg=bareleg_w, cloth=trunk_w, mantle=mantle_w, collar=lambda P: mantle_w(P, 0), cape=cape_w, sleeve=arm_w, hand=hand_w, head=head_w, beard=beard_w, leg=leg_w, pants=leg_w, boot=boot_w, hat=hat_w, hair=lambda P: chain_w(P, [1.02, .95, .84], ['head', 'hair_0', 'hair_1']), side=lambda P: side_w(P, 'side'), stache=lambda P: side_w(P, 'stache'), brow=lambda P: side_w(P, 'brow'), trinket=lambda P: {'trinket': np.ones(len(P))}, mouth=more.mouth_w, tongue=lambda P: {'jaw': np.full(len(P), .8), 'head': np.full(len(P), .2)}, hung=trunk_w)
RIGID = ('pouch', 'ball')               # whatever is small and hard moves as one
# ---- from Blender's meshes to painted, light ones
def surface(entry):
    """points, normals, corners, paint, color of every face"""
    o, t, names = entry; dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg); m = e.to_mesh(); n = len(m.vertices); P = np.empty(n*3); m.vertices.foreach_get('co', P); P = P.reshape(-1, 3); W = np.array(o.matrix_world); P = P@W[:3, :3].T+W[:3, 3]; m.calc_loop_triangles(); k = len(m.loop_triangles); T = np.empty(k*3, int); m.loop_triangles.foreach_get('vertices', T); T = T.reshape(-1, 3); ix = np.empty(k, int); m.loop_triangles.foreach_get('material_index', ix)
    N = np.empty(n*3); m.vertices.foreach_get('normal', N); N = N.reshape(-1, 3)@W[:3, :3].T; c = m.color_attributes.get('tint'); C = np.ones(n*4); 
    if c: c.data.foreach_get('color', C)
    C = C.reshape(-1, 4)[:, :3]; flat = not m.polygons[0].use_smooth; e.to_mesh_clear(); E_ = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); E_ = np.unique(np.sort(E_, 1), axis=0); d = unit(P[E_[:, 1]]-P[E_[:, 0]]); acc = np.zeros((n, 3)); cnt = np.zeros(n)
    for a, b, s in ((E_[:, 0], E_[:, 1], 1), (E_[:, 1], E_[:, 0], -1)): np.add.at(acc, a, -s*d); np.add.at(cnt, a, 1)
    p = 1-np.arccos(np.clip(((acc/np.maximum(cnt, 1)[:, None])*unit(N)).sum(1), -1, 1))/math.pi; q = np.zeros(n)            # worn ridges, dark creases
    for a, b in ((E_[:, 0], E_[:, 1]), (E_[:, 1], E_[:, 0])): np.add.at(q, a, p[b])
    p = .5*p+.5*q/np.maximum(cnt, 1); C = C*(.62+.68*np.clip((p-.44)/.12, 0, 1))[:, None]; names = [('hat_'+x if x in ('trim', 'lining') and t == 'hat' else x) for x in names]; I = np.array([IDS.index(x if x != 'under' else 'cream') for x in names])[ix]
    if t == 'trinket_mushroom': I = np.where(I == IDS.index('hair'), IDS.index('bone'), I)
    if flat: N = np.repeat(unit(np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]])), 3, 0); P, C = P[T.ravel()], C[T.ravel()]; T = np.arange(len(P)).reshape(-1, 3)
    good = np.linalg.norm(np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]]), axis=1) > 1e-12; T, I = T[good], I[good]
    key = T.ravel()*64+np.repeat(I, 3); u, inv = np.unique(key, return_inverse=True); v = u//64; return P[v], unit(N[v]), inv.reshape(-1, 3), C[v], u % 64, t, o.name.split('.')[0]
def bare(S, group=''):
    """without what can never be seen"""
    P, N, T, C, I, t, name = S
    if t == 'hand' and group == 'Body': r, x = along(np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1), [SH, EL, WR]); T = T[(x[T] > 1.53).any(1)]          # the end of the forearm, deep in the sleeve
    if t == 'barearm': r, x = along(np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1), [SH, EL, WR]); T = T[(x[T] > .30).all(1)]
    if t == 'bareleg': T = T[(P[T][:, :, 2] < .412).any(1)]          # what is inside the suit cannot come through it
    if t == 'head': T = T[(P[T][:, :, 2] < 1.115).any(1)]
    if group == 'Robe_Coat' and name == 'tunic': T = T[((np.arctan2(np.abs(P[:, 0]), -P[:, 1]) < .75) | (P[:, 2] > .80))[T].any(1)]          # under the closed coat; it came through in shreds at the hips of whoever sat
    if group == 'Robe_Panel' and name == 'robe': q = P[T]; T = T[~((np.abs(q[:, :, 0]) < .046) & (q[:, :, 1] < 0) & (q[:, :, 2] > .200) & (q[:, :, 2] < .84)).all(1)]          # or it would show through the panel at every step
    return P, N, T, C, I, t, name
def bent(P):
    """where the robe would be with its strips lifted: sitting on a chair, and with folded legs. Triangles have to be fine enough for both"""
    W = trunk_w(P); out = []
    for lift in (lambda a: (80*ss(-.6, .3, math.cos(a)), 78*ss(-.6, .3, math.cos(a)), 12, 1), lambda a: (72, 66, 45, 0)):
        Q = np.zeros_like(P); left = np.ones(len(P))
        for i in range(NC):
            a = TAU*i/NC; o = A(math.sin(a), -math.cos(a), 0) if not lift(a)[3] else A(0, -1, 0); at = B[f'skirt_{i}_0'][1]; was = at
            for j in range(3):
                n = f'skirt_{i}_{j}'; h, t = B[n][1], B[n][2]; k = math.radians(lift(a)[j]); c, s = math.cos(k), math.sin(k); D = A(0, 0, -1); R = np.eye(3)+0*s
                x = np.cross(D, o); K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]]); R = np.eye(3)+s*K+(1-c)*(K@K); w = W[n]; Q += w[:, None]*((P-h)@R.T+at); left -= w; at = at+R@(t-h)
        out.append(Q+left[:, None]*P)
    return np.concatenate(out, 1)-np.tile(P.mean(0), 2)
def twisted(P):
    """where arm and hand would be with the wrist turned to either side: half of it along the forearm, half in the last two centimeters.
    With long triangles the skin folded over itself there, a dark slit"""
    Q = P*A(0, 1, 1)+np.abs(P)*A(1, 0, 0); d = unit(WR-EL); R, at = hand_frame(1); k = ss(1.35, 1.85, along(Q, [SH, EL, WR])[1])+ss(.055, .020, ((Q-at)@R/HS)[:, 2]); return np.concatenate([turned(Q, EL, d, k*s) for s in (1, -1)], 1)
def turned(P, at, d, a): q = P-at; c, s = np.cos(a)[:, None], np.sin(a)[:, None]; return q*c+np.cross(d, q)*s+(q@d)[:, None]*d*(1-c)
def lighter(groups):
    """groups: name to surfaces; all at once, by the other Python"""
    flat = [(k, bare(s, k)) for k, v in groups.items() for s in v]; f = [os.path.join(D, '..', 'isolated', x) for x in ('fig_in.npz', 'fig_out.npz')]; q = {'n': len(flat)}; out = {k: [] for k in groups}
    for i, (k, (P, N, T, C, I, t, name)) in enumerate(flat): q.update({f'P{i}': P, f'N{i}': N, f'T{i}': T, f'C{i}': C, f'tol{i}': CORDS[k] if k in CORDS and t == 'cloth' and name in ('tube', 'cord') and np.ptp(P, axis=0).max() > .06 else TOL.get(t.split('_')[0], COMMON)}); q.update({f'B{i}': bent(P)} if t == 'cloth' and len(P) else {f'B{i}': twisted(P)*TWIST} if t in ('hand', 'barearm') else {})
    np.savez(f[0], **q); env = {k: v for k, v in os.environ.items() if not k.startswith('PYTHON')}; subprocess.run(['python', os.path.join(D, 'lighter.py'), *f], check=True, env=env); r = np.load(f[1])
    for i, (k, (P, N, T, C, I, t, name)) in enumerate(flat):
        d = r[f'd{i}']
        if len(d): use, new = np.unique(d, return_inverse=True); out[k].append((P[use], N[use], new.reshape(-1, 3), C[use], I[use], t, name))
    r.close(); [os.remove(x) for x in f]; return out
rays = unit(np.array([(math.sqrt(1-z*z)*math.cos(i*2.39996), math.sqrt(1-z*z)*math.sin(i*2.39996), z) for i in range(22) for z in [1-(i+.5)/22*.95]]))
def shade(parts, others):
    """darker where little light gets in. Arms and legs move, so they only shade themselves."""
    own = lambda t: 'arm' if t in ('hand', 'sleeve', 'barearm') else 'leg' if t in ('leg', 'boot', 'pants', 'bareleg') else 'all'; trees = {}
    for g in ('arm', 'leg', 'all'):
        Q = [q for q in parts+others if own(q[5]) == g]; 
        if not Q: continue
        o = np.cumsum([0]+[len(q[0]) for q in Q[:-1]]); trees[g] = BVHTree.FromPolygons(np.concatenate([q[0] for q in Q]).tolist(), np.concatenate([q[2]+k for q, k in zip(Q, o)]).tolist())
    for q in parts:
        tree = trees[own(q[5])]; P, N, C = q[0], q[1], q[3]; deep = {'brow': .92, 'stache': .80, 'side': .75, 'mouth': .8, 'beard': .62, 'head': .60}.get(q[5], .50)
        if q[5] == 'head':          # a dark rim around the eyes, which is all one sees of them when they are shut
            Q = P.copy(); Q[:, 0] = np.abs(Q[:, 0]); d = (Q-EYE)/ER; s = np.sqrt(((d[:, 0]-.04)/.87)**2+((d[:, 2]+.16)/.64)**2); C *= (1-.62*(1-ss(1.04, 1.15, s))*(d[:, 1] < 0)*(np.linalg.norm(d, axis=1) < 1.25))[:, None]
        for i in range(len(P)):
            n = N[i]; a = unit(np.cross(n, A(0, 0, 1) if abs(n[2]) < .9 else A(1, 0, 0))); b = np.cross(n, a); p = P[i]+n*.0016; hit = 0.
            for r in rays:
                x = tree.ray_cast(p.tolist(), (a*r[0]+b*r[1]+n*r[2]).tolist(), .09)
                if x[0] is not None: hit += 1-x[3]/.09
            C[i] *= deep+(1-deep)*(1-hit/len(rays))**1.4*1.12
V3 = lambda P: P*SCALE
def build(name, parts, rig, mats):
    # tube() and cord() make their faces look inward. Nobody sees it, since both sides are drawn, but the lap in the shader needs to know where
    # the middle of a cord is. Turned only here, after painting: the paint of beard and gold was mixed for it
    parts = [(q[0], -q[1], q[2][:, ::-1], *q[3:]) if q[5] == 'cloth' and q[6] in ('tube', 'cord') else q for q in parts]
    o = np.cumsum([0]+[len(q[0]) for q in parts[:-1]]); P = np.concatenate([q[0] for q in parts]); N = np.concatenate([q[1] for q in parts]); T = np.concatenate([q[2]+k for q, k in zip(parts, o)]); C = np.concatenate([q[3] for q in parts]); I = np.concatenate([q[4] for q in parts])
    T = T[np.sort(np.unique(np.sort(T, 1), axis=0, return_index=True)[1])]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
    W = {}
    for q, k in zip(parts, o):
        t = q[5].split('_')[0]; Q = q[0]
        if t == 'hung': Q = np.repeat(more.HUNG[q[6]][None], len(Q), 0)
        if t == 'cloth' and (q[6] in RIGID or (q[6] == 'tube' and np.ptp(Q, axis=0).max() < .06)): Q = np.repeat(Q.mean(0)[None], len(Q), 0)
        if t == 'cloth' and (q[6] in ('ring', 'ball') and abs(Q[:, 2].mean()-.594) < .03 or q[6] == 'ring' or .57 < Q[:, 2].mean() < .625 and np.ptp(Q[:, 2]) < .09): Q = np.stack([Q[:, 0], Q[:, 1], np.maximum(Q[:, 2], .604)], 1)          # the belt stays around the waist when the lap bends
        if t == 'cloth' and q[6] in ('tube', 'cord') and np.ptp(Q, axis=0).max() >= .06: Q = np.where((q[4] == IDS.index('gold'))[:, None], Q-q[1]*CORD, Q)          # all points around a cord follow the bones of its middle, or it turns inside out in a seat
        for n, w in WAYS[t](Q).items(): W.setdefault(n, np.zeros(len(P)))[k:k+len(Q)] += w
    ob = as_mesh(name, V3(P), T, N, rig, mats['Cloth']); me = ob.data; c = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); c.data.foreach_set('color', np.concatenate([np.clip(C*.5, 0, 1), (I*8/255)[:, None]], 1).ravel()); me.color_attributes.active_color = c
    skirt = np.clip(sum([w for n, w in W.items() if n.startswith('skirt_')], np.zeros(len(P))), 0, 1)          # which cloth may settle on a seat
    L = T.ravel(); u = me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv', V3(P)[L][:, [0, 1]].ravel()); u = me.uv_layers.new(name='UV2'); u.data.foreach_set('uv', np.stack([V3(P)[L][:, 2], skirt[L]], 1).ravel()); weigh(ob, W, len(P)); print('PART %-18s %6d points %6d triangles' % (name, len(P), len(T))); return ob
def as_mesh(name, P, T, N, rig, m):
    me = bpy.data.meshes.new(name); me.from_pydata(P.tolist(), [], T.tolist()); me.materials.append(m); me.polygons.foreach_set('use_smooth', [True]*len(T)); me.update(); assert len(me.polygons) == len(T)
    if N is not None: me.normals_split_custom_set_from_vertices(N.tolist())
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob); ob.parent = rig; ob.modifiers.new('Armature', 'ARMATURE').object = rig; return ob
def weigh(ob, W, n):
    names = [k for k in W if W[k].max() > .004]; M = np.stack([W[k] for k in names], 1); assert (M.sum(1) > .5).all(), (ob.name, (M.sum(1) <= .5).sum())
    if M.shape[1] > 4: cut_ = np.sort(M, 1)[:, -4][:, None]; M = np.where(M >= cut_, M, 0)
    M = np.where(M < .004, 0, M); M /= M.sum(1, keepdims=True)
    for j, k in enumerate(names):
        g = ob.vertex_groups.new(name=k); w = M[:, j]; i = np.nonzero(w)[0]
        for a in i: g.add([int(a)], float(w[a]), 'REPLACE')
def eyes(rig, m):
    """UV is the direction from the middle of the pupil, its length the angle, 1 on the far side"""
    P, T, U, W, N = [], [], [], [], []; o = 0
    for at, er, s in ((EYE, ER, 1), (EYE*A(-1, 1, 1), ER, -1), (THIRD, TR, 0)):
        look = unit(A(s*.02, -1, 0)); side = unit(np.cross(look, A(0, 0, 1))); high = np.cross(side, look); nb, na = (30, 40) if s else (12, 22); b = np.linspace(0, 2.05 if s else 1.6, nb); a = np.arange(na)*TAU/na; BB, AA = [x.ravel() for x in np.meshgrid(b, a, indexing='ij')]; r = er*(1+.05*(1-ss(0, .74*1.15, BB)))
        W.append(np.full(len(r), s)); N.append(unit(r[:, None]*(np.cos(BB)[:, None]*look+np.sin(BB)[:, None]*(np.cos(AA)[:, None]*side+np.sin(AA)[:, None]*high)))); P.append(at+r[:, None]*(np.cos(BB)[:, None]*look+np.sin(BB)[:, None]*(np.cos(AA)[:, None]*side+np.sin(AA)[:, None]*high))); U.append(np.stack([.5+.5*BB/math.pi*np.cos(AA), .5+.5*BB/math.pi*np.sin(AA)], 1))
        for j in range(nb-1):
            for i in range(na): k = (i+1) % na; T += [(o+j*na+i, o+(j+1)*na+i, o+(j+1)*na+k), (o+j*na+i, o+(j+1)*na+k, o+j*na+k)]
        o += nb*na
    P, U, W, N, T = np.concatenate(P), np.concatenate(U), np.concatenate(W), np.concatenate(N), np.array(T); T = T[np.linalg.norm(np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]]), axis=1) > 1e-12]; q = P[T]
    if ((np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0])*N[T].mean(1)).sum()) < 0: T = T[:, ::-1]
    ob = as_mesh('Eyes', V3(P), T, N, rig, m); u = ob.data.uv_layers.new(name='UVMap'); u.data.foreach_set('uv', np.stack([U[T.ravel()][:, 0], U[T.ravel()][:, 1]], 1).ravel()); weigh(ob, {'eye.l': (W == 1)*1., 'eye.r': (W == -1)*1., 'hat_eye': (W == 0)*1.}, len(P))
# ---- all of it
def main():
    mat('tongue'); mat('bone'); mat('glass'); mat('lip'); robes_ = {}; body = []; legs = {}; trink = {}
    for name, mod in (('Panel', 'panel'), ('Coat', 'coat'), ('Walk', 'walk'), ('Night', 'night'), ('Swim', 'swim')):
        kit.MADE.clear(); importlib.import_module(mod).run(); print('MADE', name, len(kit.MADE)); 
        for e in kit.MADE:
            t = e[1]
            if t.startswith('trinket_'): 
                if name == 'Panel': trink.setdefault(t[8:].capitalize(), []).append(e)
            elif t in ('head', 'mouth', 'tongue', 'brow', 'side', 'hat', 'hand'):
                if name == 'Panel': body.append(e)
            elif t == 'bareleg': legs.setdefault('Legs_bare', []).append(e)
            elif t not in ('leg', 'boot', 'pants'): robes_.setdefault(name, []).append(e)
    def group(key, fn): kit.MADE.clear(); fn(); legs[key] = list(kit.MADE)
    group('Legs_stockings', lambda: [leg(s*.047, .50, .095, .0185, stripes=9, knee=.004) for s in (1, -1)]); kit.MADE.clear(); trousers('pants', .46); legs['Legs_trousers'] = [e for e in kit.MADE if e[1] == 'pants']
    for k, h in (('round', .085), ('point', .095)): group('Boots_'+k, lambda: [boot(s*.052, .20, k, .84, h) for s in (1, -1)])
    every = {'Body': body, **{'Robe_'+k: v for k, v in robes_.items()}, **legs, **{'Trinket_'+k: v for k, v in trink.items()}}; every = lighter({k: [surface(e) for e in v] for k, v in every.items()}); body = every['Body']
    by = {}
    for q in body+every['Robe_Panel']: by[q[5]] = by.get(q[5], 0)+len(q[2])
    print('BY PART', by); shade(body, [q for q in every['Robe_Panel'] if q[5] in ('beard', 'stache')])
    for k, v in every.items():
        if k != 'Body': shade(v, [q for q in body if k != 'Robe_Swim' or q[5] != 'hand'] if k[:4] == 'Robe' else [])          # the bare arm lies on theirs and would be all dark
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    ad = bpy.data.armatures.new('Rig'); rig = bpy.data.objects.new('Rig', ad); bpy.context.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
    for n, (p, h, t) in B.items():
        b = ad.edit_bones.new(n); b.head = Vector(V3(h)); b.tail = Vector(V3(t)); b.use_connect = False
        if p: b.parent = ad.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT'); mats = {k: bpy.data.materials.new(k) for k in ('Cloth', 'Eye')}
    [build(k, v, rig, mats) for k, v in every.items()]; eyes(rig, mats['Eye']); print('BONES', len(B))
    bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_animations=False, export_skins=True, export_def_bones=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True, export_normals=True, export_texcoords=True)
if __name__ == '__main__': main()
