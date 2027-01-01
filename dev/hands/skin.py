"""The skin of the whole hand, baked at twice the artist's resolution into two pictures on the artist's layout: his relief (palm lines, grain, veins)
and, drawn by rule, what has to be crisp close up: folds over the joints, creases inside them, cuticles, and nails with moon, ridges and edge.
skin.png: R and G slope of the surface, B roughness. tint.png: what the color is multiplied by, 1 at .5. Called by arm.py."""
import numpy as np, wizhand as Z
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
def bake(h, P, uv, T, attr, folder, save):
    """P, T: the whole mesh, uv: per corner of T, already in 0 to 1. attr: per point S, C, L, and per triangle nf (which nail)"""
    tri, bc = raster(uv.copy(), T); on = tri >= 0; t = tri[on]; b = bc[on][..., None]; at = lambda X: (X[T[t]]*b).sum(1); X = at(P)*1000; S = attr['S'][T[t]]; ok = (S < 1).all(1); S = np.where(ok, (S*b).sum(1), 9.)*1000; C = at(attr['C']); L = at(attr['L'])*1000; nf = attr['nf'][t]; J = h['J']*1000
    yy, xx = np.nonzero(on); au = U0+(xx+.5)/W_*US; av = V0+(1-(yy+.5)/H_)*VS; n = len(Z.D['relief']); gx, gy = np.clip(au*n-.5, 0, n-1.01), np.clip(av*n-.5, 0, n-1.01); i, j = gx.astype(int), gy.astype(int); fx, fy = gx-i, gy-j
    pick = lambda A: (A[j, i]*(1-fx)+A[j, i+1]*fx)*(1-fy)+(A[j+1, i]*(1-fx)+A[j+1, i+1]*fx)*fy
    N = lambda f, o=0: noise(X*f+o)          # X in millimeters
    hand = 1-ss(-50, -6, X[:, 2]); nail = nf >= 0; rel = np.clip(pick(Z.D['relief'].astype('f4')), -.9, .7)*hand*~nail; vein = pick(Z.D['veins'].astype('f4'))*hand*~nail; vein = ss(.15, .55, vein)
    high = rel*.27+vein*.24; tint = np.ones((len(X), 3)); wob = (N(.35)-.5)*1.6; dark = np.clip(-rel-.10, 0, .5)*.16; pink = np.zeros(len(X))
    def fold(d, wide, deep):
        nonlocal high, dark
        g = np.exp(-(d/wide)**2); high = high-deep*g+deep*.35*(np.exp(-((d-2.3*wide)/(1.2*wide))**2)+np.exp(-((d+2.3*wide)/(1.2*wide))**2)); dark = np.maximum(dark, deep*.95*g)
    for f in range(5):
        s, c, l = S[:, f], C[:, f], L[:, f]; mine = (s < 900) & ~nail; back, inside = ss(.05, .55, c)*mine, ss(-.05, -.50, c)*mine; joints = J[f][:2] if f < 4 else J[f][:1]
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
    grain = (N(1.5)-.5)*.055+(N(3.2, 9)-.5)*.030; high = (high+grain*~nail)*(1-ss(-12, 2, X[:, 2])*~nail); patch = soft(X*.07)*1.1
    k = ~nail; tint[k] *= (1-dark[k, None]*np.array([.95, 1.25, 1.30]))*(1-pink[k, None]*np.array([.02, .15, .15]))*(1+patch[k, None]*np.array([.05, .11, .12]))*(1-vein[k, None]*np.array([.13, .05, .00])); rough = np.where(nail, .42, np.clip(.60+dark*.5-pink*.06, 0, 1))
    full = lambda v, d: spread(np.place(z := np.zeros((H_, W_)+v.shape[1:], 'f4')+d, np.broadcast_to(on.reshape(on.shape+(1,)*(v.ndim-1)), z.shape), v) or z, on, 40)
    Hh = full(high.astype('f4'), 0); size = np.zeros((H_, W_), 'f4'); a = np.linalg.norm(np.cross(P[T[:, 1]]-P[T[:, 0]], P[T[:, 2]]-P[T[:, 0]]), axis=1); e1, e2 = uv[:, 1]-uv[:, 0], uv[:, 2]-uv[:, 0]; flat = np.abs(e1[:, 0]*e2[:, 1]-e1[:, 1]*e2[:, 0])*W_*H_; mm = np.sqrt(a/np.maximum(flat, 1e-9))*1000; size[on] = np.clip(mm[t], .08, .6); size = spread(size, on, 40)
    gx = -(np.roll(Hh, -1, 1)-np.roll(Hh, 1, 1))/2/np.maximum(size, .08); gy = -(np.roll(Hh, -1, 0)-np.roll(Hh, 1, 0))/2/np.maximum(size, .08); q = 1/np.sqrt(1+gx**2+gy**2); near = spread(on.astype('f4'), on, 3) > 0; print('SKIN one pixel %.3f mm, slope up to %.2f, covers %.0f %%' % (np.median(mm), np.percentile(np.hypot(gx, gy)[on], 99), on.mean()*100))
    save(folder, 'skin.png', np.stack([gx*q*near*.5+.5, gy*q*near*.5+.5, full(rough.astype('f4'), .6)], -1)); save(folder, 'tint.png', np.clip(full(tint.astype('f4'), 1.)*.5, 0, 1))
