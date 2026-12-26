from robes import *
from sdf import push
# for the hot tub: a striped bathing suit of the old kind, bare arms, bare legs, bare feet. The hat stays on
SH_, EL_, WR_ = [A(.076, 0, .790), A(.128, .028, .625), A(.138, -.070, .485)]
STRIPE = .0235
def split(v, t, zs):
    """cuts triangles along heights, so that every stripe has a clean edge"""
    v = [tuple(p) for p in v]; t = [tuple(x) for x in t]
    for z in zs:
        new, seen = [], {}
        def on(a, b):
            k = (min(a, b), max(a, b))
            if k not in seen: p, q = np.array(v[k[0]]), np.array(v[k[1]]); w = (z-p[2])/(q[2]-p[2]); seen[k] = len(v); v.append(tuple(p+(q-p)*w))
            return seen[k]
        for x in t:
            up = [v[i][2] > z for i in x]
            if all(up) or not any(up): new.append(x); continue
            k = next(i for i in range(3) if up.count(up[i]) == 1); a, b, c = x[k], x[(k+1) % 3], x[(k+2) % 3]; p, q = on(a, b), on(a, c); new += [(a, p, q), (p, b, c), (p, c, q)]
        t = new
    return np.array(v), np.array(t)
# slim under the arms, so that there is air between sleeve and side
trunk = join(.030, ell((0, .004, .775), (.066, .050, .062)), ell((0, .002, .700), (.060, .052, .070)), ell((0, -.012, .620), (.070, .064, .060)), ell((0, .006, .548), (.072, .058, .050)))
SLEEVE = [.034, .031, .029, .0290]
def in_sleeve(P):
    """how far a point of the suit belongs to its arm: below the armpit all or nothing, or the sleeve stays behind when the arm swings and lets it through"""
    q = np.abs(P)*A(1, 0, 0)+P*A(0, 1, 1); arm = chain([(.044, .002, .800), SH_, SH_*.72+EL_*.28, SH_*.50+EL_*.50, SH_*.40+EL_*.60], SLEEVE+[.029], 8); w = .0025+.020*ss(.735, .780, P[:, 2]); return ss(-w, w, trunk(q)-arm(q))*ss(.660, .680, P[:, 2])
