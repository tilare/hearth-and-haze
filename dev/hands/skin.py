"""The skin of the whole hand, baked at twice the artist's resolution into two pictures on the artist's layout: his relief (palm lines, grain, veins)
and, drawn by rule, what has to be crisp close up: folds over the joints, creases inside them, cuticles, and nails with moon, ridges and edge; the lines
of the palm, rings and tendons of the wrist, veins, crinkles and spots of the forearm.
skin.png: R and G slope of the surface, B roughness. tint.png: what the color is multiplied by, 1 at .5. Called by arm.py."""
import math, numpy as np, wizhand as Z
W_, H_ = 1536, 2048; U0, V0, US, VS = .345, .12, .65625, .875; ARM = (.362, .150, .205, .26)      # the last: where the forearm lies, in the artist's layout
def ss(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def place(uv): return np.stack([(uv[..., 0]-U0)/US, (uv[..., 1]-V0)/VS], -1)
def raster(uv, T):
    """for every pixel the triangle it lies in and its weights. uv: triangles x 3 x 2"""
    tri = np.full((H_, W_), -1); bc = np.zeros((H_, W_, 3), 'f4'); q = uv*[W_, H_]; q[..., 1] = H_-q[..., 1]
    for i, p in enumerate(q):
        lo = np.maximum(np.floor(p.min(0)-.5).astype(int), 0); hi = np.minimum(np.ceil(p.max(0)+.5).astype(int), [W_, H_]); d = (p[1, 0]-p[0, 0])*(p[2, 1]-p[0, 1])-(p[2, 0]-p[0, 0])*(p[1, 1]-p[0, 1])
        if abs(d) < 1e-9 or (hi <= lo).any(): continue
        x, y = np.meshgrid(np.arange(lo[0], hi[0])+.5, np.arange(lo[1], hi[1])+.5); b = ((x-p[0, 0])*(p[2, 1]-p[0, 1])-(p[2, 0]-p[0, 0])*(y-p[0, 1]))/d; c = ((p[1, 0]-p[0, 0])*(y-p[0, 1])-(x-p[0, 0])*(p[1, 1]-p[0, 1]))/d; ok = (b > -.02) & (c > -.02) & (b+c < 1.02)
        yy, xx = np.nonzero(ok); tri[yy+lo[1], xx+lo[0]] = i; bc[yy+lo[1], xx+lo[0]] = np.stack([1-b-c, b, c], -1)[ok]
    return tri, bc
def spread(A, have, n):
    """what lies beside an island takes the value of its edge"""
    have = have.copy()
    for _ in range(n):
        s = np.zeros_like(A); c = np.zeros(have.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): h = np.roll(have, (dy, dx), (0, 1)); s += np.roll(A, (dy, dx), (0, 1))*(h[..., None] if A.ndim == 3 else h); c += h
        new = ~have & (c > 0); A[new] = (s[new].T/c[new]).T; have |= new
    return A
def noise(X):
    i = np.floor(X).astype(np.int64); f = X-i; f = f*f*f*(f*(f*6-15)+10); o = 0
    for c in np.ndindex(2, 2, 2): k = i+c; q = (k[:, 0]*374761393+k[:, 1]*668265263+k[:, 2]*2147483647) & 0xffffffff; q = ((q ^ (q >> 13))*1274126177) & 0xffffffff; o = o+((q ^ (q >> 16)) & 0xffff)/65535*np.prod(np.where(c, f, 1-f), 1)
    return o
TURN = np.array([[.36, .48, -.80], [-.80, .60, 0], [.48, .64, .60]])
def soft(X):
    """several sizes of it, each turned away from the last, or one sees the squares"""
    o = 0; a = .5
    for k in range(4): X = X@TURN.T+7.3; o = o+a*(noise(X)-.5); X = X*1.9; a *= .6
    return o
def along(z): return np.log1p(np.asarray(z, float)/.08)/math.log1p(.581/.08)          # the forearm gets most of its room next to the hand
def nearest(Q, pts, n=70):
    """how far points of a plane are from a smooth line, and where along it (0 to 1)"""
    p = np.array(pts, float); p = np.concatenate([2*p[:1]-p[1:2], p, 2*p[-1:]-p[-2:-1]]); m = len(p)-3; o = []
    for t in np.linspace(0, m-1e-6, n): k = int(t); f = t-k; a, b, c, d = p[k:k+4]; o.append(.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    o = np.array(o); best = np.full(len(Q), 1e9); u = np.zeros(len(Q))
    for k in range(n-1): a, v = o[k], o[k+1]-o[k]; t = np.clip((Q-a)@v/max(v@v, 1e-9), 0, 1); d = np.hypot(*(Q-a-t[:, None]*v).T); q = d < best; best[q] = d[q]; u[q] = (k+t[q])/(n-1)
    return best, u
# seen on the palm, (toward the thumb, away from the fingers) in millimeters: how deep, and the line
PALM = [(1., [(35, -60), (21, -53), (9, -41), (3, -25), (4, -11), (8, -2)]), (.9, [(34, -62), (18, -59), (1, -51), (-15, -41), (-27, -30)]), (.95, [(-43, -50), (-29, -55), (-11, -61), (4, -69), (9, -79)]), (.5, [(-5, -8), (-3, -28), (-6, -47), (-9, -60)]), (.35, [(-24, -14), (-15, -26), (-9, -40)]), (.35, [(24, -38), (15, -30), (10, -18)]), (.3, [(30, -46), (20, -37), (14, -24)]), (.35, [(-34, -66), (-22, -67), (-12, -72)])]
RINGS = [(1., [(-30, 7), (-17, 2.5), (-4, 3.5), (9, 1), (30, 6)]), (.65, [(-26, 12), (-12, 8), (-1, 8.5)]), (.6, [(2, 6.5), (13, 8.5), (28, 12.5)]), (.3, [(-20, 16), (-6, 13.5), (10, 15)]), (.3, [(-2, 20), (12, 19), (20, 21)])]
# around the forearm in degrees (0 the outside, 90 the thumb's side, 180 the inside), and millimeters from the wrist
VEINS = [(1.5, [(12, -8), (26, 20), (12, 52), (30, 92), (18, 140), (34, 200)]), (1.2, [(-28, -6), (-12, 24), (-30, 60), (-14, 104), (-34, 160)]), (1.0, [(12, 52), (-4, 78), (-14, 104)]), (1.3, [(74, 4), (88, 36), (76, 76), (96, 124), (84, 190)]), (1.2, [(166, 6), (154, 34), (170, 66), (150, 108), (164, 170)]), (1.0, [(154, 34), (134, 62), (118, 98), (96, 124)]), (1.0, [(204, 10), (216, 46), (200, 88), (214, 140)])]
TENDONS = [(.62, 1.9, [(171, -2), (174, 24), (178, 52), (182, 92)]), (.45, 1.7, [(150, -2), (153, 20), (158, 46), (164, 76)]), (.35, 1.6, [(200, 0), (198, 26), (194, 60)]), (.30, 1.6, [(20, -4), (12, 24), (6, 58)]), (.28, 1.6, [(-8, -4), (-8, 26), (-6, 62)])]
def bake(h, P, uv, T, attr, folder, save):
    """P, T: the whole mesh, uv: per corner of T, already in 0 to 1. attr: per point S, C, L, and per triangle nf (which nail)"""
    tri, bc = raster(uv.copy(), T); on = tri >= 0; t = tri[on]; b = bc[on][..., None]; at = lambda X: (X[T[t]]*b).sum(1); X = at(P)*1000; S = attr['S'][T[t]]; ok = (S < 1).all(1); S = np.where(ok, (S*b).sum(1), 9.)*1000; C = at(attr['C']); L = at(attr['L'])*1000; nf = attr['nf'][t]; J = h['J']*1000
    yy, xx = np.nonzero(on); au = U0+(xx+.5)/W_*US; av = V0+(1-(yy+.5)/H_)*VS; n = len(Z.D['relief']); gx, gy = np.clip(au*n-.5, 0, n-1.01), np.clip(av*n-.5, 0, n-1.01); i, j = gx.astype(int), gy.astype(int); fx, fy = gx-i, gy-j
    pick = lambda A: (A[j, i]*(1-fx)+A[j, i+1]*fx)*(1-fy)+(A[j+1, i]*(1-fx)+A[j+1, i+1]*fx)*fy
    N = lambda f, o=0: noise(X*f+o)          # X in millimeters
    vn = np.zeros_like(P); fn = np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]]); [np.add.at(vn, T[:, k], fn) for k in range(3)]; vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12); nx = at(vn)[:, 0]; digit = (S < 900).any(1)
    inner = ss(.15, -.45, nx); palm = inner*(1-ss(-4, 10, X[:, 2])); arm = ss(-4, 12, X[:, 2]); hand = 1-ss(-16, 0, X[:, 2]); nail = nf >= 0; rel = np.clip(pick(Z.D['relief'].astype('f4')), -.9, .7)*hand*~nail; vein = pick(Z.D['veins'].astype('f4'))*hand*~nail; vein = ss(.15, .55, vein)
    high = rel*(.27+.17*palm)+vein*.24; tint = np.ones((len(X), 3)); wob = (N(.35)-.5)*1.6; dark = np.clip(-rel-.10, 0, .5)*(.16+.20*palm); pink = np.zeros(len(X))
    def fold(d, wide, deep):
        nonlocal high, dark
        g = np.exp(-(d/wide)**2); high = high-deep*g+deep*.35*(np.exp(-((d-2.3*wide)/(1.2*wide))**2)+np.exp(-((d+2.3*wide)/(1.2*wide))**2)); dark = np.maximum(dark, deep*.95*g)
    # the palm and the rings of the wrist
    flat_ = np.stack([X[:, 1], X[:, 2]], 1); flat_ = flat_+np.stack([N(.12, 3)-.5, N(.12, 17)-.5], 1)*3.0; m = (inner > .05) & ~nail & (X[:, 2] > -92) & (X[:, 2] < 24)
    for some, size_, wide in ((PALM, .46, .55), (RINGS, .30, .42)):
        for deep, pts in some:
            d = np.full(len(X), 99.); u = np.zeros(len(X)); d[m], u[m] = nearest(flat_[m], pts); ends = ss(0, .12, u)*(1-ss(.80, 1, u)) if some is PALM else ss(0, .10, u)*(1-ss(.90, 1, u)); fold(d, wide*(.7+.5*deep), inner*ends*size_*deep*(.75+.5*N(.3, 5) if some is PALM else .15+1.5*N(.17, 5)))
    # forearm: where around it, in millimeters as well
    around = np.degrees(np.arctan2(X[:, 1], X[:, 0])); reach = np.radians(1)*np.hypot(X[:, 0], X[:, 1]).clip(15, 30); low = X[:, 2] > -14
    def on_arm(pts, wobble=3.):
        p = np.array(pts, float); mid = p[:, 0].mean(); d = np.full(len(X), 99.); u = np.zeros(len(X)); g = (around[low]-mid+180) % 360-180; q = np.stack([g*reach[low], X[low, 2]], 1)+np.stack([N(.09, 31)[low]-.5, N(.09, 47)[low]-.5], 1)*wobble; d[low], u[low] = nearest(q, np.stack([(p[:, 0]-mid)*.36, p[:, 1]], 1)); return d, u
    blue = np.zeros(len(X))
    for deep, wide, pts in TENDONS: d, u = on_arm(pts, 1.); high = high+deep*np.exp(-(d/wide)**2)*ss(0, .2, u)*(1-ss(.45, 1, u))*~digit
    for wide, pts in VEINS: d, u = on_arm(pts, 5.); g = np.exp(-(d/wide)**2)*ss(0, .12, u)*(1-ss(.7, 1, u))*~digit*ss(-10, 4, X[:, 2]); high = high+.40*g; blue = np.maximum(blue, g)
    # old skin: a net of fine crinkles, across the arm wider than along it, and folds where the wrist bends back
    Y = X*[1, 1, 1.5]+(N(.25, 61)-.5)[:, None]*2; net = sum(w*np.exp(-((noise(Y@TURN.T*f+o)-.5)/.045)**2) for f, o, w in ((.42, 3., 1.), (.75, 19., .7))); crinkle = net*(arm+.55*palm+.25*(1-palm)*(1-arm)*~digit)*~nail; high = high-crinkle*.060; dark = np.maximum(dark, crinkle*.075)
    for z_, deep in ((-3, .5), (1.5, .8), (6, 1.), (10.5, .8), (15.5, .5)): fold(X[:, 2]-z_-.006*X[:, 1]**2-(N(.16, z_*3)-.5)*5, .55, (1-inner)*ss(.1, .6, nx)*deep*.17*(.4+1.1*N(.13, z_)))
    for f in range(5):
        s, c, l = S[:, f], C[:, f], L[:, f]; mine = (s < 900) & ~nail; back, inside = ss(.05, .55, c)*mine, ss(-.05, -.50, c)*mine; joints = J[f][:2] if f < 4 else J[f][:1]
        if f < 4:          # where a finger begins
            for o, deep in ((-1.2, .36), (1.2, .28)): fold(s-J[f][0]*.50-o-wob*.5, .42, inside*deep)
        for k, jt in enumerate(joints):
            big = 1. if k == 0 else .62; d = s-jt
            # over the joint loose skin lies in arcs that open to both sides of it
            for o, deep in ((-5.6, .16), (-3.7, .26), (-1.9, .34), (-.2, .36), (1.5, .32), (3.3, .24), (5.2, .13)): fold(d-o*big-np.sign(o+.01)*.030*l*l*abs(o)/3-wob*.55, .34*big+.10, back*deep*big*(.65+.7*N(.5, o*7+f*31)))
            pink = np.maximum(pink, back*np.exp(-(d/6)**2)*.55)
            # inside it, one or two creases go straight across
            for o, deep in ((-1.0, .42), (1.1, .34)) if k == 0 else ((0, .38),): fold(d-o-wob*.35, .36, inside*deep)
        # along the last joint the skin is drawn lengthwise, and the tip is a little warmer
        pink = np.maximum(pink, mine*ss(J[f][2]-16, J[f][2]-3, s)*.45)
        # nails, from the cuticle (0) to the edge (1)
        m = nf == f
        if m.any():
            lo, hi = np.percentile(s[m], [.5, 99.7]); q = (s[m]-lo)/(hi-lo); w = np.percentile(np.abs(l[m]-np.median(l[m])), 98); x = (l[m]-np.median(l[m]))/w; edge = .74+.06*(1-x*x); g = ss(edge-.02, edge+.03, q); moon = 1-ss(.17, .25, q+.10*x*x); rim = np.maximum(ss(.88, 1.02, np.abs(x)), 1-ss(-.02, .05, q))*.8
            r = N(1.0)[m]; line = noise(np.stack([x*9, q*.8, np.full(len(q), f*5.)], 1)); high[m] = .05*(line-.5)-.10*rim+.05*np.exp(-((q-edge)/.02)**2); base = np.array([1.18, 1.38, 1.42]); col = base+(np.array([1.18, 1.45, 1.58])-base)*(moon*.8)[:, None]; col = col+(np.array([1.20, 1.52, 1.66])-col)*g[:, None]; tint[m] = col*(1-.34*rim-.07*(line-.5)-.16*np.exp(-((q-edge)/.016)**2)*(1-g*.5)-.05*(r-.5))[:, None]
    grain = (N(1.5)-.5)*.055+(N(3.2, 9)-.5)*.030; high = high+grain*~nail*(1+.5*arm)
    # balls of thumb, hand and fingers are rosy, the rest of the palm pale; a few spots of age on the outside
    ball = np.exp(-(np.hypot(X[:, 1]-24, (X[:, 2]+28)*.8)/15)**2)+np.exp(-(np.hypot(X[:, 1]+29, (X[:, 2]+24)*.6)/13)**2)+np.exp(-((X[:, 2]+70-.006*X[:, 1]**2)/7)**2)*(~digit); pink = np.maximum(pink, np.clip(ball, 0, 1)*palm*.75); spots = np.zeros(len(X)); rs = np.random.default_rng(5); out = np.nonzero((nx > .35) & ~digit & ~nail & (X[:, 2] > -50) & (X[:, 2] < 230))[0]; w = 1/(1+np.exp((X[out, 2]-60)/40)); w /= w.sum()
    for i in rs.choice(out, 46, False, w): r = rs.uniform(.9, 2.6); q = np.linalg.norm((X-X[i])*[1, 1, .8], axis=1)+(N(.9, i % 50)-.5)*1.5; spots = np.maximum(spots, (1-ss(r*.6, r*1.25, q))*rs.uniform(.35, .9))
    tint *= (1+(inner*~nail)[:, None]*np.array([.05, .055, .07])*(1-.3*arm)[:, None])*(1-(spots*~nail)[:, None]*np.array([.20, .36, .44]))*(1-((1-inner)*arm)[:, None]*np.array([.03, .05, .06])); patch = soft(X*.07)*(1.1+.9*arm)
    k = ~nail; tint[k] *= (1-dark[k, None]*np.array([.95, 1.25, 1.30]))*(1-pink[k, None]*np.array([.02, .15, .15]))*(1+patch[k, None]*np.array([.05, .11, .12]))*(1-vein[k, None]*np.array([.13, .05, .00]))*(1-blue[k, None]*np.array([.22, .09, -.04])); rough = np.where(nail, .42, np.clip(.60+dark*.5-pink*.06, 0, 1))
    full = lambda v, d: spread(np.place(z := np.zeros((H_, W_)+v.shape[1:], 'f4')+d, np.broadcast_to(on.reshape(on.shape+(1,)*(v.ndim-1)), z.shape), v) or z, on, 40)
    Hh = full(high.astype('f4'), 0); size = np.zeros((H_, W_), 'f4'); a = np.linalg.norm(np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]]), axis=1); e1, e2 = uv[:, 1]-uv[:, 0], uv[:, 2]-uv[:, 0]; flat = np.abs(e1[:, 0]*e2[:, 1]-e1[:, 1]*e2[:, 0])*W_*H_; mm = np.sqrt(a/np.maximum(flat, 1e-9))*1000; size[on] = np.clip(mm[t], .08, .6); size = spread(size, on, 40)
    gx = -(np.roll(Hh, -1, 1)-np.roll(Hh, 1, 1))/2/np.maximum(size, .08); gy = -(np.roll(Hh, -1, 0)-np.roll(Hh, 1, 0))/2/np.maximum(size, .08); q = 1/np.sqrt(1+gx**2+gy**2); near = spread(on.astype('f4'), on, 3) > 0; print('SKIN one pixel %.3f mm, slope up to %.2f, covers %.0f %%' % (np.median(mm), np.percentile(np.hypot(gx, gy)[on], 99), on.mean()*100))
    save(folder, 'skin.png', np.stack([gx*q*near*.5+.5, gy*q*near*.5+.5, full(rough.astype('f4'), .6)], -1)); save(folder, 'tint.png', np.clip(full(tint.astype('f4'), 1.)*.5, 0, 1))
