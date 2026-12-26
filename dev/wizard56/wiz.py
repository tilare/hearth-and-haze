from kit import *
rnd = np.random.default_rng(5)
def cloth(prof, n=9, amp=.10, seed=0, start=.3, hem=.012, crumple=.0, open_=0, ragged=0, wrap=None):
    """turned cloth with folds. prof: rows of z, rx, ry[, y]; amp grows from start to the end"""
    prof = [tuple(p)+(0,)*(4-len(p)) for p in prof]
    def fn(u, v):
        u = np.asarray(u, float); q = curve(prof, v); g0 = ss(start, 1, v); g = 1+amp*(.30+.70*g0)*(drape(u, v, n, seed)-.70)
        z = q[:, 0]+g0**2*hem*(np.sin(3*u+seed)+.6*np.sin(7*u+seed*2)); 
        if ragged: z = z+ss(.8, 1, v)*ragged*(np.abs(((u*5/TAU*2+seed) % 1)-.5)*2-.5+.5*np.sin(11*u+seed))
        P = np.stack([np.sin(u)*q[:, 1]*g, q[:, 3]-np.cos(u)*q[:, 2]*g, z], 1)
        if crumple: w = noise3(P*A(6, 6, 8)+seed)-.5+.5*(noise3(P*A(13, 13, 17)+seed)-.5); P = P+np.stack([np.sin(u), -np.cos(u), 0*u], 1)*(w*crumple)[:, None]
        return P
    return fn
def front_of(fns, zs=np.linspace(-.2, 1.7, 160)):
    """how far forward the cloth reaches at a height"""
    Y = np.full(len(zs), .0); 
    for fn, vmax in fns:
        u, v = [k.ravel() for k in np.meshgrid(np.linspace(-.5, .5, 15), np.linspace(0, vmax, 120))]; P = fn(u, v); i = np.clip(np.searchsorted(zs, P[:, 2]), 0, len(zs)-1); np.minimum.at(Y, i, P[:, 1])
    ok = Y < 0; Y = np.interp(zs, zs[ok], Y[ok]); Y = np.convolve(np.pad(Y, 4, 'edge'), np.ones(9)/9, 'valid'); return lambda z: np.interp(z, zs, Y)
def sleeve(path, prof, n=7, amp=.12, seed=0, droop=.10, crumple=.012, back=(0, 1, 0), cap_=True):
    """path: shoulder to beyond the wrist. prof: radius along it. The mouth hangs down by droop."""
    def fn(u, v):
        v = np.asarray(v, float); C = curve(path, v); d = unit(curve(path, np.minimum(v+.01, 1))-curve(path, np.maximum(v-.01, 0))); s = unit(np.cross(d, A(*back))); k = np.cross(s, d); r = curve(np.array(prof)[:, None], v)[:, 0]*(np.sqrt(np.clip(v/.13, 0, 1)*(2-np.clip(v/.13, 0, 1))) if cap_ else 1)
        g = 1+amp*ss(.2, 1, v)*(drape(u, v, n, seed)-.6); D = s*np.sin(u)[:, None]+k*np.cos(u)[:, None]; P = C+D*(r*g)[:, None]; low = np.clip(.5-.75*D[:, 2], 0, 1.2); P[:, 2] -= droop*ss(.45, 1, v)*low
        w = noise3(P*A(9, 9, 20)+seed)-.5; return P+D*(w*crumple*2)[:, None]
    return fn
def hat_crown(spine, rad, n=0, crease=.05, seed=0, twist=0):
    def fn(u, v):
        v = np.asarray(v, float); C = curve(spine, v); d = unit(curve(spine, np.minimum(v+.02, 1))-curve(spine, np.maximum(v-.02, 0))); s = unit(np.cross(d, A(0, 1, 0))); f = np.cross(d, s)*-1; f = np.where((f[:, 1] > 0)[:, None], -f, f)
        q = curve(rad, v); L = ss(.12, .3, v)*(1-ss(.9, 1, v)); ring = noise3(np.stack([np.sin(u)*1.1, np.cos(u)*1.1, v*17], 1)+seed)-.5; ring2 = noise3(np.stack([np.sin(u)*2, np.cos(u)*2, v*34], 1)+seed+5)-.5
        g = 1+crease*L*(2.2*ring+.9*ring2); return C+s*(np.sin(u)*q[:, 0]*g)[:, None]+f*(np.cos(u)*q[:, 1]*g)[:, None]
    return fn