def run():
    colors(); m = lambda q: A(-q[0], q[1], q[2]); both = lambda *P: [[A(*p) for p in P], [m(p) for p in P]]
    # ---- the suit: a thin wizard with a little belly
    body = trunk
    legs = [chain(P, [.041, .039, .037, .0375], 8) for P in both((.036, .006, .525), (.042, .003, .470), (.0465, -.003, .420), (.0485, -.006, .385))]
    arms = [chain(P, SLEEVE, 8) for P in both((.044, .002, .800), SH_, SH_*.72+EL_*.28, SH_*.50+EL_*.50)]
    f = join(.014, body, *legs)
    # the seat: two soft rounds under the cloth with a shallow crease between them. Without them the back ran straight down and dipped in between the legs
    seat = join(.007, *[ell((s*.0315, .036, .512), (.0345, .0395, .042)) for s in (1, -1)]); f = join(.012, f, seat); f = join(.018, f, *arms)
    f = push(f, lambda p: .0016*np.sin(p[:, 2]*95+np.sin(p[:, 0]*50)*1.4+p[:, 1]*30)*ss(.80, .70, p[:, 2])+.0010*np.sin(p[:, 0]*160+p[:, 2]*40)*ss(.52, .47, p[:, 2]))
    f = cut(.004, f, ell((0, -.030, .872), (.052, .070, .062)))                                   # the neckline
    f = cut(.003, f, lambda p: p[:, 2]-.386)
    for s in (1, -1): d = unit(EL_-SH_)*A(s, 1, 1); q = (SH_*.55+EL_*.45)*A(s, 1, 1); f = cut(.003, f, lambda p, d=d, q=q, s=s: np.where((p[:, 0]*s > .07) & (p[:, 2] > .665), -((p-q)@d), 1.))          # only at the arm, or it slices the side off the shorts
    g = skin(f, (-.15, -.10, .37), (.15, .09, .87), STRIPE/7.5); v, T = split(g.v, g.f[:, ::-1], np.arange(.385, .87, STRIPE)); z = v[T].mean(1)[:, 2]; TAGS.append('suit')          # seven and a half rows to a stripe: a stripe that begins right on a row leaves folded slivers
    mesh('suit', v, T, ['sock', 'sock2'], (np.floor((z-.385)/STRIPE).astype(int) % 2).tolist(), (.88+.24*noise3(v*70))[:, None]*A(1, 1, 1))
    # hems, and buttons down to the belly, two of which hold
    hem = lambda c, n, r, w: tube([c+w*(math.cos(k)*x+math.sin(k)*y) for k in np.linspace(0, TAU, 24, endpoint=False) for x, y in [frame(n)]], r, 'trim', 10, 60, closed=True, name='hem')
    def frame(n): x = unit(np.cross(n, A(0, 1, .2))); return x, np.cross(n, x)
    for s in (1, -1): hem(A(s*.0485, -.006, .388), A(0, 0, 1), .0042, .0372); hem((SH_*.55+EL_*.45)*A(s, 1, 1), unit(EL_-SH_)*A(s, 1, 1), .0040, .0290)
    TAGS.pop()
    # ---- skin: neck and collarbones, arms as far as the hands of the body, legs with knees, feet with toes
    TAGS.append('suit'); chest = join(.020, ell((0, .000, .800), (.060, .040, .045)), chain([(0, .004, .82), (0, .002, .90)], [.040, .032], 6), *[chain(P, [.012, .010], 4) for P in both((.012, -.030, .838), (.060, -.012, .826))]); solid(chest, (-.08, -.06, .76), (.08, .06, .90), .0034, 'skin'); TAGS.pop()
    TAGS.append('barearm')
    # one skin from the sleeve into the heel of the hand: it lies over the stump of the arm that belongs to the hand (radius .0145 to .0125) and
    # dives into the palm at a flat angle, so no edge shows
    d = unit(WR_-EL_); f = join(.010, chain([SH_, (SH_+EL_)/2, EL_, (EL_+WR_)/2, WR_-d*.012, WR_+d*.012, WR_+d*.034], [.0175, .0168, .0150, .0162, .0140, .0129, .0100], 24), ell(EL_+A(.001, .0055, -.003), (.0105, .0105, .0120)))
    for s in (1, -1): solid(lambda p, s=s: f(p*A(s, 1, 1)), (min(s*.05, s*.175), -.13, .42), (max(s*.05, s*.175), .06, .82), .0028, 'skin')
    TAGS.pop(); TAGS.append('bareleg')
    for s in (1, -1):
        leg_ = chain([(.0465, .000, .470), (.0480, -.006, .380), (.0490, -.012, .310), (.0492, -.014, .285), (.0495, -.008, .255), (.0505, .004, .205), (.0515, .008, .140), (.0520, .008, .085), (.0520, .010, .045)], [.0270, .0245, .0205, .0215, .0190, .0205, .0165, .0125, .0150], 30)
        a = .20; R = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]]); w = lambda p: R@A(*p)+A(.052, 0, 0)
        foot = join(.014, ell(w((0, .020, .022)), (.0165, .020, .020)), chain([w((0, .008, .045)), w((.001, -.030, .032)), w((.002, -.066, .017))], [.0165, .0170, .0150], 10), chain([w((-.014, -.066, .015)), w((.018, -.058, .013))], [.0140, .0120], 6))
        toes = [chain([w((x, y+.020, .013)), w((x*1.06, y, .0105))], [r*.95, r], 4) for x, y, r in ((-.0175, -.104, .0098), (-.0035, -.102, .0070), (.0072, -.096, .0066), (.0165, -.089, .0062), (.0245, -.081, .0060))]
        f = join(.010, leg_, foot, ell(w((.014, .010, .046)), (.007, .008, .008)), ell(w((-.014, .008, .049)), (.007, .008, .008))); f = join(.0045, f, *toes); f = cut(.003, f, lambda p: p[:, 2]-.001)
        flip = lambda p, s=s: f(p*A(s, 1, 1)); solid(flip, tuple(sorted((s*.012, s*.115)))[:1]+(-.14, -.002), tuple(sorted((s*.012, s*.115)))[1:]+(.050, .478), .0026, 'skin', lambda p: (1-.10*ss(.020, .0, p[:, 2]))[:, None]*A(1, 1, 1)*mix_red(p, s))
    TAGS.pop()
    F = lambda z: np.interp(z, [.40, .55, .62, .70, .80, .86, .90], [-.045, -.058, -.080, -.060, -.048, -.052, -.050]); return person(F)
def mix_red(p, s): k = np.exp(-((p[:, 2]-.288)/.018)**2)*ss(.0, -.02, p[:, 1])*.5+ss(-.085, -.10, p[:, 1])*ss(.03, .02, p[:, 2])*.45; return np.stack([1+0*k, 1-.22*k, 1-.25*k], 1)
