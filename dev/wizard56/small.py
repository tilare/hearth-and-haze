from wiz import *
@tagged('trinket')
def trinket(kind, at):
    x, y, z = at; at = A(*at); ring = [(x+.008*math.sin(k), y, z-.004+.008*math.cos(k)) for k in np.linspace(0, TAU, 14, endpoint=False)]; tube(ring, .0024, 'gold', 10, 40, closed=True, up=(0, 1, 0)); c = at-A(0, 0, .044)
    if kind == 'star':
        a = np.linspace(0, TAU, 11)[:-1]; r = np.where(np.arange(10) % 2 == 0, .038, .018); o = mesh('star', [c-A(0, .017, 0), c+A(0, .017, 0)]+[c+A(q*math.sin(k), 0, q*math.cos(k)) for q, k in zip(r, a)], [(0, 2+(i+1) % 10, 2+i) for i in range(10)]+[(1, 2+i, 2+(i+1) % 10) for i in range(10)], 'gold'); q = o.modifiers.new('b', 'BEVEL'); q.width = .004; q.segments = 3
    if kind == 'moon': a = np.linspace(-2.3, 2.3, 30); tube(c+np.stack([.006-.027*np.cos(a), 0*a, .029*np.sin(a)], 1), lambda t: .0008+.0125*np.sin(np.pi*t)**.8, 'gold', 18, 80, up=(0, 1, 0), flat=.8)
    if kind == 'bell':
        solidball2(c+A(0, 0, .006), .027, 'gold'); tube([c+A(.028*math.sin(k), -.028*math.cos(k), .004) for k in np.linspace(0, TAU, 20, endpoint=False)], .0036, 'gold', 10, 60, closed=True); solidball2(c+A(0, -.0245, -.010), .0052, 'dark'); tube([c+A(0, -.0245, -.010), c+A(0, -.0170, -.018), c+A(0, -.004, -.0215)], .0022, 'dark', 8, 14)
    if kind == 'crystal':
        a = np.arange(6)*TAU/6+.3; v = [c+A(0, 0, .034), c-A(0, 0, .040)]+[c+A(.0165*math.sin(k), .0165*math.cos(k), .014) for k in a]+[c+A(.0175*math.sin(k), .0175*math.cos(k), -.012) for k in a]; f = [(0, 2+i, 2+(i+1) % 6) for i in range(6)]+[(2+i, 8+i, 8+(i+1) % 6, 2+(i+1) % 6) for i in range(6)]+[(1, 8+(i+1) % 6, 8+i) for i in range(6)]
        o = mesh('crystal', v, f, 'teal'); q = o.modifiers.new('b', 'BEVEL'); q.width = .0025; q.segments = 2; o.data.polygons.foreach_set('use_smooth', [False]*len(f)); b = M['teal'].node_tree.nodes['Principled BSDF']; b.inputs['Roughness'].default_value = .15; b.inputs['Emission Color'].default_value = (.08, .75, .62, 1); b.inputs['Emission Strength'].default_value = .5; tube([c+A(.013*math.sin(k), .013*math.cos(k), .020) for k in np.linspace(0, TAU, 16, endpoint=False)], .0042, 'gold', 10, 50, closed=True)
    if kind == 'mushroom':
        tube([c+A(0, 0, .004), c+A(.002, 0, -.012), c+A(-.001, 0, -.032)], [.0085, .0075, .0105], 'hair', 16, 24); f = cut(.004, ell((0, 0, 0), (.031, .031, .030)), ell((0, 0, -.022), (.030, .030, .024))); solid(f, (-.04, -.04, -.03), (.04, .04, .04), .0022, 'red', None, 'cap', (np.eye(3), c+A(0, 0, .002)))
        for a, h, r in ((0, .5, .0060), (.8, .75, .0045), (-.75, .7, .0050), (.25, 1.05, .0045), (-.35, .15, .0035), (2.5, .5, .005)): solidball2(c+A(0, 0, .002)+.0300*A(math.sin(a)*math.cos(h), -math.cos(a)*math.cos(h), math.sin(h)), r, 'hair')
def cuff(p, a, b, r0, r1, mat_='trim', cords=True, amp=.05, n=7, seed=0):
    q = curve(p, np.linspace(a, b, 4)); f = sleeve(list(q), [r0, (r0+r1)/2+.001, r1], n, amp, seed, 0, .002, cap_=False); surf('cuff', f, np.linspace(0, 1, 20), mat_, 90, .006)
    if cords: cord(f, .04, .0032, n=120); cord(f, .96, .0036, n=120)
inside = lambda z, base: __import__('more').hat_inside(z, base)
@tagged('hat')
def cap_hat(z, base, spine, rad, brim, kind, seed=2, crease=.13, bseed=1.0, lift=.035, side=.015, droop=.022, band=True, tilt=.12, stars=()):
    """spine is measured from the brim"""
    b = (0, .0, z); br = hat_brim(b, base, brim, bseed, .008, droop, lift, side, tilt); surf('brim', br, np.linspace(0, 1, 40), 'hat', 200, .009); inside(z, base); cord(br, .985, .0042); sp = [(x, y, z-.005+h) for x, y, h in spine]; cr = hat_crown(sp, rad, crease=crease, seed=seed)
    surf('hat', cr, np.linspace(0, 1, 180), 'hat', 170, .004, bands=[(.05, .135, 'trim')] if band else ())
    if band:
        cord(cr, .05, .0040); cord(cr, .135, .0038)
        for i in range(11): sew(cr, i*TAU/11, .092, .0100, 'moon' if i % 2 else 'star5', lift=.003)
    for u, v, q in stars: sew(cr, u, v, q, turn=u, lift=.003)
    e = A(*sp[-1])
    for k in ([kind] if isinstance(kind, str) else kind):
        with tag('trinket_'+k): trinket.__wrapped__(k, e-A(0, 0, .006))
HANG = [(0, 0, 0), (0, .004, .080), (.004, .012, .165), (.018, .026, .240), (.055, .034, .292), (.108, .028, .298), (.150, .012, .268), (.176, -.002, .222), (.186, -.010, .168)]
HR_ = lambda a, b: [(a, b), (a*.95, b*.95), (a*.82, a*.84), (.070, .072), (.054, .056), (.041, .042), (.030, .030), (.019, .019), (.008, .008)]