def hat_brim(c, r0, r1, seed=0, wave=.02, droop=.03, lift=.03, side=0.0, tilt=.12, roll=0):
    """c: middle of the head's opening; r0, r1 inner and outer half widths; side lowers the sides, lift raises the front"""
    def fn(u, v):
        v = np.asarray(v, float); rr = 1+.05*np.sin(2*u+seed)+.03*np.sin(5*u+seed*2); x = np.sin(u)*(r0[0]+(r1[0]*rr-r0[0])*v); y = -np.cos(u)*(r0[1]+(r1[1]*rr-r0[1])*v)
        z = -droop*v**1.6+v**2*(wave*(np.sin(3*u+seed)+.7*np.sin(4*u+seed*1.7))+lift*np.clip(np.cos(u), 0, 1)**2-side*np.sin(u)**2)+.012*np.exp(-(v/.12)**2)-y*tilt+x*roll
        return A(*c)+np.stack([x, y, z], 1)
    return fn
def tilt_hat(spine, tilt, roll, z0): return [(x, y, z) for x, y, z in spine]
@tagged('head')
def head(c, hw, hh, hd, eyes, nose, jaw=(.8, .55), cheek=.45, ears=None, lids=(.62, 0), squint=0, neck=.045, hue=None, red=0, look=(0, 0), iris=.64, res=.0030, bags=0, brow=0, blush=1, nz=0, muzzle=None):
    """eyes: x, y, z beside the middle of the head, radius. lids: opening's half height in radii, how far it is shifted down. nose: rows x,y,z,r beside the middle"""
    c = A(*c); ex, ey, ez, er = eyes; e = A(ex, ey, ez); top = ell((0, 0, hh*.18), (hw, hd, hh*.82)); low = ell((0, -hd*.10, -hh*.45), (hw*jaw[0], hd*.86, hh*jaw[1])); f = join(.05, top, low)
    f = join(.02, f, mirror(ell((hw*cheek*1.25, -hd*.72, ez-er*1.25), (hw*.34, hd*.30, hw*.27))))
    f = join(.030, f, ell(tuple(e), er*1.15), ell((-e[0], e[1], e[2]), er*1.15))
    if bags: f = join(.010, f, mirror(chain([(ex-er*.75, ey-er*.72, ez-er*.62), (ex, ey-er*.88, ez-er*.90), (ex+er*.8, ey-er*.55, ez-er*.66)], [er*.07, er*.17*bags, er*.06], 12)))
    N = [A(*q[:3]) for q in nose]; f = join(.022, f, chain([tuple(q) for q in N], [q[3] for q in nose], 16)); t = nose[-1]
    f = join(.010, f, mirror(ell((t[3]*.95, t[1]+t[3]*.55, t[2]+t[3]*.15), (t[3]*.55, t[3]*.65, t[3]*.5))))
    if muzzle: f = join(.020, f, ell(muzzle[0], muzzle[1]))       # what the moustache lies on
    if ears:
        ew, el, ea, eh = ears      # width, length, how far up it points, height
        a, b = A(hw*.92, .012, eh), A(hw*.92+el*math.cos(ea), .05+el*.25, eh+el*math.sin(ea)); m = (a+b)/2; di = unit(b-a); up = unit(np.cross(A(0, -1, 0), di)); up = up if up[2] > 0 else -up; nn = np.cross(di, up)
        R = np.stack([di, nn, up], 1); L = np.linalg.norm(b-a)/2
        def ear(p):
            q = p.copy(); q[:, 0] = np.abs(q[:, 0]); q = (q-m)@R; t = np.clip((q[:, 0]+L)/(2*L), 0, 1); w = ew*(np.sin(np.pi*np.clip(t*.93+.05, 0, 1)**.72))**.85+.002; s = q[:, 2]/w; d = np.sqrt((q[:, 1]/.62)**2+0*t); hollow = .010*np.exp(-(s*1.7)**2)*np.sin(np.pi*np.clip(t*1.12, 0, 1))
            return np.maximum(np.maximum(np.abs(q[:, 2])-w, np.abs(q[:, 0])-L)*.8, np.abs(q[:, 1]-hollow-.004+0*s)-.0098*(1+.5*np.abs(s)**3)*(1-.55*t))*.7
        f = join(.014, f, ear)
    f = join(.03, f, cap((0, .01, -hh*.6), (0, .02, -hh*1.35), neck))
    oh, od = lids; lk = unit(A(look[0]*.3, -1, 0)); 
    op = mirror(ell((ex+er*.04, ey-er*.95, ez-er*od), (er*.86, er*.95, er*oh), (0, 0, 0) if not squint else (0, squint, 0))); f = cut(.006, f, op); f = cut(.0015, f, mirror(ell(tuple(e), er*1.012)))
    nt = A(*nose[-1][:3])
    def tint(p):
        q = p.copy(); q[:, 0] = np.abs(q[:, 0]); n = np.exp(-(np.linalg.norm(q-nt, axis=1)/(nose[-1][3]*1.7))**2); k = np.exp(-(((q[:, 0]-hw*cheek*1.35)/(hw*.36))**2+((q[:, 2]-ez+er*1.3)/(hw*.30))**2))*(q[:, 1] < 0); r = ss(hw*1.05, hw*1.5, q[:, 0])*.8; s = np.clip(n*.85+k*.6+r*.6, 0, 1)*blush; rim = np.exp(-((np.linalg.norm(q-e, axis=1)-er*1.1)/(er*.12))**2)*.22
        return (1+s[:, None]*(A(1.12, .66, .60)-1))*(1-rim[:, None]*A(.5, 1, .9))*(.94+.12*noise3(p*38)[:, None])
    w = hw+(ears[1]+.03 if ears else .02)+max(0, ex+er*1.2-hw); solid(f, (-w, -hd*2.2-.07, -hh*1.35), (w, hd*1.6+.06, hh*1.12), res, 'skin', tint, 'head', (np.eye(3), c)).modifiers.new('m', 'SMOOTH').iterations = 2

