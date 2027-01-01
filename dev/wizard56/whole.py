"""The wizard's own arm (dev/hands/arm.py, which leaves it in whole_arm.npz) on the figure: one skin from the fingertips to the shoulder.
It is made lighter in one piece and only then parted: hand and half a forearm belong to Body, the rest to the bathing suit, so no seam shows."""
import os, sys; import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.append(os.path.join(HERE, '..', 'hands'))
import wizhand as Z
WRIST, FORE, UPPER = .016, .265, .300; E = WRIST+FORE          # of the whole arm, as in WizardOwnArm
# the last bone of every digit carries no weight
DIGITS = [n for n in Z.names if n not in ('Wrist_R', 'Palm_R') and '_Tip' not in n]
def ss(a, b, x): t = np.clip((np.asarray(x, float)-a)/(b-a), 0, 1); return t*t*(3-2*t)
def unit(a): return a/np.linalg.norm(a)
class Arm:
    """the right one is made, the left one is its mirror image"""
    def __init__(me, SH, EL, WR, SCALE):
        m = np.array([-1., 1, 1]); me.sh, me.el, me.wr = SH*m, EL*m, WR*m; me.S = SCALE; z = unit(me.el-me.wr); y = np.array([0., -1, 0]); y = unit(y-z*(y@z)); me.R = np.stack([np.cross(y, z), y, z], 1)
        u = unit(me.sh-me.el); v = np.cross(z, u); c = z@u; K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); me.U = (np.eye(3)+K+K@K/(1+c))@me.R; me.fore = np.linalg.norm(me.el-me.wr); me.upper = np.linalg.norm(me.sh-me.el)
    def lay(me, P):
        """from the measures of the hand to those of the design; the forearm is a little longer there, the upper arm a little shorter"""
        x, y, z = P.T; f = ss(E-.045, E+.045, z)[:, None]; low = np.where(z < WRIST, (z-WRIST)/me.S, (z-WRIST)/FORE*me.fore); a = me.wr+np.stack([x/me.S, y/me.S, low], 1)@me.R.T; b = me.el+np.stack([x/me.S, y/me.S, (z-E)/UPPER*me.upper], 1)@me.U.T; return a*(1-f)+b*f
    def turn(me, N, z): f = ss(E-.045, E+.045, z)[:, None]; n = (N@me.R.T)*(1-f)+(N@me.U.T)*f; return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
def path(z): return np.clip(np.where(z < E, 2-(z-WRIST)/FORE, 1-(z-E)/UPPER), 0, 2)          # 0 shoulder, 1 elbow, 2 wrist, as in arm_w
def load():
    """a point for each place in the skin's picture: the seams stay where they are"""
    global V, N, T, UV, PAINT, W, z_, POINT, PLACE, TRI
    Q = np.load(os.path.join(HERE, '..', 'hands', 'whole_arm.npz')); V, N, T, UV, PAINT, W = [Q[k] for k in ('V', 'N', 'T', 'UV', 'paint', 'W')]; z_ = V[:, 2]
    key = np.round(np.concatenate([T.reshape(-1, 1), UV.reshape(-1, 2)*4096], 1)).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); POINT = T.ravel()[first]; PLACE = UV.reshape(-1, 2)[first]; TRI = inv.reshape(-1, 3)
def weights(ids, side):
    """like arm_w at the sleeve, so that both go along with the same bones; digits as the artist tied them"""
    p = POINT[ids]; z = z_[p]; t = path(z); a = ss(-.024, .020, z); e = ss(.80, 1.22, t); k = ss(1.35, 1.85, t); sh = (1-ss(0, .12, t))*.25; D = {n: W[p, Z.I[n]]*(1-a) for n in DIGITS}; rest = 1-a-sum(D.values())
    return {**{n[:-2]+'.'+side: w for n, w in D.items()}, 'hand.'+side: rest, 'wrist.'+side: a*e*k, 'lowerarm.'+side: a*e*(1-k), 'upperarm.'+side: a*(1-e)*(1-sh), 'shoulder.'+side: a*(1-e)*sh}
def turned(P, at, d, a): q = P-at; c, s = np.cos(a)[:, None], np.sin(a)[:, None]; return q*c+np.cross(d, q)*s+(q@d)[:, None]*d*(1-c)
def surfaces(arm, skin_id, base):
    """for lighter(): like surface() in make.py, with the number of every point, and how it lies with a fist, with a turned wrist and in the picture"""
    load(); h = Z.build(); posed = [Z.pose(dict(h, V=V, W=W), Z.POSE[n]) for n in ('Grip', 'Grip 2')]; d = unit(arm.wr-arm.el); out = []; bent = []; t = path(z_); P = arm.lay(V); M = arm.turn(N, z_); twist = ss(1.35, 1.85, t)+1-ss(-.024, .020, z_); m = np.array([-1., 1, 1])
    B = np.concatenate([arm.lay(q) for q in posed]+[turned(P, arm.el, d, twist*s) for s in (1, -1)], 1)[POINT]; B = np.concatenate([B-B.mean(0), PLACE*np.array([1536, 2048])*.00025/arm.S*.5], 1)
    for side in 'lr':
        o = m if side == 'l' else 1; f = TRI[:, ::-1] if side == 'l' else TRI; out.append((P[POINT]*o, M[POINT]*o, f, PAINT[POINT]*base, np.full(len(POINT), skin_id), 'hand', 'arm_'+side, np.arange(len(POINT)))); bent.append(B)
    return out, bent[0]
def parted(q, hand):
    """what Body shows, or what only bare arms do"""
    t = path(z_[POINT[q[7]]])[q[2]]; mine = (t > 1.53).any(1); mine = mine if hand else ~mine & (t > .30).all(1); use, new = np.unique(q[2][mine], return_inverse=True); return (q[0][use], q[1][use], new.reshape(-1, 3), q[3][use], q[4][use], 'hand' if hand else 'barearm', q[6], q[7][use])
def bones(arm):
    """name: (parent, head, tail) for both hands"""
    h = Z.build(); out = {}
    for side, m in (('r', np.array([1., 1, 1])), ('l', np.array([-1., 1, 1]))):
        for n in DIGITS: i = Z.I[n]; p = Z.names[Z.par[i]]; a, b = arm.lay(np.stack([h['H'][i], h['T'][i]])); out[n[:-2]+'.'+side] = (('hand' if p == 'Wrist_R' else p[:-2])+'.'+side, a*m, b*m)
        out['hand.'+side] = ('wrist.'+side, arm.wr*m, arm.lay(np.array([[0, 0, -.06]]))[0]*m)
    return out