@tagged('beard')
def beard(c, jw, jd, z0, tipz, front, wid=(1, 1.02, .8, .42, .05), n=(15, 11, 7), w=.034, wave=.010, rise=.07, gap=.02, freq=7, fork=0, short=.35, seed=1, spread=80, lean=0, curlz=0):
    """locks from the jaw to a common tip. wid: half widths on the way, in jaw widths"""
    r = np.random.default_rng(seed); L = z0-tipz; solidball2((0, min(c[1]-jd*.80, front(z0)+jw*.26), z0+.004), jw*.62, 'hair', (1, .62, .72))
    for x_ in (-.014, .012): z_ = np.linspace(z0+.004, z0-min(.24, (z0-tipz)*.75), 10); lock(np.stack([x_+0*z_, np.minimum(front(z_), front(z0))-.034, z_], 1), w*.9, flat=.6, up=(0, -1, 0), seed=x_*99, root=.9)
    for lay, m in enumerate(n):
        for i in range(m):
            th = math.radians(spread*(1-.22*lay))*(2*(i+.5)/m-1)+r.normal()*.03; sx = math.sin(th); t = np.linspace(0, 1, 12); ln = (1-short*abs(sx)**1.5-.10*lay-.10*r.random())*(1 if lay else 1); z = z0+abs(sx)**2.2*rise-(L+abs(sx)**2.2*rise)*ln*t; tt = np.clip((z0-z)/L, 0, 1)
            W = curve(np.array(wid)[:, None], tt)[:, 0]*jw; x = sx*W*(.97-.03*lay)+lean*tt**2+(fork*np.sign(sx if abs(sx) > .02 else 1)*tt**2 if fork else 0); y0 = c[1]-math.cos(th)*jd; yf = front(z)-gap-.013*lay-.02*np.cos(np.pi/2*np.clip(np.abs(x)/(jw*1.1), 0, 1)); y = y0+(np.minimum(yf, y0*.0+yf)-y0)*ss(0, .45, t); y = np.where(np.abs(x) > jw*.8, y+0, y)
            ph = r.random()*6; x = x+wave*np.sin(freq*t+ph*.35+sx*2)*ss(.1, .6, t); z = z+curlz*ss(.8, 1, t)*L*.05
            lock(np.stack([x, y, z], 1), w*(1.05-.12*lay)*(.85+.3*r.random())*(1-.25*abs(sx)), flat=.62, up=(math.sin(th)*.8, -1, .0), seed=r.random()*9, grooves=3, root=.8)
@tagged('stache')
def stache(c, y, z, half, drop, w=.022, n=3, up=0.0, bulge=.02, thick=1.0, ends=0, on=None):
    """from under the nose outward; up lets the ends rise"""
    for s in (1, -1):
        for k in range(n):
            o = k/(max(n-1, 1)); h = half*(1-.22*o); P = [(s*.002, y+.004, z+.004-.004*k), (s*h*.30, y-bulge, z+.003-drop*.10-o*.006), (s*h*.66, y-bulge*.4, z-drop*.55-o*.012), (s*h*.92, min(y+.018, ends), z-drop*(1-o*.05)-o*.010+up*.35), (s*h*1.03, min(y+.026, ends+.004), z-drop*1.02+up)]
            P = curve(np.array(P), np.linspace(0, 1, 12)) if on else np.array(P)
            if on: P[:, 1] = on(P[:, 0], P[:, 2], w*.75*(1-.18*o))
            lock(P, w*(1-.18*o)*thick, flat=.75, up=(0, -1, .2), seed=k+2*s, root=.62)
@tagged('brow')
def brows(c, eyes, w=.013, up=.012, tilt=.0, n=3, over=1.12, long=1.0, arch=.35, on=None):
    """tilt lifts the outer ends"""
    ex, ey, ez, er = eyes; c = A(*c)
    for s in (1, -1):
        for k in range(n):
            o = k/max(n-1, 1)-.5; t = np.linspace(-.92, 1.05*long, 7); x = ex+er*t; z = ez+er*over+up+er*arch*(1-t**2)*.5+tilt*er*t+o*.010; y = ey-er*(.62-.30*np.clip(t, 0, 2)**2)-.006
            Q = c+np.stack([s*x, y, z], 1)
            if on: Q[:, 1] = on(Q[:, 0], Q[:, 2], w*.75)
            lock(Q, w*(1-.2*abs(o)), flat=.75, up=(0, -1, .3), seed=k*3+s, root=.55, steps=30)
@tagged('side')
def sidehair(c, hw, z0, z1, y=.02, w=.024, n=4, out=.01, seed=3, wave=.012, deep=.05):
    r = np.random.default_rng(seed); c = A(*c)
    for s in (1, -1):
        for k in range(n):
            t = np.linspace(0, 1, 9); l = 1-.25*r.random(); z = z0+(z1-z0)*l*t; x = hw*(.96+.05*k/n)+out*np.sin(t*2.2)+wave*np.sin(6*t+k); lock(np.stack([s*x+c[0], np.full(9, c[1]+y+deep*k/n), z], 1), w*(.8+.3*r.random()), flat=.6, up=(1, 0, 0), seed=k+s, root=.7)
@tagged('leg')
def leg(x, z0, z1, r=.026, y=.0, knee=.0, stripes=7, sock='sock', two='sock2', lean=0, bandw=.35):
    P = [(x*.92, y+.01, z0), (x*1.0+math.copysign(knee, x), y-.012, (z0+z1)/2+.01), (x*1.0+lean, y+.012, z1)]; rr = lambda v: r*(1.12-.22*v+.20*np.exp(-((v-.48)/.10)**2)+.10*np.exp(-((v-.72)/.12)**2))
    def fn(u, v): C = curve(P, v); q = rr(np.asarray(v))*(1+.035*np.sin(np.asarray(v)*60+u)); return C+np.stack([np.sin(u)*q, -np.cos(u)*q, 0*u], 1)
    surf('leg', fn, np.linspace(0, 1, 90), sock, 40, thick=0, lining=None, bands=[((i+.5-bandw/2)/stripes, (i+.5+bandw/2)/stripes, two) for i in range(stripes)] if stripes else [])
@tagged('boot')
def boot(x, out=.18, kind='round', s=1.0, h=.13, w=1.0, y=0, m='boot'):
    """toes turned out a little; origin at the heel"""
    q = 1.0*s
    if kind == 'point': f = join(.02*q, chain([(0, .01, h), (0, .012, h*.55), (0, .01, .045*q)], [.036*q, .035*q, .043*q], 8), chain([(0, .012, .040*q), (0, -.07*q, .038*q), (0, -.14*q, .034*q), (0, -.20*q, .040*q), (0, -.235*q, .072*q), (0, -.222*q, .100*q)], [.043*q*w, .047*q*w, .038*q*w, .024*q, .014*q, .011*q], 18)); lo = -.27
    elif kind == 'slip': f = join(.02*q, ell((0, .01, .035*q), (.040*q*w, .055*q, .036*q)), chain([(0, .0, .034*q), (0, -.07*q, .036*q), (0, -.12*q, .036*q)], [.040*q*w, .049*q*w, .046*q*w], 8)); f = cut(.008, f, ell((0, .03*q, .085*q), (.031*q*w, .070*q, .045*q))); lo = -.2
    else: f = join(.02*q, chain([(0, .01, h), (0, .012, h*.55), (0, .01, .045*q)], [.037*q, .036*q, .044*q], 8), chain([(0, .012, .042*q), (0, -.06*q, .042*q), (0, -.125*q, .046*q)], [.044*q*w, .049*q*w, .052*q*w], 8)); lo = -.2
    f = cut(.004, f, lambda p: p[:, 2]-.004)
    a = out*(1 if x > 0 else -1); R = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
    crease = lambda p: 1-.35*np.exp(-((np.abs(p[:, 1]+.045*q)-.008)/.004)**2)*ss(.05*q, .07*q, p[:, 2])
    solid(f, (-.075*q*w, lo*q-.02, -.01), (.075*q*w, .075*q, h+.05), .0034, m, lambda p: (np.where(p[:, 2] < .020*q, .42, 1)*crease(p)*(.9+.2*noise3(p*50)))[:, None]*A(1, 1, 1), 'boot', (R, A(x, y, 0)))
    if kind != 'slip': tube(np.array([(math.sin(k)*.041*q, .01-math.cos(k)*.041*q, h+.012+.005*math.sin(3*k)) for k in np.linspace(0, TAU, 24, endpoint=False)])@R.T+A(x, y, 0), .0125*q, m, 12, 60, closed=True, tint=lambda T, a: np.full((T.size, 3), .75))
@tagged('arm')
def arm(path, r=.019): tube(path, [r*1.25, r*1.05, r, r*.80, r*.66], 'skin', 18, 40, name='arm')
def belt(fn, v, r=.011, tail=(.20, .16), mat_='gold', bow=True, x=0.0, front=None):
    cord(fn, v, r, mat_, lift=r*.7); cord(fn, v+.016, r*.9, mat_, lift=r*.6); p = fn(A(x), A(v))[0]-A(0, r*2.4, 0); solidball2(p, r*1.9, mat_)
    for s, L in ((1, tail[0]), (-1, tail[1])):
        z = np.linspace(p[2], p[2]-L, 8); X = p[0]+s*.030*ss(0, .6, np.linspace(0, 1, 8)); Y = np.minimum(front(z)-.014, p[1]) if front else np.full(8, p[1]); tube(np.stack([X, Y, z], 1), r*.62, mat_, 10, 30); solidball2((X[-1], Y[-1], z[-1]-.012), r*1.25, mat_, (1, 1, 1.7))
        if bow: tube([p, p+A(s*.030, -.010, .026), p+A(s*.062, -.004, .010), p+A(s*.052, -.002, -.018), p+A(s*.018, -.004, -.006), p], r*.62, mat_, 10, 40)
def solidball2(c, r, m, k=(1, 1, 1)):
    a = np.linspace(0, math.pi, 17); v = [A(*c)+r*A(math.sin(b)*math.cos(t)*k[0], math.sin(b)*math.sin(t)*k[1], math.cos(b)*k[2]) for b in a for t in np.linspace(0, TAU, 28, endpoint=False)]; f = [(j*28+i, (j+1)*28+i, (j+1)*28+(i+1) % 28, j*28+(i+1) % 28) for j in range(16) for i in range(28)]; mesh('ball', v, f, m)
def bone_arm(side, shoulder, elbow, wrist, long=1.0, s=1.0, curl=.35, slim=.85, beyond=.0, hd=None, r=.019, front=(0, -1, 0)):
    """skin of arm and hand; returns the path for a sleeve"""
    S, E_, W = A(*shoulder), A(*elbow), A(*wrist); d = unit(W-E_); arm([S, (S+E_)/2, E_, (E_+W)/2, W+d*.01], r); hd = d if hd is None else unit(A(*hd)); hand(W+hd*.045*s, hd, s, side, long, curl, slim, front)
    return [S, S*.45+E_*.55, E_, E_*.45+W*.55, W+d*beyond]

def grip(at, s=1.0, side=1, r=.015):
    """a hand around an upright staff; the palm lies on the outer side"""
    J = [ell((.026, .006, 0), (.017, .026, .037))]; W = []
    for z, l in ((.026, 1.0), (.003, 1.05), (-.020, 1.0)): a = np.linspace(.2, 3.7*l, 9); q = r+.0085; W.append(chain([(math.cos(k)*q*1.05, -math.sin(k)*q*1.05, z+.004*math.sin(k)) for k in a], [.0095]*5+[.0085]*4))
    a = np.linspace(-.5, -2.6, 7); W.append(chain([(math.cos(k)*(r+.009), -math.sin(k)*(r+.009), .034+.012*i/6) for i, k in enumerate(a)], .0095)); f = join(.008, J[0], chain([(.030, .010, -.02), (.046, .020, -.055)], [.017, .0145])); f = join(.004, f, *W); v = skin(f, (-.05, -.055, -.085), (.075, .06, .06), .0028); R = np.diag([side, 1, 1]).astype(float)
    mesh('grip', (v.v*s)@R.T+A(*at), v.f if side < 0 else v.f[:, ::-1], 'skin')
def edge(fn, u, v0, v1, r, mat_='gold', lift=.0): v = np.linspace(v0, v1, 120); tube(fn(np.full(120, float(u)), v), r, mat_, 10, dense=True, up=(1, 0, 0))
